from datetime import timedelta

from flask import (Blueprint, current_app, flash, redirect, render_template, request, session, url_for)
from flask_login import current_user, login_required, login_user, logout_user

from .extensions import db
from .models import LoginLog, User
from .security import log_activity, now, safe_next, validate_password

bp = Blueprint("auth", __name__)


def home_for(user):
    """Admin/Pharmacist land on the dashboard; Cashier lands on the billing screen."""
    return url_for("main.dashboard") if user.has_permission("dashboard.view") else url_for("sales.pos")


def _log(username, success, reason, user=None):
    db.session.add(LoginLog(user_id=user.id if user else None, username=username[:50], success=success,
                            reason=reason, ip_address=request.remote_addr))


@bp.route("/login", methods=["GET", "POST"])
def login():
    if current_user.is_authenticated:
        return redirect(home_for(current_user))
    if request.method == "POST":
        username = request.form.get("username", "").strip().lower()
        password = request.form.get("password", "")
        if not username or not password:
            flash("Please enter both username and password.", "warning")
            return render_template("login.html"), 400
        user = User.query.filter_by(username=username).first()
        cfg = current_app.config

        if user and user.locked_until and user.locked_until > now():
            mins = int((user.locked_until - now()).total_seconds() // 60) + 1
            _log(username, False, "account locked", user)
            db.session.commit()
            flash(f"Account temporarily locked after repeated failed attempts. Try again in about {mins} minute(s).", "danger")
            return render_template("login.html"), 423

        if user and user.check_password(password):
            if not user.is_active:
                _log(username, False, "account inactive", user)
                db.session.commit()
                flash("This account is inactive. Please contact the administrator.", "danger")
                return render_template("login.html"), 403
            user.failed_login_attempts = 0
            user.locked_until = None
            user.last_login_at = now()
            _log(username, True, "ok", user)
            db.session.commit()
            session.clear()
            login_user(user, remember=bool(request.form.get("remember")))
            session["last_active"] = __import__("time").time()
            return redirect(safe_next(request.args.get("next")) or home_for(user))

        if user:
            user.failed_login_attempts += 1
            if user.failed_login_attempts >= cfg["MAX_FAILED_LOGINS"]:
                user.locked_until = now() + timedelta(minutes=cfg["LOCKOUT_MINUTES"])
                user.failed_login_attempts = 0
                _log(username, False, "wrong password; account locked", user)
            else:
                _log(username, False, "wrong password", user)
        else:
            _log(username, False, "unknown username")
        db.session.commit()
        flash("Invalid username or password.", "danger")
        return render_template("login.html"), 401
    return render_template("login.html")


@bp.post("/logout")
@login_required
def logout():
    log_activity("logout")
    db.session.commit()
    logout_user()
    session.clear()
    flash("You have been logged out.", "success")
    return redirect(url_for("auth.login"))


@bp.route("/forgot-password")
def forgot_password():
    return render_template("forgot_password.html")


@bp.route("/change-password", methods=["GET", "POST"])
@login_required
def change_password():
    if request.method == "POST":
        current = request.form.get("current_password", "")
        new = request.form.get("new_password", "")
        confirm = request.form.get("confirm_password", "")
        error = None
        if not current_user.check_password(current):
            error = "Current password is incorrect."
        elif new != confirm:
            error = "New password and confirmation do not match."
        elif new == current:
            error = "New password must be different from the current password."
        else:
            error = validate_password(new, current_user.username)
        if error:
            flash(error, "danger")
        else:
            current_user.set_password(new)
            current_user.must_change_password = False
            log_activity("password_changed", f"user {current_user.username}")
            db.session.commit()
            flash("Password changed successfully.", "success")
            return redirect(home_for(current_user))
    return render_template("change_password.html")


@bp.route("/profile")
@login_required
def profile():
    return render_template("profile.html")
