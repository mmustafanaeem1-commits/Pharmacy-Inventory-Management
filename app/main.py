from flask import Blueprint, abort, flash, redirect, render_template, request, session, url_for
from flask_login import current_user, login_required

from .extensions import db
from .models import Branch
from .security import permission_required, safe_next
from .services import active_branch_id, branch_summary, dashboard_stats

bp = Blueprint("main", __name__)


@bp.route("/")
@login_required
def root():
    from .auth import home_for
    return redirect(home_for(current_user))


@bp.route("/dashboard")
@permission_required("dashboard.view")
def dashboard():
    bid = active_branch_id()
    summaries = None
    if current_user.has_permission("branch.switch"):
        summaries = [(b, branch_summary(b.id)) for b in Branch.query.filter_by(is_active=True).order_by(Branch.id).all()]
    return render_template("dashboard.html", s=dashboard_stats(bid), summaries=summaries)


@bp.post("/branch/switch")
@permission_required("branch.switch")
def switch_branch():
    branch = db.session.get(Branch, request.form.get("branch_id", type=int) or 0)
    if not branch or not branch.is_active:
        abort(400, "Unknown branch.")
    session["branch_id"] = branch.id
    flash(f"Now working in {branch.name}. Stock, bills, expenses and sales shown are for this branch only.", "success")
    return redirect(safe_next(request.form.get("next")) or url_for("main.dashboard"))
