from datetime import date
from decimal import Decimal, InvalidOperation

from flask import Blueprint, flash, redirect, render_template, request, url_for
from sqlalchemy import func

from .extensions import db
from .models import Medicine, Purchase, PurchaseItem, Supplier
from .security import log_activity, permission_required
from .services import active_branch_id, ensure_branch_access, money, receive_purchase

bp = Blueprint("purchasing", __name__)


# ------------------------------------------------------------------ suppliers
@bp.route("/suppliers")
@permission_required("supplier.manage")
def suppliers():
    q = request.args.get("q", "").strip()
    query = Supplier.query
    if q:
        query = query.filter(db.or_(Supplier.name.ilike(f"%{q}%"), Supplier.contact_person.ilike(f"%{q}%")))
    rows, bid = [], active_branch_id()
    for s in query.order_by(Supplier.name).all():
        mine = [p for p in s.purchases if p.branch_id == bid]              # this branch's bills only
        outstanding = sum((p.total_amount - p.amount_paid for p in mine), Decimal("0"))
        rows.append({"s": s, "count": len(mine), "outstanding": outstanding})
    return render_template("purchasing/suppliers.html", rows=rows, q=q)


def _supplier_form(s=None):
    f = request.form
    errors = []
    name = f.get("name", "").strip()
    if not name:
        errors.append("Supplier name is required.")
    other = Supplier.query.filter(func.lower(Supplier.name) == name.lower()).first() if name else None
    if other and (s is None or other.id != s.id):
        errors.append("A supplier with that name already exists.")
    email = f.get("email", "").strip()
    if email and "@" not in email:
        errors.append("Email address is not valid.")
    return dict(name=name, contact_person=f.get("contact_person", "").strip() or None, phone=f.get("phone", "").strip() or None,
                email=email or None, address=f.get("address", "").strip() or None), errors


@bp.route("/suppliers/new", methods=["GET", "POST"])
@permission_required("supplier.manage")
def supplier_new():
    if request.method == "POST":
        data, errors = _supplier_form()
        if errors:
            [flash(e, "danger") for e in errors]
            return render_template("purchasing/supplier_form.html", s=None, form=request.form), 400
        s = Supplier(**data)
        db.session.add(s)
        log_activity("supplier_created", s.name)
        db.session.commit()
        flash("Supplier added.", "success")
        return redirect(url_for("purchasing.suppliers"))
    return render_template("purchasing/supplier_form.html", s=None, form={})


@bp.route("/suppliers/<int:sid>/edit", methods=["GET", "POST"])
@permission_required("supplier.manage")
def supplier_edit(sid):
    s = db.get_or_404(Supplier, sid)
    if request.method == "POST":
        data, errors = _supplier_form(s)
        if errors:
            [flash(e, "danger") for e in errors]
            return render_template("purchasing/supplier_form.html", s=s, form=request.form), 400
        for k, v in data.items():
            setattr(s, k, v)
        s.is_active = request.form.get("is_active") != "0"
        log_activity("supplier_updated", s.name)
        db.session.commit()
        flash("Supplier updated.", "success")
        return redirect(url_for("purchasing.supplier_detail", sid=s.id))
    return render_template("purchasing/supplier_form.html", s=s, form={})


@bp.route("/suppliers/<int:sid>")
@permission_required("supplier.manage")
def supplier_detail(sid):
    s = db.get_or_404(Supplier, sid)
    purchases = sorted((p for p in s.purchases if p.branch_id == active_branch_id()), key=lambda p: p.purchase_date, reverse=True)
    return render_template("purchasing/supplier_detail.html", s=s, purchases=purchases,
                           total=sum((p.total_amount for p in purchases), Decimal("0")),
                           outstanding=sum((p.total_amount - p.amount_paid for p in purchases), Decimal("0")))


@bp.route("/suppliers/compare")
@permission_required("supplier.manage")
def compare():
    mid = request.args.get("medicine_id", type=int)
    rows = []
    if mid:
        latest = {}
        for it in (PurchaseItem.query.join(Purchase).filter(PurchaseItem.medicine_id == mid)
                   .order_by(Purchase.purchase_date, Purchase.id)):
            latest[it.purchase.supplier_id] = it            # later purchases overwrite earlier ones
        rows = sorted(({"supplier": it.purchase.supplier, "cost": it.unit_cost, "date": it.purchase.purchase_date,
                        "qty": it.quantity} for it in latest.values()), key=lambda r: r["cost"])
    return render_template("purchasing/compare.html", rows=rows, mid=mid,
                           medicines=Medicine.query.filter_by(is_active=True).order_by(Medicine.name).all())


# ------------------------------------------------------------------ purchases
@bp.route("/purchases")
@permission_required("purchase.manage")
def purchases():
    status, sid = request.args.get("status", ""), request.args.get("supplier", type=int)
    query = Purchase.query.filter(Purchase.branch_id == active_branch_id())
    if status in ("unpaid", "partial", "paid"):
        query = query.filter(Purchase.payment_status == status)
    if sid:
        query = query.filter(Purchase.supplier_id == sid)
    return render_template("purchasing/purchases.html", rows=query.order_by(Purchase.purchase_date.desc(), Purchase.id.desc()).all(),
                           suppliers=Supplier.query.order_by(Supplier.name).all(), status=status, sid=sid)


@bp.route("/purchases/new", methods=["GET", "POST"])
@permission_required("purchase.manage")
def purchase_new():
    from flask_login import current_user
    suppliers = Supplier.query.filter_by(is_active=True).order_by(Supplier.name).all()
    meds = Medicine.query.filter_by(is_active=True).order_by(Medicine.name).all()
    if request.method == "POST":
        f, lines = request.form, []
        try:
            supplier = db.session.get(Supplier, f.get("supplier_id", type=int) or 0)
            if not supplier:
                raise ValueError("Choose a supplier.")
            for mid, bn, ex, q, c in zip(f.getlist("medicine_id"), f.getlist("batch_number"), f.getlist("expiry_date"),
                                         f.getlist("quantity"), f.getlist("unit_cost")):
                if not mid:
                    continue
                try:
                    lines.append({"medicine_id": int(mid), "batch_number": bn, "expiry_date": date.fromisoformat(ex),
                                  "quantity": int(q), "unit_cost": money(Decimal(c))})
                except (ValueError, InvalidOperation):
                    raise ValueError("Every purchase line needs a valid expiry date, quantity and unit cost.")
            try:
                paid = Decimal(f.get("amount_paid") or "0")
            except InvalidOperation:
                raise ValueError("Amount paid must be a number.")
            p = receive_purchase(supplier, lines, current_user, paid, notes=f.get("notes"), branch_id=active_branch_id())
            db.session.commit()
            flash(f"Purchase {p.purchase_number} received. Stock and batches updated.", "success")
            return redirect(url_for("purchasing.purchase_detail", pid=p.id))
        except ValueError as e:
            db.session.rollback()
            flash(str(e), "danger")
            return render_template("purchasing/purchase_form.html", suppliers=suppliers, meds=meds, form=f), 400
    return render_template("purchasing/purchase_form.html", suppliers=suppliers, meds=meds, form={})


@bp.route("/purchases/<int:pid>")
@permission_required("purchase.manage")
def purchase_detail(pid):
    p = db.get_or_404(Purchase, pid)
    ensure_branch_access(p.branch_id)
    return render_template("purchasing/purchase_detail.html", p=p)


@bp.post("/purchases/<int:pid>/pay")
@permission_required("purchase.manage")
def purchase_pay(pid):
    p = db.get_or_404(Purchase, pid)
    ensure_branch_access(p.branch_id)
    try:
        amount = money(Decimal(request.form.get("amount", "")))
    except InvalidOperation:
        amount = Decimal("-1")
    due = p.total_amount - p.amount_paid
    if amount <= 0 or amount > due:
        flash(f"Enter a payment between 0.01 and the outstanding Rs {due:,.2f}.", "danger")
    else:
        p.amount_paid += amount
        p.payment_status = "paid" if p.amount_paid >= p.total_amount else "partial"
        log_activity("supplier_payment", f"{p.purchase_number} paid {amount}")
        db.session.commit()
        flash("Payment recorded.", "success")
    return redirect(url_for("purchasing.purchase_detail", pid=p.id))
