from decimal import Decimal, InvalidOperation

from flask import Blueprint, flash, jsonify, redirect, render_template, request, url_for
from flask_login import current_user
from sqlalchemy import func

from .extensions import db
from .models import Branch, Customer, LoyaltyTransaction, Setting
from .security import log_activity, permission_required
from .services import expire_points, loyalty_rules, points_expiring_soon, record_loyalty

bp = Blueprint("loyalty", __name__)


def _visible(query):
    """Admin sees every branch; others only their own branch's loyalty activity."""
    if current_user.has_permission("loyalty.all_branches") or not current_user.branch_id:
        return query
    return query.filter(LoyaltyTransaction.branch_id == current_user.branch_id)


# ------------------------------------------------------------------ POS lookup (balance only)
@bp.get("/api/customers/<int:cid>/loyalty")
@permission_required("sales.create")
def api_balance(cid):
    c = db.get_or_404(Customer, cid)
    expire_points(c, current_user)
    db.session.commit()
    r = loyalty_rules()
    return jsonify(id=c.id, name=c.name, points=c.loyalty_points, point_value=float(r["point_value"]),
                   rs_per_point=float(r["rs_per_point"]), expiring_soon=points_expiring_soon(c))


# ------------------------------------------------------------------ loyalty dashboard
@bp.route("/loyalty")
@permission_required("loyalty.view")
def index():
    q = request.args.get("q", "").strip()
    query = Customer.query
    if q:
        like = f"%{q}%"
        cond = [Customer.name.ilike(like), Customer.phone.ilike(like)]
        if q.isdigit():
            cond.append(Customer.id == int(q))
        query = query.filter(db.or_(*cond))
    rows = []
    for c in query.order_by(Customer.name).limit(200).all():
        tx = _visible(LoyaltyTransaction.query.filter_by(customer_id=c.id)).all()
        rows.append({"c": c, "earned": sum(t.points for t in tx if t.type == "earned"),
                     "redeemed": sum(-t.points for t in tx if t.type == "redeemed")})
    return render_template("loyalty/index.html", rows=rows, q=q, rules=loyalty_rules())


@bp.route("/loyalty/<int:cid>")
@permission_required("loyalty.view")
def detail(cid):
    c = db.get_or_404(Customer, cid)
    expire_points(c, current_user)
    db.session.commit()
    branch = request.args.get("branch", type=int)
    query = _visible(LoyaltyTransaction.query.filter_by(customer_id=c.id))
    if branch and current_user.has_permission("loyalty.all_branches"):
        query = query.filter(LoyaltyTransaction.branch_id == branch)
    txs = query.order_by(LoyaltyTransaction.id.desc()).all()
    return render_template("loyalty/detail.html", c=c, txs=txs, branches=Branch.query.all(), branch=branch,
                           earned=sum(t.points for t in txs if t.type == "earned"),
                           redeemed=sum(-t.points for t in txs if t.type == "redeemed"),
                           expiring=points_expiring_soon(c), rules=loyalty_rules())


@bp.post("/loyalty/<int:cid>/adjust")
@permission_required("loyalty.adjust")
def adjust(cid):
    c = db.get_or_404(Customer, cid)
    reason = request.form.get("reason", "").strip()
    try:
        pts = int(request.form.get("points", ""))
        if pts == 0:
            raise ValueError("Enter a non-zero number of points (negative to deduct).")
        if not reason:
            raise ValueError("A reason is required for every manual adjustment.")
        record_loyalty(c, "manual_adjustment", pts, current_user, reason=reason)
        log_activity("loyalty_adjusted", f"{c.name}: {pts:+d} points ({reason})")
        db.session.commit()
        flash(f"Adjusted by {pts:+d} points. New balance: {c.loyalty_points}.", "success")
    except ValueError as e:
        db.session.rollback()
        flash(str(e) if "invalid literal" not in str(e) else "Points must be a whole number.", "danger")
    return redirect(url_for("loyalty.detail", cid=c.id))


# ------------------------------------------------------------------ settings (Admin)
@bp.route("/settings", methods=["GET", "POST"])
@permission_required("settings.manage")
def settings():
    if request.method == "POST":
        f, errors = request.form, []
        try:
            rs = Decimal(f.get("loyalty_rs_per_point", ""))
            val = Decimal(f.get("loyalty_point_value", ""))
            months = int(f.get("loyalty_expiry_months", "0") or 0)
            if not Decimal("1") <= rs <= Decimal("1000000"):
                errors.append("Rupees per point must be between 1 and 1,000,000.")
            if not Decimal("0.01") <= val <= Decimal("10000"):
                errors.append("Value of one point must be between Rs 0.01 and Rs 10,000.")
            if not 0 <= months <= 120:
                errors.append("Points expiry must be 0 (never) to 120 months.")
        except (InvalidOperation, ValueError):
            errors.append("All loyalty settings must be valid numbers.")
        if errors:
            [flash(e, "danger") for e in errors]
        else:
            plain = lambda d: format(d.normalize(), "f")          # 50, not 5E+1
            for k, v in (("loyalty_rs_per_point", plain(rs)), ("loyalty_point_value", plain(val)),
                         ("loyalty_expiry_months", str(months))):
                row = db.session.get(Setting, k)
                if row:
                    row.value = v
                else:
                    db.session.add(Setting(key=k, value=v))
            log_activity("settings_changed", f"loyalty: Rs {rs} per point, point value Rs {val}, expiry {months} months")
            db.session.commit()
            flash("Loyalty settings saved. They apply to new sales only.", "success")
            return redirect(url_for("loyalty.settings"))
    return render_template("loyalty/settings.html", rules=loyalty_rules())
