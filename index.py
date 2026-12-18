
"""Vercel entry point."""
import os
import sys

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
BACKEND = os.path.join(ROOT, "backend")

if BACKEND not in sys.path:
    sys.path.insert(0, BACKEND)

from werkzeug.middleware.proxy_fix import ProxyFix
from app import create_app
from app.extensions import db
from app.models import User
from app.security import validate_password
from app.seed import seed_roles_and_permissions, seed_initial_users

for name in ("DATABASE_URL", "SECRET_KEY", "ADMIN_PASSWORD", "CASHIER_PASSWORD"):
    if not os.environ.get(name):
        raise RuntimeError(f"Add {name} in Vercel Environment Variables.")

app = create_app("config.VercelConfig")
app.wsgi_app = ProxyFix(app.wsgi_app, x_for=1, x_proto=1, x_host=1)

with app.app_context():
    # Create roles and default users if they do not exist.
    seed_roles_and_permissions()
    seed_initial_users()

    # Apply passwords configured in Vercel.
    for username, env_name in (
        ("mustafa", "ADMIN_PASSWORD"),
        ("alizeh", "CASHIER_PASSWORD"),
    ):
        user = User.query.filter_by(username=username).first()

        if user and user.check_password(username):
            password = os.environ[env_name]
            problem = validate_password(password, username)
            if problem:
                raise RuntimeError(f"{env_name}: {problem}")

            user.set_password(password)
            user.must_change_password = False
            db.session.commit()
