"""Financial figures and report data + Excel/PDF export builders."""
import io
from datetime import date, timedelta
from decimal import Decimal

from sqlalchemy.orm import selectinload

from .extensions import db
from .models import Batch, Expense, Medicine, Purchase, Return, Sale, SaleItem, StockMovement, Supplier
from .services import batch_status, day_range_utc, local_date, local_today

ZERO = Decimal("0")


def period_from_args(args):
    today = local_today()
    preset = args.get("period", "month")
    if preset == "today":
        return today, today, "Today"
    if preset == "week":
        return today - timedelta(days=today.weekday()), today, "This week"
    if preset == "custom":
        try:
            s, e = date.fromisoformat(args.get("start", "")), date.fromisoformat(args.get("end", ""))
            if s <= e:
                return s, e, f"{s} to {e}"
        except ValueError:
            pass
    return today.replace(day=1), today, "This month"


def daily_figures(start, end, branch_id=None):
    """{date: {...}} of net revenue, cost of goods, refunds, tax, counts for each local day."""
    s_utc, e_utc = day_range_utc(start, end)
    days = {start + timedelta(d): {"revenue": ZERO, "cogs": ZERO, "refunds": ZERO, "returned_cogs": ZERO,
                                   "tax": ZERO, "count": 0} for d in range((end - start).days + 1)}
    q = Sale.query.filter(Sale.sale_date >= s_utc, Sale.sale_date < e_utc)
    if branch_id:
        q = q.filter(Sale.branch_id == branch_id)
    sales = q.options(selectinload(Sale.items).selectinload(SaleItem.batch)).all()
    for s in sales:
        d = days[local_date(s.sale_date)]
        d["revenue"] += s.subtotal - s.discount
        d["tax"] += s.tax
        d["count"] += 1
        d["cogs"] += sum((i.quantity * i.batch.purchase_price for i in s.items), ZERO)
    rq = Return.query.filter(Return.created_at >= s_utc, Return.created_at < e_utc)
    if branch_id:
        rq = rq.join(Sale, Return.sale_id == Sale.id).filter(Sale.branch_id == branch_id)
    for r in rq.all():
        d = days[local_date(r.created_at)]
        d["refunds"] += r.refund_amount
        if r.restocked:
            d["returned_cogs"] += r.quantity * r.sale_item.batch.purchase_price
    return days


def financials(start, end, branch_id=None):
    days = daily_figures(start, end, branch_id)
    tot = {k: sum((d[k] for d in days.values()), ZERO) for k in ("revenue", "cogs", "refunds", "returned_cogs", "tax")}
    tot["count"] = sum(d["count"] for d in days.values())
    net_sales = tot["revenue"] - tot["refunds"]
    cogs = tot["cogs"] - tot["returned_cogs"]
    gross = net_sales - cogs
    s_utc, e_utc = day_range_utc(start, end)
    pq = Purchase.query.filter(Purchase.purchase_date >= start, Purchase.purchase_date <= end)
    eq = Expense.query.filter(Expense.expense_date >= start, Expense.expense_date <= end)
    if branch_id:
        pq, eq = pq.filter(Purchase.branch_id == branch_id), eq.filter(Expense.branch_id == branch_id)
    purchases = sum((p.total_amount for p in pq), ZERO)
    expenses = sum((e.amount for e in eq), ZERO)
    return {"branch_id": branch_id, "days": days, "sales_count": tot["count"], "net_sales": net_sales, "refunds": tot["refunds"], "tax": tot["tax"],
            "cogs": cogs, "gross_profit": gross, "margin": (gross / net_sales * 100) if net_sales else ZERO,
            "purchases": purchases, "expenses": expenses, "net_profit": gross - expenses}


def inventory_valuation(branch_id=None):
    bs = Batch.query.filter(Batch.quantity > 0, *([Batch.branch_id == branch_id] if branch_id else [])).all()
    return sum((b.quantity * b.purchase_price for b in bs), ZERO), sum((b.quantity * b.medicine.selling_price for b in bs), ZERO)


# ------------------------------------------------------------------ report tables: (title, headers, rows)
def report_sales(start, end, branch_id=None):
    s_utc, e_utc = day_range_utc(start, end)
    rows = [[s.invoice_number, f"{local_date(s.sale_date)}", s.cashier.username, s.payment_method, float(s.subtotal),
             float(s.discount), float(s.tax), float(s.total), s.status]
            for s in (Sale.query.filter(Sale.sale_date >= s_utc, Sale.sale_date < e_utc, *( [Sale.branch_id == branch_id] if branch_id else [] ))
                      .order_by(Sale.sale_date))]
    return (f"Sales report {start} to {end}" + _bname(branch_id), ["Invoice", "Date", "Cashier", "Payment", "Subtotal", "Discount", "Tax", "Total", "Status"], rows)


def report_profit(start, end, branch_id=None):
    s_utc, e_utc = day_range_utc(start, end)
    agg = {}
    for it in (SaleItem.query.join(Sale).filter(Sale.sale_date >= s_utc, Sale.sale_date < e_utc,
                                                  *([Sale.branch_id == branch_id] if branch_id else []))
               .options(selectinload(SaleItem.batch), selectinload(SaleItem.medicine))):
        a = agg.setdefault(it.medicine.name, [0, ZERO, ZERO])
        a[0] += it.quantity
        a[1] += it.line_total
        a[2] += it.quantity * it.batch.purchase_price
    rows = [[n, a[0], float(a[1]), float(a[2]), float(a[1] - a[2]), float((a[1] - a[2]) / a[1] * 100) if a[1] else 0]
            for n, a in sorted(agg.items(), key=lambda kv: kv[1][1] - kv[1][2], reverse=True)]
    return (f"Profit margin per medicine {start} to {end} (before discounts and returns)" + _bname(branch_id),
            ["Medicine", "Units sold", "Revenue", "Cost", "Profit", "Margin %"], rows)


def _bname(branch_id):
    from .models import Branch
    b = db.session.get(Branch, branch_id) if branch_id else None
    return f" - {b.name}" if b else ""


def report_inventory(branch_id=None):
    rows = [[b.medicine.name, b.batch_number, str(b.expiry_date), b.quantity, float(b.purchase_price),
             float(b.quantity * b.purchase_price), float(b.quantity * b.medicine.selling_price)]
            for b in Batch.query.join(Medicine).filter(Batch.quantity > 0, *([Batch.branch_id == branch_id] if branch_id else []))
            .order_by(Medicine.name, Batch.expiry_date)]
    return ("Inventory valuation by batch" + _bname(branch_id), ["Medicine", "Batch", "Expiry", "Qty", "Unit cost", "Value at cost", "Value at selling price"], rows)


def report_expiry(branch_id=None):
    rows = []
    for b in Batch.query.join(Medicine).filter(Batch.quantity > 0, *([Batch.branch_id == branch_id] if branch_id else [])).order_by(Batch.expiry_date):
        st = batch_status(b)
        if st != "ok":
            rows.append([b.medicine.name, b.batch_number, str(b.expiry_date), b.days_to_expiry, b.quantity,
                         float(b.quantity * b.purchase_price), "Expired" if st == "expired" else f"Within {st} days"])
    return ("Expiry report" + _bname(branch_id), ["Medicine", "Batch", "Expiry", "Days left", "Qty", "Value at cost", "Status"], rows)


def report_wastage(start, end, branch_id=None):
    s_utc, e_utc = day_range_utc(start, end)
    rows = [[local_date(mv.created_at).isoformat(), mv.medicine.name, mv.batch.batch_number, mv.movement_type, -mv.quantity_change,
             float(-mv.quantity_change * mv.batch.purchase_price), mv.reason, mv.user.username]
            for mv in StockMovement.query.filter(StockMovement.created_at >= s_utc, StockMovement.created_at < e_utc,
                                                 StockMovement.movement_type.in_(["expired", "damaged", "missing"]),
                                                 *([StockMovement.branch_id == branch_id] if branch_id else [])).order_by(StockMovement.created_at)]
    return (f"Wastage report {start} to {end} (expired / damaged / missing)" + _bname(branch_id),
            ["Date", "Medicine", "Batch", "Type", "Units", "Cost value", "Reason", "By"], rows)


def report_outstanding(branch_id=None):
    rows = [[p.supplier.name, p.purchase_number, str(p.purchase_date), float(p.total_amount), float(p.amount_paid),
             float(p.total_amount - p.amount_paid), p.payment_status]
            for p in Purchase.query.filter(Purchase.payment_status != "paid", *([Purchase.branch_id == branch_id] if branch_id else []))
            .order_by(Purchase.purchase_date)]
    return ("Supplier outstanding payments" + _bname(branch_id), ["Supplier", "Purchase", "Date", "Total", "Paid", "Outstanding", "Status"], rows)


# ------------------------------------------------------------------ export builders
def to_xlsx(title, headers, rows):
    from openpyxl import Workbook
    from openpyxl.styles import Font, PatternFill
    wb = Workbook()
    ws = wb.active
    ws.title = "Report"[:31]
    ws.append([title])
    ws["A1"].font = Font(bold=True, size=13)
    ws.append([])
    ws.append(headers)
    for c in ws[3]:
        c.font = Font(bold=True, color="FFFFFF")
        c.fill = PatternFill("solid", fgColor="0F766E")
    for r in rows:
        ws.append(r)
    for i, h in enumerate(headers, 1):
        width = max([len(str(h))] + [len(str(r[i - 1])) for r in rows[:200]]) + 2
        ws.column_dimensions[chr(64 + i)].width = min(width, 45)
    buf = io.BytesIO()
    wb.save(buf)
    return buf.getvalue()


def to_pdf(title, headers, rows):
    from reportlab.lib import colors
    from reportlab.lib.pagesizes import A4, landscape
    from reportlab.lib.styles import getSampleStyleSheet
    from reportlab.platypus import Paragraph, SimpleDocTemplate, Spacer, Table, TableStyle
    buf = io.BytesIO()
    doc = SimpleDocTemplate(buf, pagesize=landscape(A4), leftMargin=24, rightMargin=24, topMargin=24, bottomMargin=24)
    st = getSampleStyleSheet()
    fmt = lambda v: f"{v:,.2f}" if isinstance(v, float) else str(v)
    data = [headers] + [[fmt(v) for v in r] for r in rows[:1500]] if rows else [headers, ["No data"] + [""] * (len(headers) - 1)]
    t = Table(data, repeatRows=1)
    t.setStyle(TableStyle([("BACKGROUND", (0, 0), (-1, 0), colors.HexColor("#0f766e")), ("TEXTCOLOR", (0, 0), (-1, 0), colors.white),
                           ("FONTSIZE", (0, 0), (-1, -1), 7.5), ("GRID", (0, 0), (-1, -1), 0.25, colors.grey),
                           ("ROWBACKGROUNDS", (0, 1), (-1, -1), [colors.white, colors.HexColor("#f1f5f4")])]))
    doc.build([Paragraph(title, st["Title"]), Paragraph(f"Generated {local_today()}", st["Normal"]), Spacer(1, 8), t])
    return buf.getvalue()


def invoice_pdf(sale, pharmacy_name, address, receipt_url):
    from reportlab.lib.pagesizes import A5
    from reportlab.lib.units import mm
    from reportlab.pdfgen import canvas
    import qrcode
    buf = io.BytesIO()
    c = canvas.Canvas(buf, pagesize=A5)
    w, h = A5
    y = h - 18 * mm
    c.setFont("Helvetica-Bold", 15)
    c.drawString(15 * mm, y, pharmacy_name)
    c.setFont("Helvetica", 8)
    c.drawString(15 * mm, y - 5 * mm, address)
    c.setFont("Helvetica-Bold", 10)
    c.drawString(15 * mm, y - 13 * mm, f"Invoice {sale.invoice_number}")
    c.setFont("Helvetica", 8)
    c.drawString(15 * mm, y - 18 * mm, f"{local_date(sale.sale_date)}  |  Cashier: {sale.cashier.full_name}  |  {sale.payment_method.title()}")
    y -= 28 * mm
    c.setFont("Helvetica-Bold", 8)
    for x, t in ((15, "Item"), (88, "Qty"), (103, "Price"), (122, "Total")):
        c.drawString(x * mm, y, t)
    c.line(15 * mm, y - 1.5 * mm, 133 * mm, y - 1.5 * mm)
    c.setFont("Helvetica", 8)
    y -= 6 * mm
    for it in sale.items:
        c.drawString(15 * mm, y, f"{it.medicine.name} {it.medicine.strength or ''}"[:42])
        c.drawRightString(97 * mm, y, str(it.quantity))
        c.drawRightString(115 * mm, y, f"{it.unit_price:,.2f}")
        c.drawRightString(133 * mm, y, f"{it.line_total:,.2f}")
        y -= 5 * mm
    y -= 2 * mm
    c.line(15 * mm, y + 3 * mm, 133 * mm, y + 3 * mm)
    for label, val in (("Subtotal", sale.subtotal), ("Discount", -sale.discount), ("Loyalty discount", -sale.loyalty_discount),
                       ("Tax", sale.tax), ("TOTAL (Rs)", sale.total)):
        c.setFont("Helvetica-Bold" if label.startswith("TOTAL") else "Helvetica", 9)
        c.drawString(88 * mm, y, label)
        c.drawRightString(133 * mm, y, f"{val:,.2f}")
        y -= 5 * mm
    if sale.customer:
        y -= 2 * mm
        c.setFont("Helvetica-Bold", 8)
        c.drawString(15 * mm, y, "LOYALTY POINTS SUMMARY")
        c.setFont("Helvetica", 8)
        for label, val in ((f"Customer: {sale.customer.name}", ""), ("Previous points", sale.loyalty_points_before),
                           ("Points used", sale.loyalty_points_used), ("Loyalty discount", f"Rs {sale.loyalty_discount:,.2f}"),
                           ("Points earned", sale.loyalty_points_earned), ("Remaining points", sale.loyalty_points_after)):
            y -= 4 * mm
            c.drawString(15 * mm, y, label)
            if val != "":
                c.drawRightString(80 * mm, y, str(val))
    img = qrcode.make(receipt_url)
    qbuf = io.BytesIO()
    img.save(qbuf, format="PNG")
    qbuf.seek(0)
    from reportlab.lib.utils import ImageReader
    c.drawImage(ImageReader(qbuf), 100 * mm, 8 * mm, 30 * mm, 30 * mm)
    c.setFont("Helvetica", 7)
    c.drawString(100 * mm, 5 * mm, "Scan for digital receipt")
    c.drawString(15 * mm, 8 * mm, "Keep medicines as directed. Thank you!")
    c.showPage()
    c.save()
    return buf.getvalue()
