"""Smart insights. Local, explainable maths only (no paid AI API).

Everything here is a PREDICTION or a RULE-BASED FLAG, never confirmed fact. Method (shown to users too):
  daily demand forecast = 60% x (average of last 14 days) + 40% x (average of last 60 days)
  days left            = sellable stock / forecast daily demand
  reorder quantity     = forecast x COVER_DAYS + minimum stock - sellable stock
"""
import math
from datetime import date, timedelta
from decimal import Decimal

from flask import current_app
from sqlalchemy import func

from .extensions import db
from .models import Batch, Medicine, Return, Sale, SaleItem, StockMovement, User
from .security import now
from .services import day_range_utc, local_date, local_today


def _sold_since(days, branch_id=None):
    """{medicine_id: net units sold in the last `days` local days at this branch} (returns subtracted)."""
    start, _ = day_range_utc(local_today() - timedelta(days=days - 1), local_today())
    scope = [Sale.branch_id == branch_id] if branch_id else []
    sold = dict(db.session.query(SaleItem.medicine_id, func.sum(SaleItem.quantity)).join(Sale)
                .filter(Sale.sale_date >= start, *scope).group_by(SaleItem.medicine_id).all())
    for mid, qty in (db.session.query(SaleItem.medicine_id, func.sum(Return.quantity)).join(Return, Return.sale_item_id == SaleItem.id)
                     .join(Sale, Sale.id == SaleItem.sale_id).filter(Sale.sale_date >= start, *scope).group_by(SaleItem.medicine_id)):
        sold[mid] = sold.get(mid, 0) - qty
    return sold


def data_days(branch_id=None):
    q = db.session.query(func.min(Sale.sale_date))
    first = (q.filter(Sale.branch_id == branch_id) if branch_id else q).scalar()
    return 0 if not first else max(1, (local_today() - local_date(first)).days + 1)


def forecasts(branch_id=None):
    """One row per active medicine, for ONE branch (its own stock and its own sales)."""
    cfg = current_app.config
    dd = data_days(branch_id)
    q14, q30, q60 = _sold_since(14, branch_id), _sold_since(30, branch_id), _sold_since(60, branch_id)
    w14, w30, w60 = min(14, dd), min(30, dd), min(60, dd)
    rows = []
    for m in Medicine.query.filter_by(is_active=True).order_by(Medicine.name).all():
        stock = m.sellable_in(branch_id) if branch_id else m.sellable_quantity
        avg30 = (q30.get(m.id, 0) / w30) if dd else 0
        daily = (0.6 * q14.get(m.id, 0) / w14 + 0.4 * q60.get(m.id, 0) / w60) if dd else 0
        prev30 = q60.get(m.id, 0) - q30.get(m.id, 0)
        trend = ((q30.get(m.id, 0) - prev30) / prev30 * 100) if dd >= 60 and prev30 > 0 else None
        days_left = (stock / daily) if daily > 0 else None
        stockout = (local_today() + timedelta(days=int(days_left))) if days_left is not None else None
        reorder_qty = max(0, math.ceil(daily * cfg["COVER_DAYS"] + m.min_stock_level - stock)) if daily > 0 else \
            max(0, m.min_stock_level - stock)
        reorder_date = (stockout - timedelta(days=cfg["LEAD_TIME_DAYS"])) if stockout else None
        if stock == 0:
            status = "out"
        elif days_left is None:
            status = "no_sales"
        elif days_left <= 7:
            status = "urgent"
        elif days_left <= 14:
            status = "soon"
        else:
            status = "ok"
        rows.append({"medicine": m, "stock": stock, "avg30": avg30, "forecast": daily, "days_left": days_left,
                     "stockout": stockout, "reorder_qty": reorder_qty, "reorder_date": reorder_date,
                     "trend": trend, "status": status})
    return rows


def waste_warnings(fc_rows, branch_id=None):
    """Compare each batch's quantity with what the forecast says can be sold before it expires (FEFO order)."""
    out = []
    for r in fc_rows:
        m, daily = r["medicine"], r["forecast"]
        live = sorted((b for b in (m.batches_in(branch_id) if branch_id else m.batches) if b.quantity > 0 and not b.is_expired),
                      key=lambda b: b.expiry_date)
        before = 0
        for b in live:
            if b.days_to_expiry <= 90:
                demand_until_expiry = daily * b.days_to_expiry
                can_sell = max(0, min(b.quantity, demand_until_expiry - before))
                at_risk = int(math.ceil(b.quantity - can_sell))
                if at_risk > 0:
                    out.append({"medicine": m, "batch": b, "qty": b.quantity, "expected_sales": int(can_sell),
                                "at_risk": at_risk, "value": at_risk * b.purchase_price,
                                "message": (f"{b.quantity} units of {m.name} (batch {b.batch_number}) expire in "
                                            f"{b.days_to_expiry} days. Based on recent sales, only about {int(can_sell)} are "
                                            f"expected to sell. Consider stopping further purchases, or discounting / "
                                            f"returning the rest to the supplier.")})
            before += b.quantity
    return sorted(out, key=lambda w: -w["value"])


def dead_stock(branch_id=None):
    last = dict(db.session.query(SaleItem.medicine_id, func.max(Sale.sale_date)).join(Sale)
                .filter(Sale.status != "refunded", *([Sale.branch_id == branch_id] if branch_id else []))
                .group_by(SaleItem.medicine_id).all())
    today, rows = local_today(), []
    for m in Medicine.query.filter_by(is_active=True).all():
        stock = [b for b in (m.batches_in(branch_id) if branch_id else m.batches) if b.quantity > 0 and not b.is_expired]
        if not stock:
            continue
        qty = sum(b.quantity for b in stock)
        last_sale = local_date(last[m.id]) if m.id in last else None
        baseline = last_sale or min(b.received_date for b in stock)
        idle = (today - baseline).days
        if idle >= 30:
            bucket = 90 if idle >= 90 else 60 if idle >= 60 else 30
            action = {30: "Monitor; consider a small promotion.",
                      60: "Offer a discount and pause reordering.",
                      90: "Return to supplier, transfer or plan a write-off; do not reorder."}[bucket]
            rows.append({"medicine": m, "qty": qty, "value": sum(b.quantity * b.purchase_price for b in stock),
                         "last_sale": last_sale, "idle_days": idle, "bucket": bucket, "action": action})
    return sorted(rows, key=lambda r: -r["idle_days"])


def anomalies(branch_id=None):
    """Rule-based flags. A flag means 'please look', not 'someone did something wrong'."""
    flags, cutoff = [], now() - timedelta(days=30)
    moves = StockMovement.query.filter(StockMovement.created_at >= cutoff,
                                       StockMovement.movement_type.in_(["adjustment", "damaged", "missing"]),
                                       StockMovement.quantity_change < 0,
                                       *([StockMovement.branch_id == branch_id] if branch_id else [])).all()
    for mv in moves:
        before = mv.quantity_after - mv.quantity_change
        if -mv.quantity_change >= 10 and -mv.quantity_change >= 0.2 * before:
            flags.append({"severity": "High", "what": "Large stock reduction",
                          "detail": f"{-mv.quantity_change} units of {mv.medicine.name} (batch {mv.batch.batch_number}) removed as "
                                    f"'{mv.movement_type}' by {mv.user.username}: \"{mv.reason}\"",
                          "when": mv.created_at})
    week = now() - timedelta(days=7)
    per_user = {}
    for mv in moves:
        if mv.created_at >= week:
            per_user.setdefault(mv.user.username, []).append(mv)
    for username, mvs in per_user.items():
        if len(mvs) >= 3:
            flags.append({"severity": "Medium", "what": "Repeated negative adjustments",
                          "detail": f"{username} made {len(mvs)} stock reductions in the last 7 days.", "when": mvs[-1].created_at})
    for u in User.query.all():
        sscope = [Sale.branch_id == branch_id] if branch_id else []
        sales = Sale.query.filter(Sale.cashier_id == u.id, Sale.sale_date >= cutoff, *sscope).all()
        rq = Return.query.filter(Return.user_id == u.id, Return.created_at >= cutoff)
        refunds = (rq.join(Sale, Return.sale_id == Sale.id).filter(Sale.branch_id == branch_id) if branch_id else rq).all()
        total = sum((s.total for s in sales), Decimal("0"))
        ref_total = sum((r.refund_amount for r in refunds), Decimal("0"))
        if len(refunds) >= 3 and total and ref_total / total > Decimal("0.10"):
            flags.append({"severity": "Medium", "what": "High refund rate",
                          "detail": f"{u.username}: {len(refunds)} refunds worth Rs {ref_total:,.0f} "
                                    f"({ref_total / total:.0%} of their sales) in 30 days.", "when": refunds[-1].created_at})
    for s in Sale.query.filter(Sale.sale_date >= cutoff, Sale.discount > 0, *([Sale.branch_id == branch_id] if branch_id else [])).all():
        if s.subtotal and s.discount / s.subtotal > Decimal("0.20"):
            flags.append({"severity": "Medium", "what": "Large discount",
                          "detail": f"{s.invoice_number}: discount {s.discount / s.subtotal:.0%} by {s.cashier.username}.", "when": s.sale_date})
    return sorted(flags, key=lambda f: f["when"], reverse=True)


def batch_record_flags(branch_id=None):
    """Authenticity RECORD checks. The system cannot verify authenticity: it only flags missing/odd information."""
    out = []
    for b in Batch.query.filter(Batch.quantity > 0, *([Batch.branch_id == branch_id] if branch_id else [])).all():
        issues = []
        if not b.supplier_id:
            issues.append("no supplier recorded")
        if len(b.batch_number.strip()) < 3:
            issues.append("very short batch number")
        if (b.expiry_date - b.received_date).days > 365 * 5:
            issues.append("expiry more than 5 years after receipt")
        if b.purchase_price == 0:
            issues.append("zero purchase cost")
        if issues:
            out.append({"batch": b, "issues": ", ".join(issues)})
    return out
