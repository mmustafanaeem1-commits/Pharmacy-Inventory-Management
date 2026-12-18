import os
import sqlite3
import tempfile
from datetime import date, timedelta
from decimal import Decimal, InvalidOperation

from flask import Blueprint, abort, current_app, flash, redirect, render_template, request, send_file, url_for
from flask_login import current_user

from .extensions import db
from .models import Customer, Expense, Sale, TemperatureRecord
from .security import log_activity, now, permission_required
from .services import active_branch_id, ensure_branch_access, local_today, money

bp = Blueprint("ops", __name__)


# ------------------------------------------------------------------ customers (never need a login)
@bp.route("/customers")
@permission_required("customer.manage")
def customers():
    q = request.args.get("q", "").strip()
    query = Customer.query
    if q:
        query = query.filter(db.or_(Customer.name.ilike(f"%{q}%"), Customer.phone.ilike(f"%{q}%")))
    rows = []
    for c in query.order_by(Customer.name).all():
        rows.append({"c": c, "orders": len(c.sales), "total": sum((s.total for s in c.sales if s.status != "refunded"), Decimal("0"))})
    return render_template("ops/customers.html", rows=rows, q=q)


def _customer_data():
    f = request.form
    errors, name, email = [], f.get("name", "").strip(), f.get("email", "").strip()
    if not name:
        errors.append("Customer name is required.")
    if email and "@" not in email:
        errors.append("Email address is not valid.")
    return dict(name=name, phone=f.get("phone", "").strip() or None, email=email or None), errors


@bp.route("/customers/new", methods=["GET", "POST"])
@permission_required("customer.manage")
def customer_new():
    if request.method == "POST":
        data, errors = _customer_data()
        if errors:
            [flash(e, "danger") for e in errors]
            return render_template("ops/customer_form.html", c=None, form=request.form), 400
        db.session.add(Customer(**data))
        db.session.commit()
        flash("Customer added.", "success")
        return redirect(url_for("ops.customers"))
    return render_template("ops/customer_form.html", c=None, form={})


@bp.route("/customers/<int:cid>/edit", methods=["GET", "POST"])
@permission_required("customer.manage")
def customer_edit(cid):
    c = db.get_or_404(Customer, cid)
    if request.method == "POST":
        data, errors = _customer_data()
        if errors:
            [flash(e, "danger") for e in errors]
            return render_template("ops/customer_form.html", c=c, form=request.form), 400
        for k, v in data.items():
            setattr(c, k, v)
        db.session.commit()
        flash("Customer updated.", "success")
        return redirect(url_for("ops.customer_detail", cid=c.id))
    return render_template("ops/customer_form.html", c=c, form={})


@bp.route("/customers/<int:cid>")
@permission_required("customer.manage")
def customer_detail(cid):
    c = db.get_or_404(Customer, cid)
    sales = sorted(c.sales, key=lambda s: s.sale_date, reverse=True)
    return render_template("ops/customer_detail.html", c=c, sales=sales[:50],
                           total=sum((s.total for s in sales if s.status != "refunded"), Decimal("0")))


# ------------------------------------------------------------------ expenses
EXPENSE_CATEGORIES = ["Rent", "Salaries", "Electricity", "Internet / Phone", "Transport", "Maintenance", "Packaging", "Other"]


@bp.route("/expenses", methods=["GET", "POST"])
@permission_required("expense.manage")
def expenses():
    if request.method == "POST":
        f, errors = request.form, []
        try:
            amount = money(Decimal(f.get("amount", "")))
            if amount <= 0:
                raise InvalidOperation
        except InvalidOperation:
            amount = None
            errors.append("Amount must be a number greater than 0.")
        try:
            when = date.fromisoformat(f.get("expense_date", ""))
        except ValueError:
            when = None
            errors.append("Enter a valid date.")
        if f.get("category") not in EXPENSE_CATEGORIES:
            errors.append("Choose a category.")
        if f.get("payment_method") not in ("cash", "bank"):
            errors.append("Choose how it was paid.")
        if errors:
            [flash(e, "danger") for e in errors]
        else:
            e = Expense(category=f["category"], description=f.get("description", "").strip()[:255] or None, amount=amount,
                        expense_date=when, payment_method=f["payment_method"], created_by_id=current_user.id,
                        branch_id=active_branch_id())
            db.session.add(e)
            log_activity("expense_added", f"{e.category} Rs {amount}")
            db.session.commit()
            flash("Expense recorded.", "success")
            return redirect(url_for("ops.expenses"))
    month = request.args.get("month") or local_today().strftime("%Y-%m")
    try:
        y, m = map(int, month.split("-"))
        start = date(y, m, 1)
    except ValueError:
        start = local_today().replace(day=1)
    end = (start.replace(day=28) + timedelta(days=4)).replace(day=1) - timedelta(days=1)
    rows = (Expense.query.filter(Expense.expense_date >= start, Expense.expense_date <= end, Expense.branch_id == active_branch_id())
            .order_by(Expense.expense_date.desc()).all())
    return render_template("ops/expenses.html", rows=rows, month=start.strftime("%Y-%m"), categories=EXPENSE_CATEGORIES,
                           total=sum((e.amount for e in rows), Decimal("0")), today=local_today())


@bp.post("/expenses/<int:eid>/delete")
@permission_required("expense.manage")
def expense_delete(eid):
    e = db.get_or_404(Expense, eid)
    ensure_branch_access(e.branch_id)
    log_activity("expense_deleted", f"{e.category} Rs {e.amount} on {e.expense_date}")
    db.session.delete(e)
    db.session.commit()
    flash("Expense deleted (recorded in the activity log).", "success")
    return redirect(url_for("ops.expenses"))


# ------------------------------------------------------------------ temperature monitoring (manual entry; sensors optional)
@bp.route("/temperature", methods=["GET", "POST"])
@permission_required("temperature.manage")
def temperature():
    if request.method == "POST":
        f, errors = request.form, []
        try:
            temp, lo, hi = (Decimal(f.get(k, d)) for k, d in (("temperature_c", ""), ("safe_min", "2"), ("safe_max", "8")))
            if lo >= hi:
                errors.append("Safe minimum must be lower than the safe maximum.")
            if not -60 <= temp <= 60:
                errors.append("Temperature must be between -60 and 60 C.")
        except InvalidOperation:
            errors.append("Temperature and limits must be numbers.")
        if not f.get("location", "").strip():
            errors.append("Storage location is required.")
        if errors:
            [flash(e, "danger") for e in errors]
        else:
            rec = TemperatureRecord(location=f["location"].strip(), temperature_c=temp, safe_min=lo, safe_max=hi,
                                    recorded_by_id=current_user.id, branch_id=active_branch_id(), notes=f.get("notes", "").strip()[:255] or None)
            db.session.add(rec)
            if rec.out_of_range:
                log_activity("temperature_alert", f"{rec.location}: {temp} C outside {lo}-{hi} C")
            db.session.commit()
            flash("Reading recorded." if not rec.out_of_range else "ALERT: reading is outside the safe range. Check the storage and the medicines in it.",
                  "success" if not rec.out_of_range else "danger")
            return redirect(url_for("ops.temperature"))
    rows = (TemperatureRecord.query.filter(TemperatureRecord.branch_id == active_branch_id())
            .order_by(TemperatureRecord.recorded_at.desc()).limit(100).all())
    from .models import Medicine
    return render_template("ops/temperature.html", rows=rows, cold=Medicine.query.filter_by(is_temperature_sensitive=True, is_active=True).all())


# ------------------------------------------------------------------ backup (Admin)
@bp.route("/backup")
@permission_required("system.backup")
def backup():
    return render_template("ops/backup.html")


@bp.post("/backup/download")
@permission_required("system.backup")
def backup_download():
    uri = current_app.config["SQLALCHEMY_DATABASE_URI"]
    if not uri.startswith("sqlite:///") or uri == "sqlite://":
        abort(400, "Backup download works with the file-based SQLite database only.")
    src = sqlite3.connect(uri.replace("sqlite:///", "", 1))
    fd, tmp = tempfile.mkstemp(suffix=".db")
    os.close(fd)
    dst = sqlite3.connect(tmp)
    src.backup(dst)            # consistent snapshot even while the app is running
    dst.close()
    src.close()
    log_activity("backup_downloaded")
    db.session.commit()
    name = f"pharmacy-backup-{now():%Y%m%d-%H%M}.db"
    return send_file(tmp, as_attachment=True, download_name=name, mimetype="application/octet-stream")
