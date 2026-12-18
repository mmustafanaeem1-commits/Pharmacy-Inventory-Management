"""Idempotent seed data. Safe to run on every start: nothing is duplicated or overwritten.

All medicines, suppliers, customers, prices and quantities below are DEMO DATA
for university demonstration only. They are not real business records.
"""
from datetime import date, timedelta
from decimal import Decimal

from .extensions import db
from .models import (Batch, Category, Customer, Medicine, Permission, Purchase,
                     PurchaseItem, Role, StockMovement, Supplier, User)

PERMISSIONS = {
    "dashboard.view": "View dashboard",
    "medicine.view": "View medicines", "medicine.manage": "Add/edit/delete medicines",
    "inventory.view": "View inventory", "inventory.manage": "Adjust stock, record damage/missing",
    "batch.manage": "Manage batches",
    "sales.create": "Create sales / POS", "sales.view": "View sales history",
    "sales.refund": "Process returns and refunds",
    "purchase.manage": "Manage purchases", "supplier.manage": "Manage suppliers",
    "expiry.view": "View expiry management", "insights.view": "View smart insights",
    "reports.view": "View reports", "reports.financial": "View financial reports",
    "customer.manage": "Manage customers", "expense.manage": "Manage expenses",
    "user.manage": "Manage users and roles", "settings.manage": "Manage settings",
    "activity.view": "View activity logs",
    "sales.view_all": "View every cashier's sales (not just own)",
    "shift.manage": "Open and close cashier shifts",
    "temperature.manage": "Record storage temperatures",
    "system.backup": "Download database backups",
    "loyalty.view": "View loyalty points history",
    "loyalty.adjust": "Manually adjust loyalty points (with a reason)",
    "loyalty.all_branches": "See loyalty activity of every branch",
    "branch.switch": "Switch between branches (each branch has its own stock, bills and sales)",
}

ROLE_PERMISSIONS = {
    "Admin": list(PERMISSIONS),
    "Pharmacist": [
        "dashboard.view", "medicine.view", "medicine.manage", "inventory.view", "inventory.manage",
        "batch.manage", "sales.create", "sales.view", "sales.refund", "expiry.view",
        "insights.view", "reports.view", "customer.manage", "sales.view_all", "temperature.manage", "loyalty.view",
    ],
    "Cashier": ["sales.create", "sales.view", "sales.refund", "medicine.view", "customer.manage", "shift.manage"],
}
ROLE_DESCRIPTIONS = {
    "Admin": "Pharmacy owner with full access",
    "Pharmacist": "Manages medicines, batches, inventory and sales",
    "Cashier": "Handles billing and receipts",
}

INITIAL_USERS = [
    # (full name, username, password, role)  -- demo credentials, must be changed before real use
    ("Mustafa", "mustafa", "mustafa", "Admin"),
    ("Alizeh", "alizeh", "alizeh", "Cashier"),
]

CATEGORIES = ["Pain & Fever", "Antibiotics", "Gastrointestinal", "Allergy & Cold", "Diabetes",
              "Cardiovascular", "Respiratory", "Vitamins & Supplements", "First Aid & Antiseptics"]

SUPPLIERS = [
    ("Al-Shifa Pharma Distributors", "Imran Qureshi", "0300-0000001", "alshifa@example.com", "Lahore"),
    ("MediLink Wholesale", "Sadia Rehman", "0300-0000002", "medilink@example.com", "Lahore"),
    ("CityCare Traders", "Bilal Ahmed", "0300-0000003", "citycare@example.com", "Faisalabad"),
]

# name, active ingredient, category, manufacturer, form, strength, pack, buy, sell, min_stock, rx, temp, batches
# batches: (batch_no, days_until_expiry, quantity, supplier_index)
MEDICINES = [
    ("Panadol", "Paracetamol", "Pain & Fever", "GSK", "Tablet", "500 mg", "10x10", 6.5, 9, 100, False, False,
     [("PAN-2601", 420, 300, 0), ("PAN-2509", 75, 120, 0)]),
    ("Brufen", "Ibuprofen", "Pain & Fever", "Abbott", "Tablet", "400 mg", "10x10", 9, 13, 60, False, False,
     [("BRU-2602", 380, 150, 0)]),
    ("Calpol Syrup", "Paracetamol", "Pain & Fever", "GSK", "Syrup", "120 mg/5 ml", "90 ml", 95, 130, 20, False, False,
     [("CAL-2512", 55, 40, 1)]),
    ("Augmentin", "Amoxicillin + Clavulanic acid", "Antibiotics", "GSK", "Tablet", "625 mg", "6 tablets", 330, 420, 20, True, False,
     [("AUG-2603", 500, 60, 1), ("AUG-2511", 28, 25, 1)]),
    ("Amoxil", "Amoxicillin", "Antibiotics", "GSK", "Capsule", "500 mg", "12 capsules", 120, 165, 25, True, False,
     [("AMX-2604", 460, 70, 1)]),
    ("Flagyl", "Metronidazole", "Antibiotics", "Sanofi", "Tablet", "400 mg", "20 tablets", 70, 95, 25, True, False,
     [("FLG-2510", 85, 45, 2)]),
    ("Risek", "Omeprazole", "Gastrointestinal", "Getz Pharma", "Capsule", "20 mg", "14 capsules", 150, 195, 30, False, False,
     [("RIS-2605", 600, 90, 2)]),
    ("Gaviscon Liquid", "Sodium alginate", "Gastrointestinal", "Reckitt", "Suspension", "150 ml", "150 ml", 350, 450, 12, False, False,
     [("GAV-2606", 330, 18, 2)]),
    ("ORS Sachet", "Oral rehydration salts", "Gastrointestinal", "Local Mfr", "Powder", "Standard", "1 sachet", 18, 28, 80, False, False,
     [("ORS-2607", 700, 200, 0)]),
    ("Zyrtec", "Cetirizine", "Allergy & Cold", "GSK", "Tablet", "10 mg", "10 tablets", 85, 120, 30, False, False,
     [("ZYR-2608", 520, 8, 1)]),   # below minimum stock (low-stock demo)
    ("Arinac", "Pseudoephedrine + Ibuprofen", "Allergy & Cold", "Abbott", "Tablet", "Combination", "10x10", 11, 16, 50, False, False,
     [("ARI-2609", 410, 140, 0)]),
    ("Glucophage", "Metformin", "Diabetes", "Merck", "Tablet", "500 mg", "50 tablets", 160, 215, 25, True, False,
     [("GLU-2610", 480, 80, 2)]),
    ("Lantus Insulin Pen", "Insulin glargine", "Diabetes", "Sanofi", "Injection", "100 IU/ml", "3 ml pen", 2900, 3400, 5, True, True,
     [("LAN-2611", 190, 10, 1)]),   # temperature sensitive (store 2-8 C)
    ("Norvasc", "Amlodipine", "Cardiovascular", "Pfizer", "Tablet", "5 mg", "10x3", 180, 240, 25, True, False,
     [("NOR-2612", 640, 60, 1)]),
    ("Lipitor", "Atorvastatin", "Cardiovascular", "Pfizer", "Tablet", "20 mg", "10x3", 420, 540, 20, True, False,
     [("LIP-2613", 590, 50, 1)]),
    ("Ventolin Inhaler", "Salbutamol", "Respiratory", "GSK", "Inhaler", "100 mcg", "200 doses", 520, 650, 10, False, False,
     [("VEN-2614", 300, 22, 0)]),
    ("Surbex Z", "Multivitamin + Zinc", "Vitamins & Supplements", "Abbott", "Tablet", "Multi", "30 tablets", 280, 360, 20, False, False,
     [("SUR-2615", 440, 55, 2)]),
    ("Calcium-D Tablets", "Calcium + Vitamin D3", "Vitamins & Supplements", "Local Mfr", "Tablet", "600 mg", "30 tablets", 190, 260, 15, False, False,
     [("CAD-2508", -20, 14, 2), ("CAD-2616", 365, 30, 2)]),  # one expired batch (expiry demo)
    ("Betadine Solution", "Povidone-iodine", "First Aid & Antiseptics", "Mundipharma", "Solution", "10%", "60 ml", 160, 215, 15, False, False,
     [("BET-2617", 36, 35, 0)]),
    ("Dettol Antiseptic", "Chloroxylenol", "First Aid & Antiseptics", "Reckitt", "Liquid", "Standard", "250 ml", 280, 360, 12, False, False,
     [("DET-2618", 720, 28, 0)]),
]

CUSTOMERS = [("Walk-in Customer", None, None), ("Ayesha Khan (demo)", "0300-1111111", None),
             ("Hamza Ali (demo)", "0300-2222222", "hamza.demo@example.com")]


def seed_roles_and_permissions():
    perms = {}
    for code, desc in PERMISSIONS.items():
        p = Permission.query.filter_by(code=code).first()
        if not p:
            p = Permission(code=code, description=desc)
            db.session.add(p)
        perms[code] = p
    for role_name, codes in ROLE_PERMISSIONS.items():
        role = Role.query.filter_by(name=role_name).first()
        if not role:
            role = Role(name=role_name, description=ROLE_DESCRIPTIONS[role_name])
            db.session.add(role)
        for c in codes:
            if perms[c] not in role.permissions:
                role.permissions.append(perms[c])
    db.session.commit()


BRANCHES = [("Branch 1 - Main", "Lahore (demo)"), ("Branch 2", "Lahore (demo)")]
DEFAULT_SETTINGS = {"loyalty_rs_per_point": "100",   # spend Rs 100 -> earn 1 point
                    "loyalty_point_value": "1",      # 1 point = Rs 1 discount
                    "loyalty_expiry_months": "0"}    # 0 = points never expire


def seed_branches_and_settings():
    from .models import Branch, Setting
    for name, addr in BRANCHES:
        if not Branch.query.filter_by(name=name).first():
            db.session.add(Branch(name=name, address=addr))
    db.session.flush()
    main = Branch.query.order_by(Branch.id).first()
    for u in User.query.filter(User.branch_id.is_(None)).all():
        u.branch_id = main.id
    for k, v in DEFAULT_SETTINGS.items():
        if not db.session.get(Setting, k):
            db.session.add(Setting(key=k, value=v))
    db.session.commit()
    # Databases made before branches had their own data: everything that existed belongs to the main branch.
    from sqlalchemy import text
    for table in ("batches", "purchases", "expenses", "cashier_shifts", "temperature_records", "sales", "loyalty_transactions"):
        db.session.execute(text(f"UPDATE {table} SET branch_id = :b WHERE branch_id IS NULL"), {"b": main.id})
    db.session.execute(text("UPDATE stock_movements SET branch_id = (SELECT branch_id FROM batches WHERE batches.id = stock_movements.batch_id) "
                            "WHERE branch_id IS NULL"))
    db.session.commit()


def seed_loyalty_opening_balances():
    """Upgraded databases have balances from the older version but no history rows. Give each such customer one clearly
    labelled opening-balance entry so the ledger always adds up to the balance (nothing is overwritten silently)."""
    from sqlalchemy import func
    from .models import Branch, LoyaltyTransaction
    admin = User.query.filter_by(username="mustafa").first() or User.query.first()
    branch = Branch.query.order_by(Branch.id).first()
    added = 0
    for c in Customer.query.all():
        total = db.session.query(func.coalesce(func.sum(LoyaltyTransaction.points), 0)).filter_by(customer_id=c.id).scalar()
        diff = c.loyalty_points - total
        if diff and admin:
            db.session.add(LoyaltyTransaction(customer=c, branch=branch, type="manual_adjustment", points=diff,
                                              balance_after=c.loyalty_points, user=admin,
                                              reason="Opening balance carried over from the previous version (no earlier history)"))
            added += 1
    db.session.commit()
    return added


def seed_initial_users():
    """Create the two demo accounts ONLY if they do not exist. Existing passwords are never touched."""
    created = []
    for full_name, username, password, role_name in INITIAL_USERS:
        if User.query.filter_by(username=username).first():
            continue
        role = Role.query.filter_by(name=role_name).one()
        user = User(full_name=full_name, username=username, role=role,
                    is_active_account=True, must_change_password=True)
        user.set_password(password)
        db.session.add(user)
        created.append(username)
    db.session.commit()
    return created


# Branch 2 stocks a DIFFERENT range: different batches, quantities and expiry problems.
# name -> [(batch_no, days_until_expiry (negative = already expired), quantity, supplier_index)]
BRANCH2_STOCK = {
    "Panadol": [("PAN-B2-2602", 200, 90, 1), ("PAN-B2-2510", 40, 60, 1)],
    "Brufen": [("BRU-B2-2601", 15, 80, 2)],                       # 80 units expiring in 15 days, sells ~2/day
    "Augmentin": [("AUG-B2-2604", 310, 15, 0), ("AUG-B2-2508", -35, 12, 0)],   # one expired batch
    "Flagyl": [("FLG-B2-2606", 420, 40, 2)],
    "Risek": [("RIS-B2-2603", 25, 30, 1)],
    "Gaviscon Liquid": [("GAV-B2-2607", 250, 25, 0)],
    "ORS Sachet": [("ORS-B2-2605", 500, 120, 1)],
    "Zyrtec": [("ZYR-B2-2608", 480, 60, 0)],                      # plenty here, almost out at Branch 1
    "Arinac": [("ARI-B2-2509", -10, 40, 2)],                      # only expired stock: cannot be sold
    "Glucophage": [("GLU-B2-2609", 90, 30, 0)],
    "Lantus Insulin Pen": [("LAN-B2-2610", 150, 4, 1)],
    "Norvasc": [("NOR-B2-2611", 500, 35, 1)],
    "Lipitor": [("LIP-B2-2612", 55, 45, 2)],
    "Ventolin Inhaler": [("VEN-B2-2613", 280, 12, 0)],
    "Calcium-D Tablets": [("CAD-B2-2614", 300, 25, 2)],
    "Betadine Solution": [("BET-B2-2615", 200, 50, 1)],           # never sells at this branch
    "Dettol Antiseptic": [("DET-B2-2616", 600, 40, 0)],
}                                                                   # Calpol, Amoxil, Surbex Z are not stocked at Branch 2

# (category, description, amount, days_ago, payment)
EXPENSES = {1: [("Rent", "Branch 1 shop rent", 8000, 3, "bank"), ("Salaries", "Staff salaries", 12000, 2, "bank"),
                ("Electricity", "Monthly bill", 3200, 6, "cash")],
            2: [("Rent", "Branch 2 shop rent", 6000, 4, "bank"), ("Salaries", "Staff salaries", 9000, 2, "bank"),
                ("Transport", "Stock delivery from Branch 1", 1500, 8, "cash")]}


def _seed_branch_stock(branch, spec, meds, suppliers, admin, users, customers, with_sales, cfg, po_prefix, statuses, counters, tag=""):
    """Stock, purchases (with their payment status) and optional 90 days of sales for ONE branch."""
    from datetime import datetime, time
    from . import demo
    today = date.today()
    live_names = [n for n, bs in spec.items() if any(d >= 0 and q > 0 for _bn, d, q, _s in bs)]
    plan = demo.build_plan(live_names, **cfg) if with_sales else None
    received = today - timedelta(days=91 if with_sales else 30)
    batch_rows, mains = [], {}
    for name, batches in spec.items():
        med = meds[name]
        live = [t for t in batches if t[1] >= 0]
        main_no = max(live, key=lambda t: t[1])[0] if live else None
        for batch_no, days, qty, sup_idx in batches:
            if plan and batch_no == main_no:                  # stock before the demo sales happened
                qty += plan["sold"].get(name, 0) + plan["extra"].get(name, 0)
            b = Batch(medicine=med, branch=branch, supplier=suppliers[sup_idx], batch_number=batch_no,
                      expiry_date=today + timedelta(days=days), purchase_price=med.purchase_price, quantity=qty, received_date=received)
            db.session.add(b)
            batch_rows.append((b, med, sup_idx))
            if batch_no == main_no:
                mains[name] = b
    db.session.flush()
    purchases = {}
    for n, sup_idx in enumerate(sorted({r[2] for r in batch_rows}), 1):
        purchases[sup_idx] = Purchase(purchase_number=f"{po_prefix}{n:03d}", supplier=suppliers[sup_idx], branch=branch,
                                      created_by=admin, purchase_date=received, payment_status=statuses[(n - 1) % 3],
                                      notes="Demo purchase generated by seed data")
        db.session.add(purchases[sup_idx])
    db.session.flush()
    when = datetime.combine(received, time(9, 0))
    totals = {k: Decimal("0") for k in purchases}
    for b, med, sup_idx in batch_rows:
        line = b.purchase_price * b.quantity
        totals[sup_idx] += line
        db.session.add(PurchaseItem(purchase=purchases[sup_idx], medicine=med, batch=b, quantity=b.quantity,
                                    unit_cost=b.purchase_price, line_total=line))
        db.session.add(StockMovement(medicine=med, batch=b, branch_id=branch.id, movement_type="purchase",
                                     quantity_change=b.quantity, quantity_after=b.quantity,
                                     reason=f"Demo seed: received on {purchases[sup_idx].purchase_number}",
                                     reference_type="purchase", reference_id=purchases[sup_idx].id, user=admin, created_at=when))
    for k, p in purchases.items():
        p.total_amount = totals[k]
        p.amount_paid = {"paid": totals[k], "partial": totals[k] / 2, "unpaid": Decimal("0")}[p.payment_status]
    db.session.flush()
    if plan:
        demo.apply_plan(plan, meds, mains, customers, users, branch, counters, tag)
        from .models import Expense
        for cat, desc, amount, ago, method in EXPENSES.get(branch.id, EXPENSES[2]):
            db.session.add(Expense(category=cat, description=desc, amount=Decimal(amount), expense_date=today - timedelta(days=ago),
                                   payment_method=method, created_by=admin, branch=branch))


def seed_demo_inventory(with_sales=False):
    """Shared catalogue (medicines, suppliers, customers) + SEPARATE stock, bills, expenses and sales for Branch 1 and Branch 2."""
    if Medicine.query.first():
        return False  # already seeded
    from . import demo
    from .models import Branch

    cats = {}
    for name in CATEGORIES:
        c = Category.query.filter_by(name=name).first() or Category(name=name)
        db.session.add(c)
        cats[name] = c
    suppliers = []
    for name, person, phone, email, addr in SUPPLIERS:
        s = Supplier.query.filter_by(name=name).first() or Supplier(
            name=name, contact_person=person, phone=phone, email=email, address=addr)
        db.session.add(s)
        suppliers.append(s)
    customers = []
    for name, phone, email in CUSTOMERS:
        c = Customer.query.filter_by(name=name).first() or Customer(name=name, phone=phone, email=email)
        db.session.add(c)
        customers.append(c)
    meds, spec1 = {}, {}
    for i, (name, ingredient, cat, mfr, form, strength, pack, buy, sell, min_stock, rx, temp, batches) in enumerate(MEDICINES, 1):
        meds[name] = Medicine(name=name, active_ingredient=ingredient, category=cats[cat], manufacturer=mfr,
                              barcode=f"8999990{i:06d}", dosage_form=form, strength=strength, pack_size=pack,
                              purchase_price=Decimal(str(buy)), selling_price=Decimal(str(sell)),
                              min_stock_level=min_stock, requires_prescription=rx, is_temperature_sensitive=temp,
                              description=f"Demo record: {name} ({ingredient}).")
        db.session.add(meds[name])
        spec1[name] = batches
    db.session.flush()

    admin = User.query.filter_by(username="mustafa").one()
    users = {"mustafa": admin, "alizeh": User.query.filter_by(username="alizeh").one()}
    b1, b2 = Branch.query.order_by(Branch.id).limit(2).all()
    counters = {}
    _seed_branch_stock(b1, spec1, meds, suppliers, admin, users, customers, with_sales, {}, "PO-DEMO-", ["paid", "partial", "unpaid"], counters)
    _seed_branch_stock(b2, BRANCH2_STOCK, meds, suppliers, admin, users, customers, with_sales, demo.BRANCH2_CONFIG,
                       "PO-DEMO-B2-", ["unpaid", "paid", "partial"], counters)
    db.session.commit()
    return True


def seed_branch2_demo(with_sales=False):
    """Upgraded DEMO databases (made before branches had their own stock): give Branch 2 its own demo data.
    Only runs when the database is a demo one and Branch 2 is completely empty, so real data is never touched."""
    from . import demo
    from .models import Branch, Sale
    if not Purchase.query.filter_by(purchase_number="PO-DEMO-001").first():
        return False
    branches = Branch.query.order_by(Branch.id).all()
    if len(branches) < 2:
        return False
    b2 = branches[1]
    if (Batch.query.filter_by(branch_id=b2.id).first() or Sale.query.filter_by(branch_id=b2.id).first()
            or Purchase.query.filter_by(branch_id=b2.id).first()):
        return False
    meds = {m.name: m for m in Medicine.query.all()}
    if any(n not in meds for n in BRANCH2_STOCK):
        return False
    suppliers = Supplier.query.order_by(Supplier.id).limit(3).all()
    admin = User.query.filter_by(username="mustafa").first() or User.query.first()
    users = {"mustafa": admin, "alizeh": User.query.filter_by(username="alizeh").first() or admin}
    customers = Customer.query.order_by(Customer.id).limit(3).all()
    _seed_branch_stock(b2, BRANCH2_STOCK, meds, suppliers, admin, users, customers, with_sales, demo.BRANCH2_CONFIG,
                       "PO-DEMO-B2-", ["unpaid", "paid", "partial"], {}, tag="B2-")
    db.session.commit()
    return True


def seed_all(with_demo_sales=False):
    seed_roles_and_permissions()
    created = seed_initial_users()
    seed_branches_and_settings()
    demo = seed_demo_inventory(with_sales=with_demo_sales)
    seed_loyalty_opening_balances()
    seed_branch2_demo(with_sales=with_demo_sales)
    return {"users_created": created, "demo_inventory_created": demo}
