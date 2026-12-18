"""Safe, additive database upgrade for SQLite.

db.create_all() creates NEW tables but never changes existing ones. This adds any NEW columns that the models now
have (branch_id, loyalty fields, ...) to tables that already exist, so an older pharmacy.db keeps all its data.
It never drops or rewrites anything.
"""
from sqlalchemy import inspect, text

from .extensions import db


def ensure_schema(engine):
    added = []
    engine.dispose()          # start from fresh connections so no stale view of the schema can be used
    insp = inspect(engine)
    with engine.begin() as conn:
        for table in db.metadata.sorted_tables:
            if not insp.has_table(table.name):
                continue
            have = {c["name"] for c in insp.get_columns(table.name)}
            for col in table.columns:
                if col.name in have:
                    continue
                ddl = f'ALTER TABLE "{table.name}" ADD COLUMN "{col.name}" {col.type.compile(engine.dialect)}'
                if col.server_default is not None:
                    ddl += f" DEFAULT {col.server_default.arg}"
                    if not col.nullable:
                        ddl += " NOT NULL"
                elif not col.nullable:
                    raise RuntimeError(f"Cannot auto-add NOT NULL column {table.name}.{col.name} without a default")
                for fk in col.foreign_keys:
                    ddl += f' REFERENCES "{fk.column.table.name}"("{fk.column.name}")'
                conn.execute(text(ddl))
                if col.unique:
                    conn.execute(text(f'CREATE UNIQUE INDEX IF NOT EXISTS "ux_{table.name}_{col.name}" ON "{table.name}"("{col.name}")'))
                added.append(f"{table.name}.{col.name}")
    return added


def init_database(app):
    """create_all + additive upgrade. Safe to run on every start."""
    with app.app_context():
        db.create_all()
        return ensure_schema(db.engine)
