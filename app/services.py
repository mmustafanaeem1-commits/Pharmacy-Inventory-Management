from datetime import date, datetime, time, timedelta
from decimal import Decimal

from flask import current_app
from sqlalchemy import func

from .extensions import db
from .models import (Batch, Branch, CashierShift, Customer, Expense, LoyaltyTransaction, Medicine, Purchase, PurchaseItem,
                     Return, Sale, SaleItem, Setting, StockMovement)
from .security import log_activity, now

CENT = Decimal("0.01")


def money(x):
    return Decimal(str(x or 0)).quantize(CENT)


# ------------------------------------------------------------------ time (stored in UTC, shown in local time)
def tz_offset():
    return timedelta(hours=current_app.config["TIMEZONE_OFFSET_HOURS"])


def local_date(dt):
    return (dt + tz_offset()).date()


def local_today():
    return local_date(now())


def day_range_utc(start, end):
    """UTC [start, end) covering local dates start..end inclusive."""
    off = tz_offset()
    return (datetime.combine(start, time()) - off, datetime.combine(end + timedelta(days=1), time()) - off)


def change_stock(batch, delta, movement_type, reason, user, reference_type=None, reference_id=None):
    """The ONLY way stock should change: updates the batch and writes the ledger row together."""
    if delta == 0:
        raise ValueError("Quantity change cannot be zero.")
    if not reason or not reason.strip():
        raise ValueError("A reason is required for every stock change.")
    new_qty = batch.quantity + delta
    if new_qty < 0:
        raise ValueError(f"Not enough stock in batch {batch.batch_number} (available {batch.quantity}).")
    batch.quantity = new_qty
    db.session.add(StockMovement(medicine_id=batch.medicine_id, batch=batch, branch_id=batch.branch_id, movement_type=movement_type,
                                 quantity_change=delta, quantity_after=new_qty, reason=reason.strip(),
                                 reference_type=reference_type, reference_id=reference_id, user_id=user.id))


def batch_status(b):
    if b.is_expired:
        return "expired"
    d = b.days_to_expiry
    return "30" if d <= 30 else "60" if d <= 60 else "90" if d <= 90 else "ok"


def dashboard_stats(branch_id=None):
    """Everything on the dashboard for ONE branch: its own stock, expiry, unpaid bills, sales and profit."""
    from . import analytics, reports
    from .models import ActivityLog
    branch_id = branch_id or default_branch_id()
    today = local_today()
    meds = Medicine.query.filter_by(is_active=True).all()
    batches = Batch.query.filter(Batch.quantity > 0, Batch.branch_id == branch_id).all()
    value = lambda bs: sum((b.quantity * b.purchase_price for b in bs), Decimal("0"))
    expired = [b for b in batches if b.is_expired]
    near = [b for b in batches if not b.is_expired and b.days_to_expiry <= 90]
    low = [m for m in meds if m.sellable_in(branch_id) < m.min_stock_level]

    by_cat = {}
    for b in batches:
        by_cat[b.medicine.category.name] = by_cat.get(b.medicine.category.name, Decimal("0")) + b.quantity * b.purchase_price
    buckets = {"Expired": 0, "0-30 days": 0, "31-60 days": 0, "61-90 days": 0, "90+ days": 0}
    for b in batches:
        key = {"expired": "Expired", "30": "0-30 days", "60": "31-60 days", "90": "61-90 days", "ok": "90+ days"}[batch_status(b)]
        buckets[key] += 1

    month_fin = reports.financials(today.replace(day=1), today, branch_id)
    today_fin = reports.financials(today, today, branch_id)
    trend = reports.daily_figures(today - timedelta(days=13), today, branch_id)
    labels = [d.strftime("%d %b") for d in trend]
    revenue = [float(v["revenue"] - v["refunds"]) for v in trend.values()]
    profit = [float(v["revenue"] - v["refunds"] - (v["cogs"] - v["returned_cogs"])) for v in trend.values()]

    fc = analytics.forecasts(branch_id)
    urgent = [r for r in fc if r["status"] in ("urgent", "out") and r["medicine"].total_in(branch_id) > 0]
    dead = analytics.dead_stock(branch_id)
    unpaid = Purchase.query.filter(Purchase.branch_id == branch_id, Purchase.payment_status != "paid").all()
    alerts = []
    if expired:
        alerts.append(("danger", f"{len(expired)} expired batch(es) at this branch are blocked from sale and need disposal.", "reports.expiry"))
    n30 = len([b for b in near if b.days_to_expiry <= 30])
    if n30:
        alerts.append(("warning", f"{n30} batch(es) expire within 30 days.", "reports.expiry"))
    blocked = ActivityLog.query.filter(ActivityLog.action == "expired_sale_blocked", ActivityLog.created_at >= now() - timedelta(days=30),
                                       ActivityLog.details.like(f"%branch {branch_id})%")).count()
    if blocked:
        alerts.append(("danger", f"{blocked} attempt(s) to sell expired medicine were blocked in the last 30 days.", "reports.expiry"))
    if low:
        alerts.append(("warning", f"{len(low)} medicine(s) are below their minimum stock level.", "inventory.medicines"))
    if urgent:
        alerts.append(("info", f"Prediction: {len(urgent)} medicine(s) may run out within a week.", "reports.insights"))
    if unpaid:
        alerts.append(("secondary", f"Rs {sum((p.total_amount - p.amount_paid for p in unpaid), Decimal('0')):,.0f} is owed to suppliers by this branch.", "purchasing.purchases"))
    return {
        "total_medicines": len([m for m in meds if m.total_in(branch_id) > 0]), "inventory_value": value(batches),
        "sales_today": today_fin["net_sales"], "revenue_month": month_fin["net_sales"],
        "profit_month": month_fin["net_profit"],
        "low_stock": low, "near_expiry_count": len(near), "near_expiry_value": value(near),
        "expired_count": len(expired), "expired_value": value(expired),
        "dead_value": sum((d["value"] for d in dead), Decimal("0")), "dead_count": len(dead),
        "unpaid_purchases": len(unpaid),
        "recent_sales": Sale.query.filter(Sale.branch_id == branch_id).order_by(Sale.sale_date.desc()).limit(8).all(),
        "alerts": alerts,
        "chart_category": {"labels": list(by_cat), "data": [float(v) for v in by_cat.values()]},
        "chart_expiry": {"labels": list(buckets), "data": list(buckets.values())},
        "chart_sales": {"labels": labels, "revenue": revenue, "profit": profit},
    }


def branch_summary(branch_id):
    """One row of the Admin's 'branches at a glance' table."""
    from . import reports
    today = local_today()
    batches = Batch.query.filter(Batch.quantity > 0, Batch.branch_id == branch_id).all()
    unpaid = Purchase.query.filter(Purchase.branch_id == branch_id, Purchase.payment_status != "paid").all()
    expired = [b for b in batches if b.is_expired]
    near = [b for b in batches if not b.is_expired and b.days_to_expiry <= 30]
    fin = reports.financials(today.replace(day=1), today, branch_id)
    return {"inventory_value": sum((b.quantity * b.purchase_price for b in batches), Decimal("0")),
            "expired_count": len(expired), "expired_value": sum((b.quantity * b.purchase_price for b in expired), Decimal("0")),
            "near30_count": len(near), "unpaid_count": len(unpaid),
            "unpaid_amount": sum((p.total_amount - p.amount_paid for p in unpaid), Decimal("0")),
            "month_sales": fin["net_sales"], "month_profit": fin["net_profit"]}


# ------------------------------------------------------------------ settings & loyalty ledger
SETTING_DEFAULTS = {"loyalty_rs_per_point": "100", "loyalty_point_value": "1", "loyalty_expiry_months": "0"}


def get_setting(key):
    row = db.session.get(Setting, key)
    return row.value if row else SETTING_DEFAULTS[key]


def loyalty_rules():
    return {"rs_per_point": Decimal(get_setting("loyalty_rs_per_point")), "point_value": Decimal(get_setting("loyalty_point_value")),
            "expiry_months": int(get_setting("loyalty_expiry_months"))}


def active_branch_id():
    """The branch the logged-in user is working in. Staff are fixed to their own branch; the Admin can switch
    (top bar) and every page then shows only that branch's stock, bills, expenses and sales."""
    from flask import session
    from flask_login import current_user
    if current_user.is_authenticated:
        if current_user.has_permission("branch.switch"):
            bid = session.get("branch_id")
            if bid and db.session.get(Branch, bid):
                return bid
        if current_user.branch_id:
            return current_user.branch_id
    return default_branch_id()


def ensure_branch_access(obj_branch_id):
    """A record of another branch: the Admin is switched to that branch; everybody else gets 'not found'."""
    from flask import abort, session
    from flask_login import current_user
    if obj_branch_id == active_branch_id():
        return
    if current_user.has_permission("branch.switch") and obj_branch_id:
        session["branch_id"] = obj_branch_id
        return
    abort(404)


def default_branch_id(user=None):
    if user is not None and getattr(user, "branch_id", None):
        return user.branch_id
    b = Branch.query.order_by(Branch.id).first()
    return b.id if b else None


def record_loyalty(customer, ttype, points, user, sale=None, reason=None, branch_id=None, expires_at=None):
    """The ONLY way a loyalty balance changes: updates the balance and writes the history row together."""
    if points == 0:
        return None
    new_balance = customer.loyalty_points + points
    if new_balance < 0:
        raise ValueError(f"Not enough loyalty points (balance {customer.loyalty_points}).")
    customer.loyalty_points = new_balance
    tx = LoyaltyTransaction(customer=customer, sale=sale, branch_id=branch_id or default_branch_id(user), type=ttype, points=points,
                            balance_after=new_balance, reason=(reason or "")[:255] or None, expires_at=expires_at, user_id=user.id)
    db.session.add(tx)
    return tx


def expire_points(customer, user):
    """Optional policy: unspent points older than the configured months expire. Oldest points are spent first (FIFO)."""
    months = loyalty_rules()["expiry_months"]
    if months <= 0:
        return 0
    txns = LoyaltyTransaction.query.filter_by(customer_id=customer.id).order_by(LoyaltyTransaction.created_at, LoyaltyTransaction.id).all()
    credits = [[t, t.points] for t in txns if t.points > 0]
    debit = sum(-t.points for t in txns if t.points < 0)
    for c in credits:
        take = min(c[1], debit)
        c[1] -= take
        debit -= take
    stamp = now()
    expiring = sum(c[1] for c in credits if c[0].type == "earned" and c[0].expires_at and c[0].expires_at < stamp)
    expiring = min(expiring, customer.loyalty_points)
    if expiring > 0:
        record_loyalty(customer, "expired", -expiring, user, reason=f"Points older than {months} month(s) expired")
    return expiring


def points_expiring_soon(customer, days=30):
    months = loyalty_rules()["expiry_months"]
    if months <= 0:
        return 0
    txns = LoyaltyTransaction.query.filter_by(customer_id=customer.id).order_by(LoyaltyTransaction.created_at, LoyaltyTransaction.id).all()
    credits = [[t, t.points] for t in txns if t.points > 0]
    debit = sum(-t.points for t in txns if t.points < 0)
    for c in credits:
        take = min(c[1], debit)
        c[1] -= take
        debit -= take
    horizon = now() + timedelta(days=days)
    return sum(c[1] for c in credits if c[0].type == "earned" and c[0].expires_at and now() <= c[0].expires_at <= horizon)


# ------------------------------------------------------------------ expired-medicine protection
EXPIRED_TITLE = "\u26a0\ufe0f EXPIRED MEDICINE \u2013 SALE BLOCKED"
EXPIRED_TEXT = "This medicine batch has expired and cannot be sold. Please select a valid batch."


class ExpiredSaleBlocked(ValueError):
    """Raised whenever a sale touches an expired batch. Carries everything the warning needs."""

    def __init__(self, medicine, batch, suggestion=None):
        self.medicine, self.batch = medicine, batch
        self.info = {"title": EXPIRED_TITLE, "text": EXPIRED_TEXT, "medicine": medicine.name,
                     "batch_number": batch.batch_number, "expiry_date": batch.expiry_date.isoformat(), "suggestion": suggestion}
        msg = f"{EXPIRED_TITLE}\n{EXPIRED_TEXT}\nMedicine: {medicine.name}\nBatch: {batch.batch_number}\nExpiry date: {batch.expiry_date}"
        if suggestion:
            msg += f"\n{suggestion}"
        super().__init__(msg)


def valid_batches(medicine, branch_id=None):
    """Sellable batches of THIS branch, earliest expiry first (FEFO). Expired and empty batches are never included."""
    q = Batch.query.filter(Batch.medicine_id == medicine.id, Batch.quantity > 0, Batch.expiry_date >= date.today())
    if branch_id:
        q = q.filter(Batch.branch_id == branch_id)
    return q.order_by(Batch.expiry_date, Batch.id).all()


def _suggest(medicine, branch_id=None):
    ok = valid_batches(medicine, branch_id)
    if not ok:
        return None
    b = ok[0]
    return f"Valid batch available instead: {b.batch_number} (expires {b.expiry_date}, {b.quantity} in stock)."


def plan_line(medicine, qty, batch_id=None, branch_id=None):
    """Decides which batch(es) a bill line is taken from, using the REAL expiry dates in the database.
    Used both when checking the cart and again when the sale is completed."""
    today = date.today()
    if batch_id:
        batch = db.session.get(Batch, int(batch_id))
        if not batch or batch.medicine_id != medicine.id:
            raise ValueError("That batch does not belong to this medicine.")
        if branch_id and batch.branch_id != branch_id:
            raise ValueError("That batch belongs to a different branch.")
        if batch.expiry_date < today:
            raise ExpiredSaleBlocked(medicine, batch, _suggest(medicine, branch_id))
        if batch.quantity < qty:
            raise ValueError(f"Batch {batch.batch_number} has only {batch.quantity} unit(s).")
        return [(batch, qty)]
    ok = valid_batches(medicine, branch_id)
    available = sum(b.quantity for b in ok)
    if available == 0:
        eq = Batch.query.filter(Batch.medicine_id == medicine.id, Batch.quantity > 0, Batch.expiry_date < today)
        if branch_id:
            eq = eq.filter(Batch.branch_id == branch_id)
        expired = eq.order_by(Batch.expiry_date.desc()).first()
        if expired:
            raise ExpiredSaleBlocked(medicine, expired, None)
    if qty > available:
        raise ValueError(f"Not enough sellable stock for {medicine.name} at this branch: requested {qty}, available {available} "
                         f"(expired batches cannot be sold).")
    plan, need = [], qty
    for b in ok:
        take = min(b.quantity, need)
        plan.append((b, take))
        need -= take
        if need == 0:
            break
    return plan


# ------------------------------------------------------------------ FEFO selling
def fefo_allocate(medicine, qty):
    """First-Expiry-First-Out: returns [(batch, quantity_to_take)], skipping expired / empty batches."""
    return plan_line(medicine, qty)


def next_number(prefix_text, model, column):
    prefix = f"{prefix_text}-{local_today():%Y%m%d}"
    n = model.query.filter(column.like(prefix + "-%")).count() + 1
    return f"{prefix}-{n:04d}" if prefix_text == "INV" else f"{prefix}-{n:03d}"


def create_sale(lines, cashier, customer_id=None, discount=0, payment_method="cash", rx_confirmed=False,
                loyalty_points=0, request_id=None, branch_id=None):
    """Builds a sale. Prices, expiry checks and loyalty maths all happen HERE, on the server.
    Caller must rollback on ValueError (a failed sale leaves nothing behind)."""
    if payment_method not in ("cash", "card", "online"):
        raise ValueError("Choose a valid payment method.")
    merged = {}
    for line in lines or []:
        try:
            mid, qty = int(line["medicine_id"]), int(line["quantity"])
            bid = int(line["batch_id"]) if line.get("batch_id") else None
        except (KeyError, TypeError, ValueError):
            raise ValueError("Invalid bill line.")
        if qty < 1:
            raise ValueError("Quantity must be at least 1.")
        merged[(mid, bid)] = merged.get((mid, bid), 0) + qty
    if not merged:
        raise ValueError("The bill is empty.")
    customer = None
    if customer_id:
        customer = db.session.get(Customer, int(customer_id))
        if not customer:
            raise ValueError("Customer not found.")
        expire_points(customer, cashier)
    try:
        points_used = int(loyalty_points or 0)
    except (TypeError, ValueError):
        raise ValueError("Loyalty points must be a whole number.")
    if points_used < 0:
        raise ValueError("Loyalty points cannot be negative.")
    if points_used and not customer:
        raise ValueError("Select a customer to redeem loyalty points.")
    if customer and points_used > customer.loyalty_points:
        raise ValueError(f"{customer.name} has only {customer.loyalty_points} loyalty point(s); cannot redeem {points_used}.")

    branch_id = branch_id or default_branch_id(cashier)
    sale = Sale(invoice_number=next_number("INV", Sale, Sale.invoice_number), cashier_id=cashier.id, customer=customer,
                payment_method=payment_method, branch_id=branch_id, request_id=(request_id or None))
    db.session.add(sale)
    db.session.flush()
    subtotal = Decimal("0")
    for (mid, bid), qty in merged.items():
        med = db.session.get(Medicine, mid)
        if not med or not med.is_active:
            raise ValueError("A medicine on the bill is not available.")
        if med.requires_prescription and not rx_confirmed:
            raise ValueError(f"{med.name} requires a prescription. Tick the prescription-checked box once verified.")
        for batch, take in plan_line(med, qty, bid, branch_id):   # expiry + branch re-validated here, against the database
            line_total = med.selling_price * take
            db.session.add(SaleItem(sale=sale, medicine=med, batch=batch, quantity=take,
                                    unit_price=med.selling_price, line_total=line_total))
            change_stock(batch, -take, "sale", f"Sale {sale.invoice_number}", cashier, "sale", sale.id)
            subtotal += line_total
    discount = money(discount)
    if discount < 0 or discount > subtotal:
        raise ValueError("Discount must be between 0 and the bill subtotal.")

    rules = loyalty_rules()
    loyalty_discount = money(points_used * rules["point_value"])
    if loyalty_discount > subtotal - discount:
        raise ValueError(f"Loyalty discount (Rs {loyalty_discount:,.2f}) is more than the bill after discount "
                         f"(Rs {subtotal - discount:,.2f}). Redeem fewer points.")
    eligible = subtotal - discount - loyalty_discount            # final purchase amount after ALL discounts
    tax = (eligible * Decimal(str(current_app.config["TAX_RATE_PERCENT"])) / 100).quantize(CENT)
    sale.subtotal, sale.discount, sale.loyalty_discount, sale.tax = money(subtotal), discount, loyalty_discount, tax
    sale.total = money(eligible + tax)
    if customer:
        sale.loyalty_points_before = customer.loyalty_points
        if points_used:
            record_loyalty(customer, "redeemed", -points_used, cashier, sale, f"Redeemed on {sale.invoice_number}", branch_id)
        earned = int(eligible // rules["rs_per_point"])
        if earned:
            expires = (now() + timedelta(days=30 * rules["expiry_months"])) if rules["expiry_months"] > 0 else None
            record_loyalty(customer, "earned", earned, cashier, sale, f"Purchase {sale.invoice_number}", branch_id, expires)
        sale.loyalty_points_used, sale.loyalty_points_earned = points_used, earned
        sale.loyalty_points_after = customer.loyalty_points
    log_activity("sale_created", f"{sale.invoice_number} total {sale.total}", user=cashier)
    return sale


def _adjust_loyalty_for_refund(sale, user):
    """Refunded items give back a proportional share of redeemed points and take back the points they earned."""
    returned_value = sum((r.sale_item.unit_price * r.quantity for r in Return.query.filter_by(sale_id=sale.id)), Decimal("0"))
    fraction = min(Decimal("1"), returned_value / sale.subtotal) if sale.subtotal else Decimal("0")
    sold = sum(i.quantity for i in sale.items)
    returned = db.session.query(func.coalesce(func.sum(Return.quantity), 0)).filter(Return.sale_id == sale.id).scalar()
    if returned >= sold:
        fraction = Decimal("1")
    done = LoyaltyTransaction.query.filter_by(sale_id=sale.id, type="refund_adjustment").all()
    already_back = sum(t.points for t in done if t.points > 0)
    already_taken = sum(-t.points for t in done if t.points < 0)
    restore = int((Decimal(sale.loyalty_points_used) * fraction).to_integral_value(rounding="ROUND_HALF_UP")) - already_back
    reverse = int((Decimal(sale.loyalty_points_earned) * fraction).to_integral_value(rounding="ROUND_HALF_UP")) - already_taken
    if restore > 0:
        record_loyalty(sale.customer, "refund_adjustment", restore, user, sale, f"Points restored: refund on {sale.invoice_number}")
    if reverse > 0:
        reverse = min(reverse, sale.customer.loyalty_points)      # cannot take back points that were already spent
        if reverse > 0:
            record_loyalty(sale.customer, "refund_adjustment", -reverse, user, sale, f"Earned points reversed: refund on {sale.invoice_number}")


def process_return(sale, qty_map, reason, user, restock=True):
    """qty_map: {sale_item_id: quantity}. Refund = line price share of the bill's discount/tax."""
    if not reason or not reason.strip():
        raise ValueError("A reason is required for a return.")
    qty_map = {k: v for k, v in qty_map.items() if v}
    if not qty_map:
        raise ValueError("Enter a quantity to return.")
    total_refund, restocked_any = Decimal("0"), False
    for item_id, qty in qty_map.items():
        item = db.session.get(SaleItem, item_id)
        if not item or item.sale_id != sale.id:
            raise ValueError("That item is not on this sale.")
        already = db.session.query(func.coalesce(func.sum(Return.quantity), 0)).filter(Return.sale_item_id == item.id).scalar()
        if qty < 1 or qty > item.quantity - already:
            raise ValueError(f"Cannot return {qty} of {item.medicine.name}: only {item.quantity - already} left to return.")
        ratio = (sale.total / sale.subtotal) if sale.subtotal else Decimal("1")
        refund = (item.unit_price * qty * ratio).quantize(CENT)
        restocked = False
        if restock and not item.batch.is_expired:
            change_stock(item.batch, qty, "return", f"Return on {sale.invoice_number}: {reason.strip()}", user,
                         "sale", sale.id)
            restocked = restocked_any = True
        db.session.add(Return(sale=sale, sale_item=item, quantity=qty, refund_amount=refund, reason=reason.strip(),
                              restocked=restocked, user_id=user.id))
        total_refund += refund
    db.session.flush()
    sold = sum(i.quantity for i in sale.items)
    returned = db.session.query(func.coalesce(func.sum(Return.quantity), 0)).filter(Return.sale_id == sale.id).scalar()
    sale.status = "refunded" if returned >= sold else "partially_refunded"
    if sale.customer:
        _adjust_loyalty_for_refund(sale, user)
    log_activity(
        "sale_return", f"{sale.invoice_number} refund {total_refund} ({reason.strip()})", user=user)
    return total_refund, restocked_any


# ------------------------------------------------------------------ purchasing
def receive_purchase(supplier, lines, user, paid=0, purchase_date=None, notes=None, branch_id=None):
    """lines: [{medicine_id, batch_number, expiry_date(date), quantity, unit_cost}] -> Purchase (stock updated)."""
    if not lines:
        raise ValueError("Add at least one medicine to the purchase.")
    seen = set()
    branch_id = branch_id or default_branch_id(user)
    purchase = Purchase(purchase_number=next_number("PO", Purchase, Purchase.purchase_number), supplier=supplier, branch_id=branch_id,
                        created_by=user, purchase_date=purchase_date or local_today(), notes=(notes or "")[:255] or None)
    db.session.add(purchase)
    db.session.flush()
    total = Decimal("0")
    for ln in lines:
        med = db.session.get(Medicine, ln["medicine_id"])
        number = (ln["batch_number"] or "").strip()
        if not med:
            raise ValueError("Unknown medicine on the purchase.")
        if not number:
            raise ValueError(f"Batch number is required for {med.name}.")
        if ln["expiry_date"] <= date.today():
            raise ValueError(f"{med.name} batch {number}: expiry date must be in the future.")
        if ln["quantity"] < 1:
            raise ValueError(f"{med.name}: quantity must be at least 1.")
        if ln["unit_cost"] < 0:
            raise ValueError(f"{med.name}: cost cannot be negative.")
        key = (med.id, number)
        if key in seen or Batch.query.filter_by(medicine_id=med.id, batch_number=number, branch_id=branch_id).first():
            raise ValueError(f"{med.name} already has a batch numbered {number} at this branch.")
        seen.add(key)
        batch = Batch(medicine=med, supplier=supplier, branch_id=branch_id, batch_number=number, expiry_date=ln["expiry_date"],
                      purchase_price=ln["unit_cost"], quantity=0, received_date=purchase.purchase_date)
        db.session.add(batch)
        db.session.flush()
        line_total = ln["unit_cost"] * ln["quantity"]
        db.session.add(PurchaseItem(purchase=purchase, medicine=med, batch=batch, quantity=ln["quantity"],
                                    unit_cost=ln["unit_cost"], line_total=line_total))
        change_stock(batch, ln["quantity"], "purchase", f"Received on {purchase.purchase_number}", user,
                     "purchase", purchase.id)
        total += line_total
    paid = money(paid)
    if paid < 0 or paid > total:
        raise ValueError("Amount paid must be between 0 and the purchase total.")
    purchase.total_amount, purchase.amount_paid = money(total), paid
    purchase.payment_status = "paid" if paid >= total else ("partial" if paid > 0 else "unpaid")
    log_activity("purchase_received", f"{purchase.purchase_number} total {total}", user=user)
    return purchase


# ------------------------------------------------------------------ cashier shifts
def shift_figures(shift):
    end = shift.closed_at or now()
    sales = Sale.query.filter(Sale.cashier_id == shift.user_id, Sale.sale_date >= shift.opened_at, Sale.sale_date <= end).all()
    cash_sales = sum((s.total for s in sales if s.payment_method == "cash"), Decimal("0"))
    all_sales = sum((s.total for s in sales), Decimal("0"))
    refunds = sum((r.refund_amount for r in Return.query.join(Sale, Return.sale_id == Sale.id).filter(
        Return.user_id == shift.user_id, Return.created_at >= shift.opened_at, Return.created_at <= end,
        Sale.payment_method == "cash")), Decimal("0"))
    expenses = sum((e.amount for e in Expense.query.filter(
        Expense.created_by_id == shift.user_id, Expense.created_at >= shift.opened_at, Expense.created_at <= end,
        Expense.payment_method == "cash")), Decimal("0"))
    expected = shift.opening_cash + cash_sales - refunds - expenses
    return {"sales_count": len(sales), "total_sales": all_sales, "cash_sales": cash_sales, "refunds": refunds,
            "expenses": expenses, "expected": expected}
