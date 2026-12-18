from datetime import timedelta

from flask import Blueprint, Response, abort, render_template, request
from flask_login import current_user

from . import analytics, reports
from .extensions import db
from .models import Batch, Branch, Medicine
from .security import log_activity, permission_required
from .services import active_branch_id, batch_status, local_today

bp = Blueprint("reports", __name__)

FINANCIAL = {"sales", "profit", "outstanding"}


@bp.route("/reports")
@permission_required("reports.view")
def index():
    start, end, label = reports.period_from_args(request.args)
    bid = active_branch_id()
    fin = reports.financials(start, end, bid) if current_user.has_permission("reports.financial") else None
    cost, retail = reports.inventory_valuation(bid)
    return render_template("reports/index.html", fin=fin, label=label, start=start, end=end,
                           period=request.args.get("period", "month"), cost=cost, retail=retail,
                           wastage=reports.report_wastage(start, end, bid)[2])


@bp.route("/reports/export/<kind>.<fmt>")
@permission_required("reports.view")
def export(kind, fmt):
    if fmt not in ("xlsx", "pdf"):
        abort(404)
    if kind in FINANCIAL and not current_user.has_permission("reports.financial"):
        abort(403)
    start, end, _ = reports.period_from_args(request.args)
    bid = active_branch_id()
    builders = {"sales": lambda: reports.report_sales(start, end, bid), "profit": lambda: reports.report_profit(start, end, bid),
                "inventory": lambda: reports.report_inventory(bid), "expiry": lambda: reports.report_expiry(bid),
                "wastage": lambda: reports.report_wastage(start, end, bid), "outstanding": lambda: reports.report_outstanding(bid)}
    if kind not in builders:
        abort(404)
    title, headers, rows = builders[kind]()
    log_activity("report_exported", f"{kind}.{fmt}")
    db.session.commit()
    if fmt == "xlsx":
        return Response(reports.to_xlsx(title, headers, rows), mimetype="application/vnd.openxmlformats-officedocument.spreadsheetml.sheet",
                        headers={"Content-Disposition": f"attachment; filename={kind}-report.xlsx"})
    return Response(reports.to_pdf(title, headers, rows), mimetype="application/pdf",
                    headers={"Content-Disposition": f"attachment; filename={kind}-report.pdf"})


@bp.route("/expiry")
@permission_required("expiry.view")
def expiry():
    groups, bid = {"expired": [], "30": [], "60": [], "90": []}, active_branch_id()
    for b in Batch.query.join(Medicine).filter(Batch.quantity > 0, Batch.branch_id == bid).order_by(Batch.expiry_date).all():
        st = batch_status(b)
        if st in groups:
            groups[st].append(b)
    value = lambda bs: sum((b.quantity * b.purchase_price for b in bs), 0)
    start, end = local_today() - timedelta(days=90), local_today()
    return render_template("reports/expiry.html", groups=groups, value=value,
                           near_value=value(groups["30"] + groups["60"] + groups["90"]),
                           wastage=reports.report_wastage(start, end, bid)[2])


@bp.route("/insights")
@permission_required("insights.view")
def insights():
    bid = active_branch_id()
    fc = analytics.forecasts(bid)
    bucket = request.args.get("dead", type=int) or 30
    return render_template("reports/insights.html", fc=fc, waste=analytics.waste_warnings(fc, bid),
                           dead=[d for d in analytics.dead_stock(bid) if d["idle_days"] >= bucket], bucket=bucket,
                           flags=analytics.anomalies(bid), records=analytics.batch_record_flags(bid),
                           data_days=analytics.data_days(bid))
