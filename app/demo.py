"""Demo sales history (DEMO DATA ONLY). Generated deterministically so smart insights have something to analyse.

The plan is built BEFORE the batches are created, so initial stock = today's stock + everything sold since,
and the stock ledger stays perfectly consistent (every batch's movements add up to its quantity).
"""
import random
from datetime import date, datetime, time, timedelta
from decimal import Decimal

from .extensions import db
from .models import LoyaltyTransaction, Sale, SaleItem, StockMovement

RATES = {"Panadol": 7, "Brufen": 3, "Calpol Syrup": 1.2, "Augmentin": 1.5, "Amoxil": 1.2, "Flagyl": 1,
         "Risek": 2, "ORS Sachet": 4, "Zyrtec": 2, "Arinac": 3, "Glucophage": 1.5, "Lantus Insulin Pen": 0.15,
         "Norvasc": 1.2, "Lipitor": 0.8, "Ventolin Inhaler": 0.5, "Surbex Z": 1, "Calcium-D Tablets": 0.6,
         "Betadine Solution": 0.3, "Dettol Antiseptic": 0.7}          # Gaviscon Liquid: never sold (dead stock demo)
STOP_DAYS_AGO = {"Dettol Antiseptic": 75, "Lipitor": 40}            # no sales after this many days ago
SEASONAL = {"Zyrtec": 1.6, "Arinac": 1.6}                           # winter demand in the last 30 days
ADJUSTMENTS = [("Flagyl", "missing", 18, 6, "Demo: count mismatch found during shelf check"),
               ("Brufen", "damaged", 4, 20, "Demo: box damaged in storage")]
WINDOW = 90

# ---- Branch 2 behaves differently from Branch 1 (different products selling, different problems)
RATES_B2 = {"Panadol": 4, "Brufen": 2.5, "Augmentin": 0.8, "Flagyl": 1.4, "Risek": 3, "Gaviscon Liquid": 1.0, "ORS Sachet": 5,
            "Zyrtec": 2.5, "Glucophage": 1.2, "Lantus Insulin Pen": 0.2, "Norvasc": 1.0, "Lipitor": 0.4,
            "Ventolin Inhaler": 0.8, "Calcium-D Tablets": 0.9, "Dettol Antiseptic": 0.5}   # Betadine never sells here
STOP_B2 = {"Ventolin Inhaler": 35}
SEASONAL_B2 = {"Zyrtec": 1.4}
ADJUSTMENTS_B2 = [("Norvasc", "missing", 12, 3, "Demo: count mismatch found at Branch 2"),
                  ("Risek", "damaged", 6, 10, "Demo: carton crushed in delivery")]
BRANCH2_CONFIG = dict(seed=7, rates=RATES_B2, stop=STOP_B2, seasonal=SEASONAL_B2, adjustments=ADJUSTMENTS_B2, cashier="mustafa")


def build_plan(names, offset=5, seed=42, rates=None, stop=None, seasonal=None, adjustments=None, cashier=None):
    rates = RATES if rates is None else rates
    stop = STOP_DAYS_AGO if stop is None else stop
    seasonal = SEASONAL if seasonal is None else seasonal
    adjustments = ADJUSTMENTS if adjustments is None else adjustments
    rng = random.Random(seed)
    today = date.today()
    events, sold = [], {n: 0 for n in names}
    for ago in range(WINDOW, 0, -1):
        day = today - timedelta(days=ago)
        items = []
        for name in names:
            rate = rates.get(name, 0)
            if not rate or ago < stop.get(name, 0):
                continue
            f = rate * (0.8 if day.weekday() >= 5 else 1) * (seasonal.get(name, 1) if ago <= 30 else 1)
            q = int(f) + (1 if rng.random() < f - int(f) else 0)
            if q:
                items.append((name, q))
        rng.shuffle(items)
        i = 0
        while i < len(items):
            basket, i = items[i:i + rng.choice([1, 1, 2, 3])], i + 1
            i = i - 1 + len(basket)
            minute = rng.randint(9 * 60, 21 * 60)
            local = datetime.combine(day, time()) + timedelta(minutes=minute)
            events.append({"kind": "sale", "when": local - timedelta(hours=offset), "lines": basket,
                           "payment": rng.choices(["cash", "card", "online"], [70, 20, 10])[0],
                           "customer": rng.choice([None] * 5 + [1, 2]),
                           "discount_pct": 5 if rng.random() < 0.05 else 0,
                           "cashier": cashier or ("mustafa" if rng.random() < 0.1 else "alizeh")})
            for n, q in basket:
                sold[n] += q
    extra = {}
    for name, kind, qty, ago, reason in adjustments:
        when = datetime.combine(today - timedelta(days=ago), time(11, 0)) - timedelta(hours=offset)
        events.append({"kind": kind, "when": when, "name": name, "qty": qty, "reason": reason})
        extra[name] = extra.get(name, 0) + qty
    events.sort(key=lambda e: e["when"])
    return {"events": events, "sold": sold, "extra": extra, "offset": offset}


def apply_plan(plan, meds, mains, customers, users, branch=None, counters=None, tag=""):
    """meds/mains: name -> Medicine/Batch. Creates sales + ledger rows and brings batches down to today's stock."""
    running = {b.id: b.quantity for b in mains.values()}
    counters = {} if counters is None else counters
    pending = []
    branch_id = branch.id if branch else None
    for ev in plan["events"]:
        if ev["kind"] == "sale":
            local_day = (ev["when"] + timedelta(hours=plan["offset"])).date()
            counters[local_day] = counters.get(local_day, 0) + 1
            invoice = f"INV-{local_day:%Y%m%d}-{tag}{counters[local_day]:04d}"
            customer = customers[ev["customer"]] if ev["customer"] is not None else None
            sale = Sale(invoice_number=invoice, customer=customer, cashier=users[ev["cashier"]],
                        sale_date=ev["when"], payment_method=ev["payment"], status="completed", branch=branch)
            subtotal = Decimal("0")
            for name, q in ev["lines"]:
                m, b = meds[name], mains[name]
                line = m.selling_price * q
                subtotal += line
                running[b.id] -= q
                db.session.add(SaleItem(sale=sale, medicine=m, batch=b, quantity=q,
                                        unit_price=m.selling_price, line_total=line))
                mv = StockMovement(medicine=m, batch=b, branch_id=branch_id, movement_type="sale", quantity_change=-q,
                                   quantity_after=running[b.id], reason=f"Sale {invoice}", reference_type="sale",
                                   user=sale.cashier, created_at=ev["when"])
                db.session.add(mv)
                pending.append((mv, sale))
            discount = (subtotal * ev["discount_pct"] / 100).quantize(Decimal("0.01"))
            sale.subtotal, sale.discount, sale.tax, sale.total = subtotal, discount, Decimal("0"), subtotal - discount
            if customer:                                   # same rule as the real POS: Rs 100 = 1 point
                earned = int(sale.total // 100)
                before = customer.loyalty_points
                customer.loyalty_points = before + earned
                sale.loyalty_points_before, sale.loyalty_points_earned, sale.loyalty_points_after = before, earned, before + earned
                if earned:
                    db.session.add(LoyaltyTransaction(customer=customer, sale=sale, branch=branch, type="earned", points=earned,
                                                      balance_after=before + earned, reason=f"Purchase {invoice}",
                                                      user=sale.cashier, created_at=ev["when"]))
            db.session.add(sale)
        else:
            m, b = meds[ev["name"]], mains[ev["name"]]
            running[b.id] -= ev["qty"]
            db.session.add(StockMovement(medicine=m, batch=b, branch_id=branch_id, movement_type=ev["kind"], quantity_change=-ev["qty"],
                                         quantity_after=running[b.id], reason=ev["reason"], reference_type="batch",
                                         user=users["mustafa"], created_at=ev["when"]))
    db.session.flush()
    for mv, sale in pending:
        mv.reference_id = sale.id
    for b in mains.values():
        b.quantity = running[b.id]
