import os
import sqlite3
import time

from flask import Flask, flash, jsonify, redirect, render_template, request, send_from_directory, session, url_for
from flask_login import current_user, logout_user
from sqlalchemy import event
from sqlalchemy.engine import Engine

from .extensions import db, login_manager


@event.listens_for(Engine, "connect")
def _enable_sqlite_foreign_keys(dbapi_connection, _record):
    """SQLite ignores foreign keys unless this pragma is switched on per connection."""
    if isinstance(dbapi_connection, sqlite3.Connection):
        cur = dbapi_connection.cursor()
        cur.execute("PRAGMA foreign_keys=ON")
        cur.close()


def create_app(config_class="config.Config"):
    app = Flask(__name__, instance_relative_config=True)
    app.config.from_object(config_class)
    try:
        os.makedirs(app.instance_path, exist_ok=True)
    except OSError:          # read-only file system (Vercel): the database is remote, nothing is written here
        pass

    db.init_app(app)
    login_manager.init_app(app)

    from .models import User

    @login_manager.user_loader
    def load_user(user_id):
        return db.session.get(User, int(user_id))

    from . import api, auth, inventory, loyalty, main, ops, purchasing, reporting, sales, users
    from .security import check_csrf, csrf_token
    for module in (auth, main, users, inventory, sales, purchasing, ops, reporting, loyalty, api):
        app.register_blueprint(module.bp)

    app.jinja_env.globals["csrf_token"] = csrf_token

    @app.template_filter("local")
    def local_filter(dt):
        """Show a stored UTC time in the pharmacy's local time."""
        from datetime import timedelta
        return (dt + timedelta(hours=app.config["TIMEZONE_OFFSET_HOURS"])).strftime("%Y-%m-%d %H:%M") if dt else "-"

    NAV = [("main.dashboard", "Dashboard", "speedometer2", "dashboard.view"),
           ("sales.pos", "Sales & Billing", "receipt", "sales.create"),
           ("sales.history", "Sales History", "clock-history", "sales.view"),
           ("sales.shifts", "Cashier Shift", "cash-coin", "shift.manage"),
           ("inventory.medicines", "Medicines", "capsule", "medicine.view"),
           ("inventory.stock", "Inventory & Batches", "boxes", "inventory.view"),
           ("reports.expiry", "Expiry Management", "hourglass-split", "expiry.view"),
           ("purchasing.purchases", "Purchases", "cart-plus", "purchase.manage"),
           ("purchasing.suppliers", "Suppliers", "truck", "supplier.manage"),
           ("ops.customers", "Customers", "person-heart", "customer.manage"),
           ("loyalty.index", "Loyalty Points", "award", "loyalty.view"),
           ("ops.expenses", "Expenses", "wallet2", "expense.manage"),
           ("reports.insights", "Smart Insights", "lightbulb", "insights.view"),
           ("reports.index", "Reports", "bar-chart-line", "reports.view"),
           ("ops.temperature", "Temperature Log", "thermometer-snow", "temperature.manage"),
           ("inventory.movements", "Stock Movements", "arrow-left-right", "inventory.view"),
           ("users.index", "User Management", "people", "user.manage"),
           ("loyalty.settings", "Settings", "gear", "settings.manage"),
           ("ops.backup", "Backup", "database-down", "system.backup")]

    @app.context_processor
    def inject_nav():
        if current_user.is_authenticated:
            from .models import Branch
            from .services import active_branch_id
            bid = active_branch_id()
            return {"nav_items": [n for n in NAV if current_user.has_permission(n[3])],
                    "active_branch": db.session.get(Branch, bid) if bid else None,
                    "all_branches": Branch.query.filter_by(is_active=True).order_by(Branch.id).all()}
        return {"nav_items": [], "active_branch": None, "all_branches": []}

    @app.before_request
    def guards():
        if request.endpoint in (None, "static", "frontend"):
            return None
        if request.blueprint == "api":       # token-authenticated JSON API: no cookies, so no CSRF/session handling
            return None
        if request.method == "POST":
            check_csrf()
        if current_user.is_authenticated:
            last = session.get("last_active")
            if not current_user.is_active or (last and time.time() - last > app.config["INACTIVITY_TIMEOUT_MINUTES"] * 60):
                logout_user()
                session.clear()
                flash("You were logged out (inactivity or inactive account). Please sign in again.", "warning")
                return redirect(url_for("auth.login"))
            session["last_active"] = time.time()
            if (app.config["ENFORCE_FIRST_LOGIN_PASSWORD_CHANGE"] and current_user.must_change_password
                    and request.endpoint not in ("auth.change_password", "auth.logout")):
                flash("Please change your password before continuing.", "warning")
                return redirect(url_for("auth.change_password"))
        return None

    @app.errorhandler(403)
    def forbidden(_e):
        return render_template("error.html", code=403, message="You do not have permission to access this page."), 403

    @app.errorhandler(404)
    def not_found(_e):
        return render_template("error.html", code=404, message="Page not found."), 404

    @app.errorhandler(400)
    def bad_request(e):
        return render_template("error.html", code=400, message=getattr(e, "description", "Bad request.")), 400

    @app.get("/health")
    def health():
        return jsonify(status="ok", stage=10)

    # The separate browser frontend (../frontend). It talks to this backend only through /api/v1.
    web = os.path.join(os.path.dirname(app.root_path), "..", "frontend")

    @app.get("/app/")
    @app.get("/app/<path:name>")
    def frontend(name="index.html"):
        return send_from_directory(os.path.abspath(web), name)

    return app
