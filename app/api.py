"""REST API v1 (JSON, token authentication).

Separate from the browser pages: no cookies, no CSRF token. A client signs in once with POST /api/v1/auth/token and
then sends `Authorization: Bearer <token>` on every call. The SAME role permissions, branch rules and business rules
(FEFO, expired-stock blocking, loyalty) apply as in the web app, because both call the same service functions.
Interactive documentation: /api/docs   Machine-readable spec: /api/v1/openapi.json
"""
from datetime import timedelta
from decimal import Decimal, InvalidOperation
from functools import wraps

from flask import Blueprint, current_app, jsonify, render_template_string, request
from flask_login import current_user
from itsdangerous import BadSignature, SignatureExpired, URLSafeTimedSerializer
from sqlalchemy.exc import IntegrityError

from .auth import _log
from .extensions import db, login_manager
from .models import Batch, Category, Customer, Medicine, Sale, User
from .security import log_activity, now
from .services import ExpiredSaleBlocked, active_branch_id, create_sale, local_today

bp = Blueprint("api", __name__)
SALT = "pharmacare-api-v1"


# ------------------------------------------------------------------ authentication
def _serializer():
    return URLSafeTimedSerializer(current_app.config["SECRET_KEY"], salt=SALT)


def make_token(user):
    return _serializer().dumps({"uid": user.id, "pw": user.password_hash[-12:]})


@login_manager.request_loader
def load_user_from_token(req):
    """Flask-Login hook: a valid Bearer token logs the user in for THIS request only (no session cookie)."""
    header = req.headers.get("Authorization", "")
    if not header.startswith("Bearer "):
        return None
    try:
        data = _serializer().loads(header[7:].strip(), max_age=current_app.config["API_TOKEN_HOURS"] * 3600)
    except (BadSignature, SignatureExpired):
        return None
    user = db.session.get(User, data.get("uid"))
    # a password change (or a deactivated account) immediately invalidates old tokens
    if not user or not user.is_active or user.password_hash[-12:] != data.get("pw"):
        return None
    return user


def api_error(status, message, **extra):
    return jsonify(ok=False, error=message, **extra), status


def api_permission(code=None):
    def decorator(view):
        @wraps(view)
        def wrapper(*args, **kwargs):
            if not current_user.is_authenticated:
                return api_error(401, "Missing, invalid or expired token. POST /api/v1/auth/token to get one.")
            if code and not current_user.has_permission(code):
                return api_error(403, f"Your role does not have the '{code}' permission.")
            return view(*args, **kwargs)
        return wrapper
    return decorator


@bp.post("/api/v1/auth/token")
def get_token():
    data = request.get_json(silent=True) or {}
    username = str(data.get("username") or "").strip().lower()
    password = str(data.get("password") or "")
    if not username or not password:
        return api_error(400, "username and password are required.")
    cfg = current_app.config
    user = User.query.filter_by(username=username).first()
    if user and user.locked_until and user.locked_until > now():
        _log(username, False, "api: account locked", user)
        db.session.commit()
        return api_error(423, "Account temporarily locked after repeated failed attempts.")
    if user and user.check_password(password) and user.is_active:
        user.failed_login_attempts, user.locked_until, user.last_login_at = 0, None, now()
        _log(username, True, "api: ok", user)
        db.session.commit()
        return jsonify(ok=True, token=make_token(user), token_type="Bearer",
                       expires_in=cfg["API_TOKEN_HOURS"] * 3600, user=_user_json(user))
    if user:                                                    # same lockout rules as the login page
        user.failed_login_attempts += 1
        if user.failed_login_attempts >= cfg["MAX_FAILED_LOGINS"]:
            user.locked_until = now() + timedelta(minutes=cfg["LOCKOUT_MINUTES"])
            user.failed_login_attempts = 0
    _log(username, False, "api: bad credentials", user)
    db.session.commit()
    return api_error(401, "Invalid username or password.")


def _user_json(u):
    return {"id": u.id, "username": u.username, "full_name": u.full_name, "role": u.role.name,
            "branch_id": u.branch_id, "permissions": sorted(p.code for p in u.role.permissions)}


@bp.get("/api/v1/me")
@api_permission()
def me():
    return jsonify(ok=True, user=_user_json(current_user), active_branch_id=active_branch_id())


# ------------------------------------------------------------------ helpers
def _page():
    try:
        page = max(1, int(request.args.get("page", 1)))
        per = min(100, max(1, int(request.args.get("per_page", 20))))
    except ValueError:
        page, per = 1, 20
    return page, per


def _paged(query, serializer):
    page, per = _page()
    total = query.count()
    rows = query.offset((page - 1) * per).limit(per).all()
    return jsonify(ok=True, page=page, per_page=per, total=total, items=[serializer(r) for r in rows])


def _med_json(m, bid):
    return {"id": m.id, "name": m.name, "active_ingredient": m.active_ingredient, "category": m.category.name,
            "strength": m.strength, "pack_size": m.pack_size, "barcode": m.barcode,
            "selling_price": float(m.selling_price), "purchase_price": float(m.purchase_price),
            "min_stock_level": m.min_stock_level, "requires_prescription": m.requires_prescription,
            "stock": m.sellable_in(bid), "expired_stock": m.expired_in(bid), "is_active": m.is_active}


def _customer_json(c):
    return {"id": c.id, "name": c.name, "phone": c.phone, "email": c.email}


def _sale_json(s, items=False):
    out = {"id": s.id, "invoice": s.invoice_number, "date": s.sale_date.isoformat() + "Z", "status": s.status,
           "payment_method": s.payment_method, "subtotal": float(s.subtotal), "discount": float(s.discount),
           "tax": float(s.tax), "total": float(s.total), "customer_id": s.customer_id, "cashier": s.cashier.full_name,
           "branch_id": s.branch_id}
    if items:
        out["items"] = [{"medicine": i.medicine.name, "medicine_id": i.medicine_id, "batch": i.batch.batch_number,
                         "quantity": i.quantity, "unit_price": float(i.unit_price), "line_total": float(i.line_total)}
                        for i in s.items]
    return out


# ------------------------------------------------------------------ medicines
@bp.get("/api/v1/medicines")
@api_permission("medicine.view")
def list_medicines():
    q = request.args.get("q", "").strip()
    query = Medicine.query.filter(Medicine.is_active.is_(True))
    if q:
        query = query.filter(db.or_(Medicine.name.ilike(f"%{q}%"), Medicine.active_ingredient.ilike(f"%{q}%"),
                                    Medicine.barcode == q))
    bid = active_branch_id()
    return _paged(query.order_by(Medicine.name), lambda m: _med_json(m, bid))


@bp.get("/api/v1/medicines/<int:medicine_id>")
@api_permission("medicine.view")
def get_medicine(medicine_id):
    m = db.session.get(Medicine, medicine_id)
    if not m:
        return api_error(404, "Medicine not found.")
    out = _med_json(m, active_branch_id())
    out["batches"] = [{"id": b.id, "batch_number": b.batch_number, "expiry_date": b.expiry_date.isoformat(),
                       "quantity": b.quantity, "expired": b.is_expired} for b in m.batches_in(active_branch_id())]
    return jsonify(ok=True, medicine=out)


def _money(value, field):
    try:
        v = Decimal(str(value))
    except InvalidOperation:
        raise ValueError(f"{field} must be a number.")
    if v < 0:
        raise ValueError(f"{field} cannot be negative.")
    return v


@bp.post("/api/v1/medicines")
@api_permission("medicine.manage")
def create_medicine():
    d = request.get_json(silent=True) or {}
    try:
        name = str(d.get("name") or "").strip()
        if not name:
            raise ValueError("name is required.")
        cid = d.get("category_id")
        cat = db.session.get(Category, int(cid)) if str(cid).isdigit() else None
        if not cat:
            raise ValueError("category_id is required and must exist.")
        strength, pack = (d.get("strength") or None), (d.get("pack_size") or None)
        same = Medicine.query.filter(db.func.lower(Medicine.name) == name.lower(),
                                     Medicine.strength.is_(None) if strength is None else Medicine.strength == strength,
                                     Medicine.pack_size.is_(None) if pack is None else Medicine.pack_size == pack).first()
        if same:                      # the database constraint ignores NULL strength/pack size, so check here too
            return api_error(409, "A medicine with the same name, strength and pack size already exists.")
        m = Medicine(name=name[:120], category_id=cat.id, strength=(d.get("strength") or None),
                     pack_size=(d.get("pack_size") or None), barcode=(d.get("barcode") or None),
                     active_ingredient=(d.get("active_ingredient") or None),
                     selling_price=_money(d.get("selling_price", 0), "selling_price"),
                     purchase_price=_money(d.get("purchase_price", 0), "purchase_price"),
                     min_stock_level=int(d.get("min_stock_level", 10)),
                     requires_prescription=bool(d.get("requires_prescription", False)))
        db.session.add(m)
        log_activity("medicine_added", f"{name} (via API)")
        db.session.commit()
    except (ValueError, TypeError) as e:
        db.session.rollback()
        return api_error(400, str(e))
    except IntegrityError:
        db.session.rollback()
        return api_error(409, "A medicine with the same name/strength/pack size or barcode already exists.")
    return jsonify(ok=True, medicine=_med_json(m, active_branch_id())), 201


@bp.patch("/api/v1/medicines/<int:medicine_id>")
@api_permission("medicine.manage")
def update_medicine(medicine_id):
    m = db.session.get(Medicine, medicine_id)
    if not m:
        return api_error(404, "Medicine not found.")
    d = request.get_json(silent=True) or {}
    try:
        for f in ("selling_price", "purchase_price"):
            if f in d:
                setattr(m, f, _money(d[f], f))
        if "min_stock_level" in d:
            m.min_stock_level = max(0, int(d["min_stock_level"]))
        if "requires_prescription" in d:
            m.requires_prescription = bool(d["requires_prescription"])
        if "is_active" in d:
            m.is_active = bool(d["is_active"])
        log_activity("medicine_edited", f"{m.name} (via API)")
        db.session.commit()
    except (ValueError, TypeError) as e:
        db.session.rollback()
        return api_error(400, str(e))
    return jsonify(ok=True, medicine=_med_json(m, active_branch_id()))


# ------------------------------------------------------------------ inventory
@bp.get("/api/v1/inventory/low-stock")
@api_permission("inventory.view")
def low_stock():
    bid = active_branch_id()
    meds = [m for m in Medicine.query.filter_by(is_active=True).order_by(Medicine.name).all()
            if m.sellable_in(bid) < m.min_stock_level]
    return jsonify(ok=True, count=len(meds), items=[_med_json(m, bid) for m in meds])


@bp.get("/api/v1/inventory/expiring")
@api_permission("expiry.view")
def expiring():
    try:
        days = min(365, max(1, int(request.args.get("days", 60))))
    except ValueError:
        days = 60
    limit = local_today() + timedelta(days=days)
    batches = (Batch.query.filter(Batch.branch_id == active_branch_id(), Batch.quantity > 0, Batch.expiry_date <= limit)
               .order_by(Batch.expiry_date).all())
    return jsonify(ok=True, count=len(batches), items=[
        {"medicine": b.medicine.name, "batch_number": b.batch_number, "expiry_date": b.expiry_date.isoformat(),
         "days_to_expiry": b.days_to_expiry, "quantity": b.quantity, "expired": b.is_expired} for b in batches])


# ------------------------------------------------------------------ customers
@bp.get("/api/v1/customers")
@api_permission("customer.manage")
def list_customers():
    q = request.args.get("q", "").strip()
    query = Customer.query
    if q:
        query = query.filter(db.or_(Customer.name.ilike(f"%{q}%"), Customer.phone.ilike(f"%{q}%")))
    return _paged(query.order_by(Customer.name), _customer_json)


@bp.post("/api/v1/customers")
@api_permission("customer.manage")
def create_customer():
    d = request.get_json(silent=True) or {}
    name = str(d.get("name") or "").strip()[:120]
    phone = str(d.get("phone") or "").strip()[:30] or None
    email = str(d.get("email") or "").strip()[:120] or None
    if not name:
        return api_error(400, "name is required.")
    if email and "@" not in email:
        return api_error(400, "email is not valid.")
    if phone and Customer.query.filter_by(phone=phone).first():
        return api_error(409, "A customer with this phone number already exists.")
    c = Customer(name=name, phone=phone, email=email)
    db.session.add(c)
    log_activity("customer_added", f"{name} (via API)")
    db.session.commit()
    return jsonify(ok=True, customer=_customer_json(c)), 201


# ------------------------------------------------------------------ sales
@bp.get("/api/v1/sales")
@api_permission("sales.view")
def list_sales():
    query = Sale.query.filter(Sale.branch_id == active_branch_id())
    if not current_user.has_permission("sales.view_all"):
        query = query.filter(Sale.cashier_id == current_user.id)
    q = request.args.get("q", "").strip()
    if q:
        query = query.filter(Sale.invoice_number.ilike(f"%{q}%"))
    return _paged(query.order_by(Sale.sale_date.desc()), _sale_json)


@bp.get("/api/v1/sales/<int:sale_id>")
@api_permission("sales.view")
def get_sale(sale_id):
    s = db.session.get(Sale, sale_id)
    if (not s or s.branch_id != active_branch_id()
            or (not current_user.has_permission("sales.view_all") and s.cashier_id != current_user.id)):
        return api_error(404, "Sale not found.")
    return jsonify(ok=True, sale=_sale_json(s, items=True))


@bp.post("/api/v1/sales")
@api_permission("sales.create")
def create_sale_api():
    """Body: {"items":[{"medicine_id":1,"quantity":2}], "customer_id":null, "discount":0,
              "payment_method":"cash|card|online", "request_id":"unique-per-bill"}"""
    d = request.get_json(silent=True) or {}
    rid = str(d.get("request_id") or "")[:64] or None
    if rid:                                                      # idempotent: a retry returns the original sale
        existing = Sale.query.filter_by(request_id=rid).first()
        if existing:
            return jsonify(ok=True, duplicate=True, sale=_sale_json(existing, items=True))
    if d.get("payment_method") == "online" and not d.get("payment_confirmed"):
        return api_error(400, "For online payments set payment_confirmed=true once the money has been received.")
    try:
        sale = create_sale(d.get("items"), current_user, d.get("customer_id") or None, d.get("discount") or 0,
                           d.get("payment_method", "cash"), bool(d.get("rx_confirmed")),
                           loyalty_points=d.get("loyalty_points") or 0, request_id=rid, branch_id=active_branch_id())
        db.session.commit()
    except ExpiredSaleBlocked as e:
        db.session.rollback()
        log_activity("expired_sale_blocked", f"{e.info['medicine']} batch {e.info['batch_number']} (via API, branch {active_branch_id()})")
        db.session.commit()
        return api_error(422, str(e), blocked="expired", **{k: v for k, v in e.info.items() if k in ("medicine", "batch_number", "expiry_date")})
    except IntegrityError:
        db.session.rollback()
        return api_error(409, "The sale could not be saved. Please retry.")
    except (ValueError, InvalidOperation) as e:
        db.session.rollback()
        return api_error(400, str(e))
    return jsonify(ok=True, duplicate=False, sale=_sale_json(sale, items=True)), 201


# ------------------------------------------------------------------ documentation
def _spec():
    err = {"$ref": "#/components/schemas/Error"}
    sec = [{"bearerAuth": []}]

    def op(summary, perm, params=None, body=None, ok="OK", extra=None):
        o = {"summary": summary, "description": f"Required permission: `{perm}`" if perm else "Any signed-in user.",
             "security": sec, "responses": {"200": {"description": ok}, "401": {"description": "Missing/expired token", "content": {"application/json": {"schema": err}}},
                                             "403": {"description": "Role lacks the permission", "content": {"application/json": {"schema": err}}}}}
        if params:
            o["parameters"] = [{"name": n, "in": "query", "schema": {"type": t}, "description": d} for n, t, d in params]
        if body:
            o["requestBody"] = {"required": True, "content": {"application/json": {"schema": {"type": "object", "example": body}}}}
        o["responses"].update(extra or {})
        return o

    page = [("q", "string", "search text"), ("page", "integer", "default 1"), ("per_page", "integer", "default 20, max 100")]
    created = {"201": {"description": "Created"}, "400": {"description": "Validation error", "content": {"application/json": {"schema": err}}}}
    return {
        "openapi": "3.0.3",
        "info": {"title": "PharmaCare REST API", "version": "1.0",
                 "description": "Token-authenticated JSON API for the pharmacy system. Sign in with POST /auth/token, then click "
                                "Authorize and paste the token. Roles and branch rules are the same as in the web app."},
        "servers": [{"url": "/api/v1"}],
        "components": {"securitySchemes": {"bearerAuth": {"type": "http", "scheme": "bearer"}},
                       "schemas": {"Error": {"type": "object", "properties": {"ok": {"type": "boolean"}, "error": {"type": "string"}}}}},
        "paths": {
            "/auth/token": {"post": {"summary": "Sign in and get a Bearer token", "security": [],
                                     "requestBody": {"required": True, "content": {"application/json": {"schema": {"type": "object", "example": {"username": "mustafa", "password": "mustafa"}}}}},
                                     "responses": {"200": {"description": "Token issued"}, "401": {"description": "Bad credentials"}, "423": {"description": "Account locked"}}}},
            "/me": {"get": op("Who am I (user, role, permissions)", None)},
            "/medicines": {"get": op("List/search medicines with stock for your branch", "medicine.view", page),
                           "post": op("Create a medicine", "medicine.manage", body={"name": "Panadol", "category_id": 1, "strength": "500mg", "pack_size": "10 tabs", "selling_price": 50, "purchase_price": 35}, extra=created)},
            "/medicines/{id}": {"get": op("One medicine with its batches", "medicine.view"),
                                "patch": op("Change prices, minimum stock, prescription flag, active flag", "medicine.manage", body={"selling_price": 55})},
            "/inventory/low-stock": {"get": op("Medicines below their minimum stock level", "inventory.view")},
            "/inventory/expiring": {"get": op("Batches expiring within N days (includes expired)", "expiry.view", [("days", "integer", "default 60")])},
            "/customers": {"get": op("List/search customers", "customer.manage", page),
                           "post": op("Create a customer", "customer.manage", body={"name": "Ali Khan", "phone": "0300 1234567"}, extra=created)},
            "/sales": {"get": op("List sales of your branch (cashiers see their own)", "sales.view", page),
                       "post": op("Create a sale: FEFO batches, price, expiry blocking and loyalty are applied by the server", "sales.create",
                                  body={"items": [{"medicine_id": 1, "quantity": 2}], "payment_method": "cash", "request_id": "bill-0001"},
                                  extra={"201": {"description": "Sale created"}, "422": {"description": "Expired stock blocked", "content": {"application/json": {"schema": err}}}})},
            "/sales/{id}": {"get": op("One sale with line items", "sales.view")},
        }}


@bp.get("/api/v1/openapi.json")
def openapi():
    return jsonify(_spec())


@bp.get("/api/docs")
def docs():
    return render_template_string("""<!doctype html><html><head><meta charset="utf-8"><title>PharmaCare API</title>
<link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/swagger-ui/5.17.14/swagger-ui.min.css"></head>
<body><div id="ui"></div>
<script src="https://cdnjs.cloudflare.com/ajax/libs/swagger-ui/5.17.14/swagger-ui-bundle.min.js"></script>
<script>SwaggerUIBundle({url: "{{ url_for('api.openapi') }}", dom_id: "#ui", persistAuthorization: true});</script>
</body></html>""")
