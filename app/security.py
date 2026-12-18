import hmac
import re
import secrets
from datetime import datetime, timezone
from functools import wraps

from flask import abort, request, session
from flask_login import current_user, login_required

from .extensions import db


def now():
    """Naive UTC time (SQLite stores naive datetimes)."""
    return datetime.now(timezone.utc).replace(tzinfo=None)


def csrf_token():
    if "_csrf" not in session:
        session["_csrf"] = secrets.token_hex(16)
    return session["_csrf"]


def check_csrf():
    sent = request.form.get("csrf_token", "") or request.headers.get("X-CSRF-Token", "")
    expected = session.get("_csrf", "")
    # An empty/missing token must never match an empty/missing session value.
    if not sent or not expected or not hmac.compare_digest(sent, expected):
        abort(400, "Invalid or missing security token. Please reload the page and try again.")


def permission_required(code):
    """Backend permission check. Hiding buttons in the UI is NOT security; this is."""
    def decorator(view):
        @wraps(view)
        def wrapper(*args, **kwargs):
            if not current_user.has_permission(code):
                abort(403)
            return view(*args, **kwargs)
        return login_required(wrapper)
    return decorator


def log_activity(action, details="", user=None):
    from .models import ActivityLog
    user = user or (current_user if current_user.is_authenticated else None)
    db.session.add(ActivityLog(user_id=user.id if user else None, action=action,
                               details=details[:500], ip_address=request.remote_addr))


def validate_password(password, username=""):
    if len(password) < 8:
        return "Password must be at least 8 characters."
    if not re.search(r"[A-Za-z]", password) or not re.search(r"\d", password):
        return "Password must contain at least one letter and one number."
    if username and password.lower() == username.lower():
        return "Password must not be the same as the username."
    return None


def safe_next(url):
    """Only allow redirects to paths inside this site."""
    return url if url and url.startswith("/") and not url.startswith("//") else None
