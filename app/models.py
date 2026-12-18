"""Database models for the Pharmacy Inventory Management System (Stage 1).

Design notes
- One medicine has many batches; each batch has its own expiry date, cost and quantity.
- Every sale line points to a specific batch (needed for FEFO later).
- Every stock change must be written to StockMovement (reason, date, user).
- Customers are separate from employee User accounts.
"""
import secrets
from datetime import date, datetime, timezone

from flask_login import UserMixin
from werkzeug.security import check_password_hash, generate_password_hash

from .extensions import db


def utcnow():
    return datetime.now(timezone.utc)


# ---------------------------------------------------------------- access control
role_permissions = db.Table(
    "role_permissions",
    db.Column("role_id", db.Integer, db.ForeignKey("roles.id", ondelete="CASCADE"), primary_key=True),
    db.Column("permission_id", db.Integer, db.ForeignKey("permissions.id", ondelete="CASCADE"), primary_key=True),
)


class Role(db.Model):
    __tablename__ = "roles"
    id = db.Column(db.Integer, primary_key=True)
    name = db.Column(db.String(50), unique=True, nullable=False)
    description = db.Column(db.String(255))
    permissions = db.relationship("Permission", secondary=role_permissions, back_populates="roles")
    users = db.relationship("User", back_populates="role")

    def __repr__(self):
        return f"<Role {self.name}>"


class Permission(db.Model):
    __tablename__ = "permissions"
    id = db.Column(db.Integer, primary_key=True)
    code = db.Column(db.String(80), unique=True, nullable=False)
    description = db.Column(db.String(255))
    roles = db.relationship("Role", secondary=role_permissions, back_populates="permissions")


class Branch(db.Model):
    """A pharmacy branch. Customers and loyalty points are shared across all branches."""
    __tablename__ = "branches"
    id = db.Column(db.Integer, primary_key=True)
    name = db.Column(db.String(80), unique=True, nullable=False)
    address = db.Column(db.String(255))
    is_active = db.Column(db.Boolean, nullable=False, default=True)


class User(UserMixin, db.Model):
    """Employee login account (never used for customers)."""
    __tablename__ = "users"
    id = db.Column(db.Integer, primary_key=True)
    full_name = db.Column(db.String(120), nullable=False)
    username = db.Column(db.String(50), unique=True, nullable=False)  # stored lowercase
    email = db.Column(db.String(120))
    phone = db.Column(db.String(30))
    password_hash = db.Column(db.String(255), nullable=False)
    role_id = db.Column(db.Integer, db.ForeignKey("roles.id"), nullable=False)
    branch_id = db.Column(db.Integer, db.ForeignKey("branches.id"))
    is_active_account = db.Column(db.Boolean, nullable=False, default=True)
    must_change_password = db.Column(db.Boolean, nullable=False, default=False)
    failed_login_attempts = db.Column(db.Integer, nullable=False, default=0)
    locked_until = db.Column(db.DateTime)
    last_login_at = db.Column(db.DateTime)
    created_at = db.Column(db.DateTime, nullable=False, default=utcnow)

    role = db.relationship("Role", back_populates="users")
    branch = db.relationship("Branch")

    __table_args__ = (
        db.CheckConstraint("failed_login_attempts >= 0", name="ck_users_failed_attempts"),
    )

    # Flask-Login reads `is_active`
    @property
    def is_active(self):
        return bool(self.is_active_account)

    def set_password(self, raw_password):
        self.password_hash = generate_password_hash(raw_password)  # salted scrypt

    def check_password(self, raw_password):
        return check_password_hash(self.password_hash, raw_password)

    def has_permission(self, code):
        return any(p.code == code for p in self.role.permissions)

    def __repr__(self):
        return f"<User {self.username} ({self.role.name if self.role else '?'})>"


# ---------------------------------------------------------------- catalogue
class Category(db.Model):
    __tablename__ = "categories"
    id = db.Column(db.Integer, primary_key=True)
    name = db.Column(db.String(80), unique=True, nullable=False)
    description = db.Column(db.String(255))
    medicines = db.relationship("Medicine", back_populates="category")


class Medicine(db.Model):
    __tablename__ = "medicines"
    id = db.Column(db.Integer, primary_key=True)
    name = db.Column(db.String(120), nullable=False)
    active_ingredient = db.Column(db.String(160))
    category_id = db.Column(db.Integer, db.ForeignKey("categories.id"), nullable=False)
    manufacturer = db.Column(db.String(120))
    barcode = db.Column(db.String(50), unique=True)
    description = db.Column(db.Text)
    dosage_form = db.Column(db.String(40))
    strength = db.Column(db.String(40))
    pack_size = db.Column(db.String(60))
    purchase_price = db.Column(db.Numeric(10, 2), nullable=False, default=0)
    selling_price = db.Column(db.Numeric(10, 2), nullable=False, default=0)
    min_stock_level = db.Column(db.Integer, nullable=False, default=10)
    requires_prescription = db.Column(db.Boolean, nullable=False, default=False)
    is_temperature_sensitive = db.Column(db.Boolean, nullable=False, default=False)
    is_active = db.Column(db.Boolean, nullable=False, default=True)
    created_at = db.Column(db.DateTime, nullable=False, default=utcnow)

    category = db.relationship("Category", back_populates="medicines")
    batches = db.relationship("Batch", back_populates="medicine", cascade="all, delete-orphan")

    __table_args__ = (
        db.UniqueConstraint("name", "strength", "pack_size", name="uq_medicine_identity"),
        db.CheckConstraint("purchase_price >= 0", name="ck_medicine_purchase_price"),
        db.CheckConstraint("selling_price >= 0", name="ck_medicine_selling_price"),
        db.CheckConstraint("min_stock_level >= 0", name="ck_medicine_min_stock"),
    )

    @property
    def sellable_quantity(self):
        """Stock that can be sold today (expired batches excluded)."""
        today = date.today()
        return sum(b.quantity for b in self.batches if b.expiry_date >= today)

    @property
    def total_quantity(self):
        return sum(b.quantity for b in self.batches)

    def batches_in(self, branch_id):
        return [b for b in self.batches if b.branch_id == branch_id]

    def sellable_in(self, branch_id):
        """Stock this branch can sell today (expired batches excluded)."""
        today = date.today()
        return sum(b.quantity for b in self.batches_in(branch_id) if b.expiry_date >= today)

    def expired_in(self, branch_id):
        today = date.today()
        return sum(b.quantity for b in self.batches_in(branch_id) if b.expiry_date < today)

    def total_in(self, branch_id):
        return sum(b.quantity for b in self.batches_in(branch_id))

    @property
    def expired_quantity(self):
        """Units sitting in expired batches: kept apart from sellable stock and never sold."""
        today = date.today()
        return sum(b.quantity for b in self.batches if b.expiry_date < today)


class Batch(db.Model):
    __tablename__ = "batches"
    id = db.Column(db.Integer, primary_key=True)
    medicine_id = db.Column(db.Integer, db.ForeignKey("medicines.id"), nullable=False)
    supplier_id = db.Column(db.Integer, db.ForeignKey("suppliers.id"))
    branch_id = db.Column(db.Integer, db.ForeignKey("branches.id"))      # every batch of stock belongs to ONE branch
    batch_number = db.Column(db.String(60), nullable=False)
    expiry_date = db.Column(db.Date, nullable=False)
    purchase_price = db.Column(db.Numeric(10, 2), nullable=False, default=0)
    quantity = db.Column(db.Integer, nullable=False, default=0)
    received_date = db.Column(db.Date, nullable=False, default=date.today)

    medicine = db.relationship("Medicine", back_populates="batches")
    supplier = db.relationship("Supplier", back_populates="batches")
    branch = db.relationship("Branch")

    __table_args__ = (
        db.UniqueConstraint("medicine_id", "branch_id", "batch_number", name="uq_batch_per_branch"),
        db.CheckConstraint("quantity >= 0", name="ck_batch_quantity"),
        db.CheckConstraint("purchase_price >= 0", name="ck_batch_purchase_price"),
    )

    @property
    def is_expired(self):
        return self.expiry_date < date.today()

    @property
    def days_to_expiry(self):
        return (self.expiry_date - date.today()).days


# ---------------------------------------------------------------- suppliers & purchases
class Supplier(db.Model):
    __tablename__ = "suppliers"
    id = db.Column(db.Integer, primary_key=True)
    name = db.Column(db.String(120), unique=True, nullable=False)
    contact_person = db.Column(db.String(120))
    phone = db.Column(db.String(30))
    email = db.Column(db.String(120))
    address = db.Column(db.String(255))
    is_active = db.Column(db.Boolean, nullable=False, default=True)
    created_at = db.Column(db.DateTime, nullable=False, default=utcnow)

    batches = db.relationship("Batch", back_populates="supplier")
    purchases = db.relationship("Purchase", back_populates="supplier")


class Purchase(db.Model):
    __tablename__ = "purchases"
    id = db.Column(db.Integer, primary_key=True)
    purchase_number = db.Column(db.String(40), unique=True, nullable=False)
    supplier_id = db.Column(db.Integer, db.ForeignKey("suppliers.id"), nullable=False)
    branch_id = db.Column(db.Integer, db.ForeignKey("branches.id"))      # the branch that received the goods and owes the bill
    created_by_id = db.Column(db.Integer, db.ForeignKey("users.id"), nullable=False)
    purchase_date = db.Column(db.Date, nullable=False, default=date.today)
    total_amount = db.Column(db.Numeric(12, 2), nullable=False, default=0)
    amount_paid = db.Column(db.Numeric(12, 2), nullable=False, default=0)
    payment_status = db.Column(db.String(20), nullable=False, default="unpaid")
    notes = db.Column(db.String(255))

    supplier = db.relationship("Supplier", back_populates="purchases")
    branch = db.relationship("Branch")
    created_by = db.relationship("User")
    items = db.relationship("PurchaseItem", back_populates="purchase", cascade="all, delete-orphan")

    __table_args__ = (
        db.CheckConstraint("total_amount >= 0", name="ck_purchase_total"),
        db.CheckConstraint("amount_paid >= 0", name="ck_purchase_paid"),
        db.CheckConstraint("payment_status IN ('unpaid','partial','paid')", name="ck_purchase_status"),
    )


class PurchaseItem(db.Model):
    __tablename__ = "purchase_items"
    id = db.Column(db.Integer, primary_key=True)
    purchase_id = db.Column(db.Integer, db.ForeignKey("purchases.id"), nullable=False)
    medicine_id = db.Column(db.Integer, db.ForeignKey("medicines.id"), nullable=False)
    batch_id = db.Column(db.Integer, db.ForeignKey("batches.id"))
    quantity = db.Column(db.Integer, nullable=False)
    unit_cost = db.Column(db.Numeric(10, 2), nullable=False)
    line_total = db.Column(db.Numeric(12, 2), nullable=False)

    purchase = db.relationship("Purchase", back_populates="items")
    medicine = db.relationship("Medicine")
    batch = db.relationship("Batch")

    __table_args__ = (
        db.CheckConstraint("quantity > 0", name="ck_purchase_item_qty"),
        db.CheckConstraint("unit_cost >= 0", name="ck_purchase_item_cost"),
    )


# ---------------------------------------------------------------- customers & sales
class Customer(db.Model):
    """Customers never log in. Phone/email are optional."""
    __tablename__ = "customers"
    id = db.Column(db.Integer, primary_key=True)
    name = db.Column(db.String(120), nullable=False)
    phone = db.Column(db.String(30))
    email = db.Column(db.String(120))
    loyalty_points = db.Column(db.Integer, nullable=False, default=0)
    created_at = db.Column(db.DateTime, nullable=False, default=utcnow)

    sales = db.relationship("Sale", back_populates="customer")
    loyalty_transactions = db.relationship("LoyaltyTransaction", back_populates="customer",
                                           order_by="LoyaltyTransaction.id")

    __table_args__ = (db.CheckConstraint("loyalty_points >= 0", name="ck_customer_points"),)


class Sale(db.Model):
    __tablename__ = "sales"
    id = db.Column(db.Integer, primary_key=True)
    invoice_number = db.Column(db.String(40), unique=True, nullable=False)
    # Random, unguessable token used for the public QR receipt link (Stage 6)
    receipt_token = db.Column(db.String(64), unique=True, nullable=False, default=lambda: secrets.token_urlsafe(24))
    customer_id = db.Column(db.Integer, db.ForeignKey("customers.id"))  # optional
    branch_id = db.Column(db.Integer, db.ForeignKey("branches.id"))
    # Idempotency key from the POS: the same key can never create a second sale (or award points twice)
    request_id = db.Column(db.String(64), unique=True)
    loyalty_points_before = db.Column(db.Integer, nullable=False, default=0, server_default="0")
    loyalty_points_used = db.Column(db.Integer, nullable=False, default=0, server_default="0")
    loyalty_discount = db.Column(db.Numeric(12, 2), nullable=False, default=0, server_default="0")
    loyalty_points_earned = db.Column(db.Integer, nullable=False, default=0, server_default="0")
    loyalty_points_after = db.Column(db.Integer, nullable=False, default=0, server_default="0")
    cashier_id = db.Column(db.Integer, db.ForeignKey("users.id"), nullable=False)
    sale_date = db.Column(db.DateTime, nullable=False, default=utcnow)
    subtotal = db.Column(db.Numeric(12, 2), nullable=False, default=0)
    discount = db.Column(db.Numeric(12, 2), nullable=False, default=0)
    tax = db.Column(db.Numeric(12, 2), nullable=False, default=0)
    total = db.Column(db.Numeric(12, 2), nullable=False, default=0)
    payment_method = db.Column(db.String(20), nullable=False, default="cash")
    status = db.Column(db.String(20), nullable=False, default="completed")

    customer = db.relationship("Customer", back_populates="sales")
    branch = db.relationship("Branch")
    cashier = db.relationship("User")
    items = db.relationship("SaleItem", back_populates="sale", cascade="all, delete-orphan")

    __table_args__ = (
        db.CheckConstraint("subtotal >= 0 AND discount >= 0 AND tax >= 0 AND total >= 0", name="ck_sale_amounts"),
        db.CheckConstraint("payment_method IN ('cash','card','online')", name="ck_sale_payment"),
        db.CheckConstraint("status IN ('completed','partially_refunded','refunded')", name="ck_sale_status"),
    )


class SaleItem(db.Model):
    __tablename__ = "sale_items"
    id = db.Column(db.Integer, primary_key=True)
    sale_id = db.Column(db.Integer, db.ForeignKey("sales.id"), nullable=False)
    medicine_id = db.Column(db.Integer, db.ForeignKey("medicines.id"), nullable=False)
    batch_id = db.Column(db.Integer, db.ForeignKey("batches.id"), nullable=False)  # FEFO batch
    quantity = db.Column(db.Integer, nullable=False)
    unit_price = db.Column(db.Numeric(10, 2), nullable=False)
    line_total = db.Column(db.Numeric(12, 2), nullable=False)

    sale = db.relationship("Sale", back_populates="items")
    medicine = db.relationship("Medicine")
    batch = db.relationship("Batch")

    __table_args__ = (
        db.CheckConstraint("quantity > 0", name="ck_sale_item_qty"),
        db.CheckConstraint("unit_price >= 0", name="ck_sale_item_price"),
    )


# ---------------------------------------------------------------- stock ledger
class StockMovement(db.Model):
    """Append-only history of every stock change."""
    __tablename__ = "stock_movements"
    id = db.Column(db.Integer, primary_key=True)
    medicine_id = db.Column(db.Integer, db.ForeignKey("medicines.id"), nullable=False)
    batch_id = db.Column(db.Integer, db.ForeignKey("batches.id"), nullable=False)
    branch_id = db.Column(db.Integer, db.ForeignKey("branches.id"))
    movement_type = db.Column(db.String(20), nullable=False)
    quantity_change = db.Column(db.Integer, nullable=False)   # +in / -out
    quantity_after = db.Column(db.Integer, nullable=False)
    reason = db.Column(db.String(255), nullable=False)
    reference_type = db.Column(db.String(30))   # e.g. 'purchase', 'sale'
    reference_id = db.Column(db.Integer)
    user_id = db.Column(db.Integer, db.ForeignKey("users.id"), nullable=False)
    created_at = db.Column(db.DateTime, nullable=False, default=utcnow)

    medicine = db.relationship("Medicine")
    batch = db.relationship("Batch")
    user = db.relationship("User")

    __table_args__ = (
        db.CheckConstraint("quantity_change <> 0", name="ck_movement_nonzero"),
        db.CheckConstraint("quantity_after >= 0", name="ck_movement_after"),
        db.CheckConstraint(
            "movement_type IN ('purchase','sale','return','adjustment','damaged','expired','missing','transfer')",
            name="ck_movement_type",
        ),
    )


# ---------------------------------------------------------------- security logs
class LoginLog(db.Model):
    """Every login attempt (successful or not)."""
    __tablename__ = "login_logs"
    id = db.Column(db.Integer, primary_key=True)
    user_id = db.Column(db.Integer, db.ForeignKey("users.id"))
    username = db.Column(db.String(50), nullable=False)
    success = db.Column(db.Boolean, nullable=False)
    reason = db.Column(db.String(120))
    ip_address = db.Column(db.String(64))
    created_at = db.Column(db.DateTime, nullable=False, default=utcnow)


class ActivityLog(db.Model):
    """Audit trail of important actions (user management, stock changes, ...)."""
    __tablename__ = "activity_logs"
    id = db.Column(db.Integer, primary_key=True)
    user_id = db.Column(db.Integer, db.ForeignKey("users.id"))
    action = db.Column(db.String(80), nullable=False)
    details = db.Column(db.String(500))
    ip_address = db.Column(db.String(64))
    created_at = db.Column(db.DateTime, nullable=False, default=utcnow)

    user = db.relationship("User")


# ---------------------------------------------------------------- returns, expenses, shifts, temperature
class Return(db.Model):
    """A customer return/refund of items from one sale line."""
    __tablename__ = "returns"
    id = db.Column(db.Integer, primary_key=True)
    sale_id = db.Column(db.Integer, db.ForeignKey("sales.id"), nullable=False)
    sale_item_id = db.Column(db.Integer, db.ForeignKey("sale_items.id"), nullable=False)
    quantity = db.Column(db.Integer, nullable=False)
    refund_amount = db.Column(db.Numeric(12, 2), nullable=False)
    reason = db.Column(db.String(255), nullable=False)
    restocked = db.Column(db.Boolean, nullable=False, default=False)
    user_id = db.Column(db.Integer, db.ForeignKey("users.id"), nullable=False)
    created_at = db.Column(db.DateTime, nullable=False, default=utcnow)

    sale = db.relationship("Sale")
    sale_item = db.relationship("SaleItem")
    user = db.relationship("User")

    __table_args__ = (
        db.CheckConstraint("quantity > 0", name="ck_return_qty"),
        db.CheckConstraint("refund_amount >= 0", name="ck_return_amount"),
    )


class Expense(db.Model):
    __tablename__ = "expenses"
    id = db.Column(db.Integer, primary_key=True)
    category = db.Column(db.String(60), nullable=False)
    description = db.Column(db.String(255))
    amount = db.Column(db.Numeric(12, 2), nullable=False)
    expense_date = db.Column(db.Date, nullable=False, default=date.today)
    payment_method = db.Column(db.String(10), nullable=False, default="cash")
    branch_id = db.Column(db.Integer, db.ForeignKey("branches.id"))
    created_by_id = db.Column(db.Integer, db.ForeignKey("users.id"), nullable=False)
    created_at = db.Column(db.DateTime, nullable=False, default=utcnow)

    created_by = db.relationship("User")
    branch = db.relationship("Branch")

    __table_args__ = (
        db.CheckConstraint("amount > 0", name="ck_expense_amount"),
        db.CheckConstraint("payment_method IN ('cash','bank')", name="ck_expense_method"),
    )


class CashierShift(db.Model):
    __tablename__ = "cashier_shifts"
    id = db.Column(db.Integer, primary_key=True)
    user_id = db.Column(db.Integer, db.ForeignKey("users.id"), nullable=False)
    branch_id = db.Column(db.Integer, db.ForeignKey("branches.id"))
    opened_at = db.Column(db.DateTime, nullable=False, default=utcnow)
    closed_at = db.Column(db.DateTime)
    opening_cash = db.Column(db.Numeric(12, 2), nullable=False, default=0)
    expected_cash = db.Column(db.Numeric(12, 2))
    actual_cash = db.Column(db.Numeric(12, 2))
    difference = db.Column(db.Numeric(12, 2))
    notes = db.Column(db.String(255))

    user = db.relationship("User")

    __table_args__ = (db.CheckConstraint("opening_cash >= 0", name="ck_shift_opening"),)


class TemperatureRecord(db.Model):
    """Manual (or sensor-fed) storage temperature log for cold-chain medicines."""
    __tablename__ = "temperature_records"
    id = db.Column(db.Integer, primary_key=True)
    location = db.Column(db.String(80), nullable=False)
    temperature_c = db.Column(db.Numeric(5, 2), nullable=False)
    safe_min = db.Column(db.Numeric(5, 2), nullable=False, default=2)
    safe_max = db.Column(db.Numeric(5, 2), nullable=False, default=8)
    branch_id = db.Column(db.Integer, db.ForeignKey("branches.id"))
    recorded_by_id = db.Column(db.Integer, db.ForeignKey("users.id"), nullable=False)
    recorded_at = db.Column(db.DateTime, nullable=False, default=utcnow)
    notes = db.Column(db.String(255))

    recorded_by = db.relationship("User")

    @property
    def out_of_range(self):
        return self.temperature_c < self.safe_min or self.temperature_c > self.safe_max


# ---------------------------------------------------------------- settings & loyalty
class Setting(db.Model):
    """Admin-configurable key/value settings (loyalty rules, ...)."""
    __tablename__ = "settings"
    key = db.Column(db.String(60), primary_key=True)
    value = db.Column(db.String(120), nullable=False)


class LoyaltyTransaction(db.Model):
    """Complete, append-only history of loyalty points. The customer's balance is never changed without a row here."""
    __tablename__ = "loyalty_transactions"
    id = db.Column(db.Integer, primary_key=True)
    customer_id = db.Column(db.Integer, db.ForeignKey("customers.id"), nullable=False)
    sale_id = db.Column(db.Integer, db.ForeignKey("sales.id"))
    branch_id = db.Column(db.Integer, db.ForeignKey("branches.id"))
    type = db.Column(db.String(20), nullable=False)
    points = db.Column(db.Integer, nullable=False)           # +added / -deducted
    balance_after = db.Column(db.Integer, nullable=False)
    reason = db.Column(db.String(255))
    expires_at = db.Column(db.DateTime)                      # only for 'earned' when a points-expiry policy is set
    user_id = db.Column(db.Integer, db.ForeignKey("users.id"), nullable=False)
    created_at = db.Column(db.DateTime, nullable=False, default=utcnow)

    customer = db.relationship("Customer", back_populates="loyalty_transactions")
    sale = db.relationship("Sale")
    branch = db.relationship("Branch")
    user = db.relationship("User")

    __table_args__ = (
        db.CheckConstraint("type IN ('earned','redeemed','refund_adjustment','manual_adjustment','expired')", name="ck_loyalty_type"),
        db.CheckConstraint("points <> 0", name="ck_loyalty_nonzero"),
        db.CheckConstraint("balance_after >= 0", name="ck_loyalty_balance"),
        # A sale can be awarded points once and redeem points once, even if submitted repeatedly.
        db.Index("ux_loyalty_one_per_sale", "sale_id", "type", unique=True,
                 sqlite_where=db.text("type IN ('earned','redeemed')"),
                 postgresql_where=db.text("type IN ('earned','redeemed')")),
    )
