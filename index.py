"""Vercel entry point. The database is created once with supabase.sql, so nothing is seeded here."""
import os
import sys

from werkzeug.middleware.proxy_fix import ProxyFix

sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), "backend"))
from app import create_app  # noqa: E402
from app.extensions import db  # noqa: E402
from app.models import User  # noqa: E402
from app.security import validate_password  # noqa: E402

for name in ("DATABASE_URL", "SECRET_KEY", "ADMIN_PASSWORD", "CASHIER_PASSWORD"):
    if not os.environ.get(name):
        raise RuntimeError(f"Add {name} in Vercel > Settings > Environment Variables, then redeploy.")

app = create_app("config.VercelConfig")
app.wsgi_app = ProxyFix(app.wsgi_app, x_for=1, x_proto=1, x_host=1)

with app.app_context():     # replace demo passwords, only while an account still has one
    for username, env_name in (("mustafa", "ADMIN_PASSWORD"), ("alizeh", "CASHIER_PASSWORD")):
        user = User.query.filter_by(username=username).first()
        if user and user.check_password(username):
            problem = validate_password(os.environ[env_name], username)
            if problem:
                raise RuntimeError(f"{env_name}: {problem}")
            user.set_password(os.environ[env_name])
            user.must_change_password = False
            db.session.commit()
