import re

from flask import Blueprint, flash, redirect, render_template, request, url_for
from flask_login import current_user

from .extensions import db
from .models import Branch, Role, User
from .security import log_activity, permission_required, validate_password

bp = Blueprint("users", __name__, url_prefix="/settings/users")
USERNAME_RE = re.compile(r"^[a-z0-9_.]{3,30}$")


def active_admin_count():
    return User.query.join(Role).filter(Role.name == "Admin", User.is_active_account.is_(True)).count()


def _is_last_active_admin(user):
    return user.role.name == "Admin" and user.is_active_account and active_admin_count() <= 1


def _form_errors(form, editing=None):
    errors = []
    if not form.get("full_name", "").strip():
        errors.append("Full name is required.")
    if editing is None:
        username = form.get("username", "").strip().lower()
        if not USERNAME_RE.match(username):
            errors.append("Username must be 3-30 characters: letters, numbers, dot or underscore.")
        elif User.query.filter_by(username=username).first():
            errors.append("That username is already taken.")
        pw, confirm = form.get("password", ""), form.get("confirm_password", "")
        if pw != confirm:
            errors.append("Password and confirmation do not match.")
        else:
            err = validate_password(pw, username)
            if err:
                errors.append(err)
    email = form.get("email", "").strip()
    if email and not re.match(r"^[^@\s]+@[^@\s]+\.[^@\s]+$", email):
        errors.append("Email address is not valid.")
    if not Role.query.get(form.get("role_id", type=int) or 0):
        errors.append("Please choose a valid role.")
    return errors


@bp.route("/")
@permission_required("user.manage")
def index():
    q = request.args.get("q", "").strip()
    role = request.args.get("role", type=int)
    status = request.args.get("status", "")
    query = User.query
    if q:
        like = f"%{q}%"
        query = query.filter(db.or_(User.full_name.ilike(like), User.username.ilike(like)))
    if role:
        query = query.filter(User.role_id == role)
    if status in ("active", "inactive"):
        query = query.filter(User.is_active_account.is_(status == "active"))
    return render_template("users/index.html", users=query.order_by(User.full_name).all(),
                           roles=Role.query.order_by(Role.name).all(), q=q, role=role, status=status)


@bp.route("/new", methods=["GET", "POST"])
@permission_required("user.manage")
def new():
    roles = Role.query.order_by(Role.name).all()
    branches = Branch.query.order_by(Branch.id).all()
    if request.method == "POST":
        errors = _form_errors(request.form)
        if errors:
            for e in errors:
                flash(e, "danger")
            return render_template("users/form.html", roles=roles, branches=branches, user=None, form=request.form), 400
        u = User(full_name=request.form["full_name"].strip(), username=request.form["username"].strip().lower(),
                 email=request.form.get("email", "").strip() or None, phone=request.form.get("phone", "").strip() or None,
                 role_id=request.form.get("role_id", type=int), branch_id=request.form.get("branch_id", type=int) or None,
                 is_active_account=request.form.get("status") != "inactive")
        u.set_password(request.form["password"])
        db.session.add(u)
        db.session.flush()
        log_activity("user_created", f"{u.username} as {u.role.name}")
        db.session.commit()
        flash(f"User '{u.username}' created.", "success")
        return redirect(url_for("users.index"))
    return render_template("users/form.html", roles=roles, branches=branches, user=None, form={})


@bp.route("/<int:user_id>/edit", methods=["GET", "POST"])
@permission_required("user.manage")
def edit(user_id):
    u = db.get_or_404(User, user_id)
    roles = Role.query.order_by(Role.name).all()
    branches = Branch.query.order_by(Branch.id).all()
    if request.method == "POST":
        errors = _form_errors(request.form, editing=u)
        new_role = Role.query.get(request.form.get("role_id", type=int) or 0)
        new_active = request.form.get("status") != "inactive"
        if _is_last_active_admin(u) and (not new_active or (new_role and new_role.name != "Admin")):
            errors.append("You cannot demote or deactivate the last active Admin.")
        if u.id == current_user.id and not new_active:
            errors.append("You cannot deactivate your own account.")
        if errors:
            for e in errors:
                flash(e, "danger")
            return render_template("users/form.html", roles=roles, branches=branches, user=u, form=request.form), 400
        changes = []
        if new_role.id != u.role_id:
            changes.append(f"role {u.role.name} -> {new_role.name}")
        if new_active != u.is_active_account:
            changes.append("activated" if new_active else "deactivated")
        u.full_name = request.form["full_name"].strip()
        u.email = request.form.get("email", "").strip() or None
        u.phone = request.form.get("phone", "").strip() or None
        u.role_id, u.is_active_account = new_role.id, new_active
        u.branch_id = request.form.get("branch_id", type=int) or None
        log_activity("user_updated", f"{u.username}: {', '.join(changes) or 'details edited'}")
        db.session.commit()
        flash("User updated.", "success")
        return redirect(url_for("users.index"))
    return render_template("users/form.html", roles=roles, branches=branches, user=u, form={})


@bp.post("/<int:user_id>/toggle")
@permission_required("user.manage")
def toggle(user_id):
    u = db.get_or_404(User, user_id)
    if u.id == current_user.id:
        flash("You cannot deactivate your own account.", "danger")
    elif u.is_active_account and _is_last_active_admin(u):
        flash("You cannot deactivate the last active Admin.", "danger")
    else:
        u.is_active_account = not u.is_active_account
        log_activity("user_activated" if u.is_active_account else "user_deactivated", u.username)
        db.session.commit()
        flash(f"User '{u.username}' {'activated' if u.is_active_account else 'deactivated'}.", "success")
    return redirect(url_for("users.index"))


@bp.route("/<int:user_id>/reset-password", methods=["GET", "POST"])
@permission_required("user.manage")
def reset_password(user_id):
    u = db.get_or_404(User, user_id)
    if request.method == "POST":
        pw, confirm = request.form.get("password", ""), request.form.get("confirm_password", "")
        err = "Passwords do not match." if pw != confirm else validate_password(pw, u.username)
        if err:
            flash(err, "danger")
            return render_template("users/reset.html", user=u), 400
        u.set_password(pw)
        u.must_change_password = True
        u.failed_login_attempts, u.locked_until = 0, None
        log_activity("password_reset", f"admin reset password for {u.username}")
        db.session.commit()
        flash(f"Password reset for '{u.username}'. They must change it at next login.", "success")
        return redirect(url_for("users.index"))
    return render_template("users/reset.html", user=u)
