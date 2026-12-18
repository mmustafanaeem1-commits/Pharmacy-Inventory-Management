from datetime import date
from decimal import Decimal, InvalidOperation

from flask import Blueprint, flash, redirect, render_template, request, url_for
from flask_login import current_user

from .extensions import db
from .models import Batch, Category, Medicine, SaleItem, StockMovement, Supplier
from .security import log_activity, permission_required, safe_next
from .services import active_branch_id, batch_status, change_stock, ensure_branch_access

bp = Blueprint("inventory", __name__)


def _dec(value, name, errors):
    try:
        d = Decimal(str(value).strip())
        if d < 0:
            raise InvalidOperation
        return d
    except (InvalidOperation, ValueError):
        errors.append(f"{name} must be a number that is 0 or more.")
        return Decimal("0")


def _int(value, name, errors, minimum=0):
    try:
        n = int(str(value).strip())
        if n < minimum:
            raise ValueError
        return n
    except ValueError:
        errors.append(f"{name} must be a whole number of {minimum} or more.")
        return minimum


# ------------------------------------------------------------------ medicines
@bp.route("/medicines")
@permission_required("medicine.view")
def medicines():
    q = request.args.get("q", "").strip()
    cat = request.args.get("category", type=int)
    status = request.args.get("status", "")
    sort = request.args.get("sort", "name")
    query = Medicine.query
    if q:
        like = f"%{q}%"
        query = query.filter(db.or_(Medicine.name.ilike(like), Medicine.barcode == q,
                                    Medicine.active_ingredient.ilike(like), Medicine.manufacturer.ilike(like)))
    if cat:
        query = query.filter(Medicine.category_id == cat)
    if status == "inactive":
        query = query.filter(Medicine.is_active.is_(False))
    else:
        query = query.filter(Medicine.is_active.is_(True))
    meds, bid = query.all(), active_branch_id()
    if status == "low":
        meds = [m for m in meds if m.sellable_in(bid) < m.min_stock_level]
    keys = {"name": lambda m: m.name.lower(), "price": lambda m: m.selling_price,
            "stock": lambda m: m.sellable_in(bid)}
    meds.sort(key=keys.get(sort, keys["name"]), reverse=request.args.get("dir") == "desc")
    return render_template("inventory/medicines.html", meds=meds, categories=Category.query.order_by(Category.name).all(),
                           q=q, cat=cat, status=status, sort=sort)


def _medicine_from_form(form, med=None):
    errors = []
    name = form.get("name", "").strip()
    if not name:
        errors.append("Medicine name is required.")
    category = Category.query.get(form.get("category_id", type=int) or 0)
    if not category:
        errors.append("Please choose a category.")
    buy = _dec(form.get("purchase_price", "0"), "Purchase price", errors)
    sell = _dec(form.get("selling_price", "0"), "Selling price", errors)
    if sell < buy:
        errors.append("Selling price is lower than purchase price (this would sell at a loss).")
    min_stock = _int(form.get("min_stock_level", "0"), "Minimum stock level", errors)
    barcode = form.get("barcode", "").strip() or None
    if barcode:
        other = Medicine.query.filter_by(barcode=barcode).first()
        if other and (med is None or other.id != med.id):
            errors.append("That barcode is already used by another medicine.")
    strength, pack = form.get("strength", "").strip() or None, form.get("pack_size", "").strip() or None
    other = Medicine.query.filter_by(name=name, strength=strength, pack_size=pack).first()
    if name and other and (med is None or other.id != med.id):
        errors.append("A medicine with the same name, strength and pack size already exists.")
    data = dict(name=name, category=category, active_ingredient=form.get("active_ingredient", "").strip() or None,
                manufacturer=form.get("manufacturer", "").strip() or None, barcode=barcode,
                description=form.get("description", "").strip() or None,
                dosage_form=form.get("dosage_form", "").strip() or None, strength=strength, pack_size=pack,
                purchase_price=buy, selling_price=sell, min_stock_level=min_stock,
                requires_prescription=bool(form.get("requires_prescription")),
                is_temperature_sensitive=bool(form.get("is_temperature_sensitive")))
    return data, errors


@bp.route("/medicines/new", methods=["GET", "POST"])
@permission_required("medicine.manage")
def medicine_new():
    cats = Category.query.order_by(Category.name).all()
    if request.method == "POST":
        data, errors = _medicine_from_form(request.form)
        if errors:
            for e in errors:
                flash(e, "danger")
            return render_template("inventory/medicine_form.html", med=None, form=request.form, categories=cats), 400
        m = Medicine(**data)
        db.session.add(m)
        db.session.flush()
        log_activity("medicine_created", m.name)
        db.session.commit()
        flash(f"Medicine '{m.name}' added. Now add its first batch.", "success")
        return redirect(url_for("inventory.batch_new", medicine_id=m.id))
    return render_template("inventory/medicine_form.html", med=None, form={}, categories=cats)


@bp.route("/medicines/<int:medicine_id>")
@permission_required("medicine.view")
def medicine_detail(medicine_id):
    m = db.get_or_404(Medicine, medicine_id)
    alternatives = []
    if m.active_ingredient:
        alternatives = Medicine.query.filter(Medicine.active_ingredient == m.active_ingredient,
                                             Medicine.id != m.id, Medicine.is_active.is_(True)).all()
    bid = active_branch_id()
    return render_template("inventory/medicine_detail.html", m=m, alternatives=alternatives, status=batch_status,
                           batches=sorted(m.batches_in(bid), key=lambda b: b.expiry_date), bid=bid)


@bp.route("/medicines/<int:medicine_id>/edit", methods=["GET", "POST"])
@permission_required("medicine.manage")
def medicine_edit(medicine_id):
    m = db.get_or_404(Medicine, medicine_id)
    cats = Category.query.order_by(Category.name).all()
    if request.method == "POST":
        data, errors = _medicine_from_form(request.form, m)
        if errors:
            for e in errors:
                flash(e, "danger")
            return render_template("inventory/medicine_form.html", med=m, form=request.form, categories=cats), 400
        for k, v in data.items():
            setattr(m, k, v)
        m.is_active = request.form.get("is_active") != "0"
        log_activity("medicine_updated", m.name)
        db.session.commit()
        flash("Medicine updated.", "success")
        return redirect(url_for("inventory.medicine_detail", medicine_id=m.id))
    return render_template("inventory/medicine_form.html", med=m, form={}, categories=cats)


@bp.post("/medicines/<int:medicine_id>/delete")
@permission_required("medicine.manage")
def medicine_delete(medicine_id):
    m = db.get_or_404(Medicine, medicine_id)
    has_history = m.batches or SaleItem.query.filter_by(medicine_id=m.id).first()
    if has_history:
        m.is_active = False
        log_activity("medicine_deactivated", f"{m.name} (has stock/history, so it was deactivated, not deleted)")
        flash("This medicine has batches or history, so it was deactivated instead of deleted (records are kept).", "warning")
    else:
        log_activity("medicine_deleted", m.name)
        db.session.delete(m)
        flash("Medicine deleted.", "success")
    db.session.commit()
    return redirect(url_for("inventory.medicines"))


# ------------------------------------------------------------------ batches
@bp.route("/medicines/<int:medicine_id>/batches/new", methods=["GET", "POST"])
@permission_required("batch.manage")
def batch_new(medicine_id):
    m = db.get_or_404(Medicine, medicine_id)
    suppliers = Supplier.query.filter_by(is_active=True).order_by(Supplier.name).all()
    if request.method == "POST":
        f, errors = request.form, []
        number = f.get("batch_number", "").strip()
        if not number:
            errors.append("Batch number is required.")
        elif Batch.query.filter_by(medicine_id=m.id, batch_number=number, branch_id=active_branch_id()).first():
            errors.append("This medicine already has a batch with that number at this branch.")
        try:
            expiry = date.fromisoformat(f.get("expiry_date", ""))
            if expiry <= date.today():
                errors.append("Expiry date must be in the future (expired stock cannot be received).")
        except ValueError:
            expiry = date.today()
            errors.append("Please enter a valid expiry date.")
        qty = _int(f.get("quantity", "0"), "Quantity", errors, minimum=1)
        cost = _dec(f.get("purchase_price", m.purchase_price), "Purchase price", errors)
        supplier_id = f.get("supplier_id", type=int)
        if errors:
            for e in errors:
                flash(e, "danger")
            return render_template("inventory/batch_form.html", m=m, suppliers=suppliers, form=f), 400
        b = Batch(medicine=m, batch_number=number, expiry_date=expiry, purchase_price=cost,
                  quantity=0, supplier_id=supplier_id or None, branch_id=active_branch_id())
        db.session.add(b)
        db.session.flush()
        change_stock(b, qty, "purchase", f"Manual stock receipt, batch {number}", current_user,
                     reference_type="batch", reference_id=b.id)
        log_activity("batch_created", f"{m.name} batch {number} qty {qty}")
        db.session.commit()
        flash(f"Batch {number} added with {qty} units.", "success")
        return redirect(url_for("inventory.medicine_detail", medicine_id=m.id))
    return render_template("inventory/batch_form.html", m=m, suppliers=suppliers, form={})


# ------------------------------------------------------------------ inventory
@bp.route("/inventory")
@permission_required("inventory.view")
def stock():
    q = request.args.get("q", "").strip()
    flt = request.args.get("filter", "")
    query = Batch.query.join(Medicine).filter(Batch.branch_id == active_branch_id(),
                                              Batch.quantity > 0 if flt != "empty" else Batch.quantity == 0)
    if q:
        query = query.filter(db.or_(Medicine.name.ilike(f"%{q}%"), Batch.batch_number.ilike(f"%{q}%")))
    batches = query.order_by(Medicine.name, Batch.expiry_date).all()
    if flt in ("expired", "30", "60", "90"):
        wanted = {"expired": ["expired"], "30": ["30"], "60": ["30", "60"], "90": ["30", "60", "90"]}[flt]
        batches = [b for b in batches if batch_status(b) in wanted]
    valuation = sum((b.quantity * b.purchase_price for b in batches), Decimal("0"))
    return render_template("inventory/stock.html", batches=batches, q=q, flt=flt, valuation=valuation, status=batch_status)


@bp.post("/inventory/batch/<int:batch_id>/adjust")
@permission_required("inventory.manage")
def adjust(batch_id):
    b = db.get_or_404(Batch, batch_id)
    ensure_branch_access(b.branch_id)
    kind = request.form.get("kind", "")
    reason = request.form.get("reason", "").strip()
    errors = []
    qty = _int(request.form.get("quantity", "0"), "Quantity", errors, minimum=1)
    if kind not in ("damaged", "missing", "expired", "adjustment_add", "adjustment_remove"):
        errors.append("Choose a valid adjustment type.")
    if not reason:
        errors.append("A reason is required.")
    if kind == "expired" and not b.is_expired:
        errors.append("Only expired batches can be recorded as expired disposal.")
    if not errors:
        delta = qty if kind == "adjustment_add" else -qty
        mtype = "adjustment" if kind.startswith("adjustment") else kind
        try:
            change_stock(b, delta, mtype, reason, current_user, reference_type="batch", reference_id=b.id)
            log_activity("stock_" + mtype, f"{b.medicine.name} batch {b.batch_number}: {delta:+d} ({reason})")
            db.session.commit()
            flash("Stock updated and recorded in the movement history.", "success")
            return redirect(safe_next(request.form.get("next")) or url_for("inventory.stock"))
        except ValueError as e:
            errors.append(str(e))
    for e in errors:
        flash(e, "danger")
    return redirect(safe_next(request.form.get("next")) or url_for("inventory.stock"))


@bp.route("/inventory/movements")
@permission_required("inventory.view")
def movements():
    q = request.args.get("q", "").strip()
    mtype = request.args.get("type", "")
    query = StockMovement.query.join(Medicine, StockMovement.medicine_id == Medicine.id).filter(StockMovement.branch_id == active_branch_id())
    if q:
        query = query.filter(Medicine.name.ilike(f"%{q}%"))
    if mtype:
        query = query.filter(StockMovement.movement_type == mtype)
    return render_template("inventory/movements.html", rows=query.order_by(StockMovement.id.desc()).limit(300).all(),
                           q=q, mtype=mtype)
