import socket
from urllib.parse import urlsplit
import base64
import io
from datetime import date, datetime, timedelta
from decimal import Decimal, InvalidOperation

import qrcode
from flask import (Blueprint, Response, abort, current_app, flash, jsonify, redirect, render_template, request, url_for)
from flask_login import current_user
from sqlalchemy.exc import IntegrityError

from .extensions import db
from .models import CashierShift, Customer, Medicine, Return, Sale
from .reports import invoice_pdf
from .raast import raast_p2p_payload
from .security import log_activity, now, permission_required
from .services import (ExpiredSaleBlocked, active_branch_id, ensure_branch_access, create_sale, day_range_utc, local_date, local_today, loyalty_rules, money,
                       plan_line, process_return, shift_figures)

bp = Blueprint("sales", __name__)


def lan_ip():
    """This computer's address on the shop Wi-Fi/LAN (what a phone must use to reach it). No traffic is sent."""
    try:
        with socket.socket(socket.AF_INET, socket.SOCK_DGRAM) as s:
            s.connect(("10.255.255.255", 1))
            return s.getsockname()[0]
    except OSError:
        return "127.0.0.1"


def receipt_url(sale):
    """Customer receipt link. 127.0.0.1 / localhost only works on this PC, so swap in the LAN address for phones."""
    base = current_app.config["PUBLIC_BASE_URL"].rstrip("/")
    if not base:
        parts = urlsplit(request.host_url)
        host = lan_ip() if parts.hostname in ("127.0.0.1", "localhost", "::1") else parts.hostname
        base = f"{parts.scheme}://{host}" + (f":{parts.port}" if parts.port else "")
    return base + url_for("sales.public_receipt", token=sale.receipt_token)


def qr_data_uri(text):
    buf = io.BytesIO()
    qrcode.make(text).save(buf, format="PNG")
    return "data:image/png;base64," + base64.b64encode(buf.getvalue()).decode()


def _own_sale(sale_id):
    sale = db.get_or_404(Sale, sale_id)
    ensure_branch_access(sale.branch_id)
    if not current_user.has_permission("sales.view_all") and sale.cashier_id != current_user.id:
        abort(403)
    return sale


def _open_shift():
    return CashierShift.query.filter_by(user_id=current_user.id, closed_at=None).first()


# ------------------------------------------------------------------ POS
@bp.route("/sales")
@permission_required("sales.create")
def pos():
    return render_template("sales/pos.html", customers=Customer.query.order_by(Customer.name).all(),
                           tax=current_app.config["TAX_RATE_PERCENT"], shift=_open_shift())


@bp.post("/api/customers")
@permission_required("sales.create")
def api_customer_create():
    """Quick-add a customer from the POS screen so the bill can be linked to them straight away."""
    d = request.get_json(silent=True) or {}
    name = str(d.get("name") or "").strip()[:120]
    phone = str(d.get("phone") or "").strip()[:30] or None
    email = str(d.get("email") or "").strip()[:120] or None
    if not name:
        return jsonify(ok=False, error="Customer name is required."), 400
    if email and "@" not in email:
        return jsonify(ok=False, error="Email address is not valid."), 400
    if phone:                                  # same phone = same customer: reuse instead of creating a duplicate
        existing = Customer.query.filter_by(phone=phone).first()
        if existing:
            return jsonify(ok=True, existing=True, id=existing.id, name=existing.name, phone=existing.phone or "")
    c = Customer(name=name, phone=phone, email=email)
    db.session.add(c)
    log_activity("customer_added", f"{name} (added from POS)")
    db.session.commit()
    return jsonify(ok=True, existing=False, id=c.id, name=c.name, phone=c.phone or "")


@bp.get("/api/payment-qr")
@permission_required("sales.create")
def api_payment_qr():
    """Raast QR for the current bill total: the customer scans it and the amount is already entered."""
    cfg = current_app.config
    try:
        amount = Decimal(request.args.get("amount", "0"))
        mins = cfg.get("RAAST_QR_MINUTES", 15)
        payload = raast_p2p_payload(cfg.get("RAAST_IBAN", "PK71JCMA1508923280094559"), amount, datetime.now() + timedelta(minutes=mins),
                                    particulars="PharmaCare bill", bank_name=cfg.get("RAAST_BANK_NAME", "JazzCash"))
    except (ValueError, InvalidOperation) as e:
        return jsonify(ok=False, error=str(e)), 400
    return jsonify(ok=True, qr=qr_data_uri(payload), minutes=mins, account=cfg.get("RAAST_ACCOUNT_LABEL", "JazzCash 0328 0094559"))


@bp.get("/api/medicines")
@permission_required("sales.create")
def api_medicines():
    q = request.args.get("q", "").strip()
    if len(q) < 1:
        return jsonify([])
    query = Medicine.query.filter(Medicine.is_active.is_(True))
    exact = query.filter(Medicine.barcode == q).all()
    meds = exact or query.filter(db.or_(Medicine.name.ilike(f"%{q}%"), Medicine.active_ingredient.ilike(f"%{q}%"))).order_by(Medicine.name).limit(15).all()
    bid = active_branch_id()
    return jsonify([{"id": m.id, "name": m.name, "strength": m.strength or "", "pack": m.pack_size or "",
                     "price": float(m.selling_price), "stock": m.sellable_in(bid), "expired": m.expired_in(bid),
                     "rx": m.requires_prescription,
                     "barcode": m.barcode or ""} for m in meds])


def _audit_expired_block(e):
    """Record an attempted sale of expired medicine. Called AFTER the failed sale was rolled back."""
    who = current_user.username if current_user.is_authenticated else "?"
    log_activity("expired_sale_blocked", f"{e.info['medicine']} batch {e.info['batch_number']} expired {e.info['expiry_date']} (attempt by {who}, branch {active_branch_id()})")
    db.session.commit()


def _blocked_response(e):
    return jsonify(ok=False, blocked="expired", error=str(e), **e.info), 400


@bp.post("/api/cart/check")
@permission_required("sales.create")
def cart_check():
    """Checked every time a medicine is added to the cart; uses the real batch expiry dates in the database."""
    d = request.get_json(silent=True) or {}
    try:
        med = db.session.get(Medicine, int(d.get("medicine_id") or 0))
        qty = int(d.get("quantity") or 1)
        if not med or not med.is_active or qty < 1:
            raise ValueError("Medicine not available.")
        plan = plan_line(med, qty, d.get("batch_id") or None, active_branch_id())
    except ExpiredSaleBlocked as e:
        db.session.rollback()
        _audit_expired_block(e)
        return _blocked_response(e)
    except (ValueError, TypeError) as e:
        return jsonify(ok=False, error=str(e)), 400
    return jsonify(ok=True, batches=[{"batch": b.batch_number, "expiry": b.expiry_date.isoformat(), "qty": q} for b, q in plan])


def _sale_ok(sale, duplicate=False):
    return jsonify(ok=True, duplicate=duplicate, sale_id=sale.id, invoice=sale.invoice_number,
                   url=url_for("sales.detail", sale_id=sale.id))


@bp.post("/sales/checkout")
@permission_required("sales.create")
def checkout():
    data = request.get_json(silent=True) or {}
    rid = str(data.get("request_id") or "")[:64] or None
    if rid:                                   # same submission again (double click, retry): return the original sale
        existing = Sale.query.filter_by(request_id=rid).first()
        if existing:
            return _sale_ok(existing, duplicate=True)
    if data.get("payment_method") == "online" and not data.get("payment_confirmed"):
        return jsonify(ok=False, error="Confirm that the online payment has been received first."), 400
    try:
        sale = create_sale(data.get("items"), current_user, data.get("customer_id") or None, data.get("discount") or 0,
                           data.get("payment_method", "cash"), bool(data.get("rx_confirmed")),
                           loyalty_points=data.get("loyalty_points") or 0, request_id=rid, branch_id=active_branch_id())
        db.session.commit()
    except ExpiredSaleBlocked as e:
        db.session.rollback()
        _audit_expired_block(e)
        return _blocked_response(e)
    except IntegrityError:                    # two identical submissions raced: the database allowed only one
        db.session.rollback()
        existing = Sale.query.filter_by(request_id=rid).first() if rid else None
        if existing:
            return _sale_ok(existing, duplicate=True)
        return jsonify(ok=False, error="The sale could not be saved. Please try again."), 409
    except (ValueError, InvalidOperation) as e:
        db.session.rollback()
        return jsonify(ok=False, error=str(e)), 400
    return _sale_ok(sale)


# ------------------------------------------------------------------ history, detail, returns
@bp.route("/sales/history")
@permission_required("sales.view")
def history():
    q = request.args.get("q", "").strip()
    try:
        start = date.fromisoformat(request.args.get("start", "")) if request.args.get("start") else local_today() - timedelta(days=30)
        end = date.fromisoformat(request.args.get("end", "")) if request.args.get("end") else local_today()
    except ValueError:
        start, end = local_today() - timedelta(days=30), local_today()
    s_utc, e_utc = day_range_utc(start, end)
    query = Sale.query.filter(Sale.sale_date >= s_utc, Sale.sale_date < e_utc)
    if not current_user.has_permission("sales.view_all"):
        query = query.filter(Sale.cashier_id == current_user.id)
    bid = active_branch_id()
    query = query.filter(Sale.branch_id == bid)
    if q:
        query = query.filter(Sale.invoice_number.ilike(f"%{q}%"))
    sales = query.order_by(Sale.sale_date.desc()).limit(300).all()
    return render_template("sales/history.html", sales=sales, q=q, start=start, end=end,
                           total=sum((s.total for s in sales if s.status != "refunded"), Decimal("0")))


@bp.route("/sales/<int:sale_id>")
@permission_required("sales.view")
def detail(sale_id):
    sale = _own_sale(sale_id)
    url = receipt_url(sale)
    returned = {}
    for r in sale.items:
        returned[r.id] = sum(x.quantity for x in Return.query.filter_by(sale_item_id=r.id))
    return render_template("sales/detail.html", sale=sale, qr=qr_data_uri(url), receipt_link=url, returned=returned)


@bp.post("/sales/<int:sale_id>/return")
@permission_required("sales.refund")
def return_items(sale_id):
    sale = _own_sale(sale_id)
    qty_map = {}
    for item in sale.items:
        try:
            qty = int(request.form.get(f"qty_{item.id}") or 0)
        except ValueError:
            qty = 0
        if qty:
            qty_map[item.id] = qty
    try:
        refund, restocked = process_return(sale, qty_map, request.form.get("reason", ""), current_user,
                                           restock=bool(request.form.get("restock")))
        db.session.commit()
        flash(f"Refund of Rs {refund:,.2f} recorded." + (" Items returned to stock." if restocked else ""), "success")
    except ValueError as e:
        db.session.rollback()
        flash(str(e), "danger")
    return redirect(url_for("sales.detail", sale_id=sale.id))


@bp.get("/sales/<int:sale_id>/pdf")
@permission_required("sales.view")
def pdf(sale_id):
    sale = _own_sale(sale_id)
    data = invoice_pdf(sale, current_app.config["PHARMACY_NAME"], current_app.config["PHARMACY_ADDRESS"], receipt_url(sale))
    return Response(data, mimetype="application/pdf", headers={"Content-Disposition": f"inline; filename={sale.invoice_number}.pdf"})


# ------------------------------------------------------------------ public QR receipt (no login, unguessable token)
@bp.get("/receipt/<token>")
def public_receipt(token):
    sale = Sale.query.filter_by(receipt_token=token).first_or_404()
    return render_template("sales/public_receipt.html", sale=sale, qr=qr_data_uri(receipt_url(sale)))


@bp.get("/receipt/<token>/pdf")
def public_receipt_pdf(token):
    sale = Sale.query.filter_by(receipt_token=token).first_or_404()
    data = invoice_pdf(sale, current_app.config["PHARMACY_NAME"], current_app.config["PHARMACY_ADDRESS"], receipt_url(sale))
    return Response(data, mimetype="application/pdf", headers={"Content-Disposition": f"inline; filename={sale.invoice_number}.pdf"})


# ------------------------------------------------------------------ cashier shifts
@bp.route("/shifts")
@permission_required("shift.manage")
def shifts():
    query = CashierShift.query.filter(CashierShift.branch_id == active_branch_id())
    if not current_user.has_permission("sales.view_all"):
        query = query.filter_by(user_id=current_user.id)
    rows = query.order_by(CashierShift.opened_at.desc()).limit(40).all()
    mine = _open_shift()
    return render_template("sales/shifts.html", rows=rows, mine=mine, live=shift_figures(mine) if mine else None)


@bp.post("/shifts/open")
@permission_required("shift.manage")
def shift_open():
    if _open_shift():
        flash("You already have an open shift.", "warning")
    else:
        try:
            cash = Decimal(request.form.get("opening_cash", "0") or "0")
            if cash < 0:
                raise InvalidOperation
        except InvalidOperation:
            flash("Opening cash must be a number of 0 or more.", "danger")
            return redirect(url_for("sales.shifts"))
        db.session.add(CashierShift(user_id=current_user.id, branch_id=active_branch_id(), opening_cash=money(cash), opened_at=now()))
        log_activity("shift_opened", f"opening cash {cash}")
        db.session.commit()
        flash("Shift opened.", "success")
    return redirect(url_for("sales.shifts"))


@bp.post("/shifts/<int:shift_id>/close")
@permission_required("shift.manage")
def shift_close(shift_id):
    shift = db.get_or_404(CashierShift, shift_id)
    if shift.user_id != current_user.id or shift.closed_at:
        abort(403)
    try:
        actual = money(Decimal(request.form.get("actual_cash", "")))
        if actual < 0:
            raise InvalidOperation
    except InvalidOperation:
        flash("Enter the counted closing cash (0 or more).", "danger")
        return redirect(url_for("sales.shifts"))
    shift.closed_at = now()
    fig = shift_figures(shift)
    shift.expected_cash, shift.actual_cash = money(fig["expected"]), actual
    shift.difference = actual - shift.expected_cash
    shift.notes = (request.form.get("notes") or "")[:255] or None
    log_activity("shift_closed", f"expected {shift.expected_cash} actual {actual} difference {shift.difference}")
    db.session.commit()
    flash(f"Shift closed. Cash difference: Rs {shift.difference:,.2f}.", "success")
    return redirect(url_for("sales.shifts"))
