"""Load the CSV files into a SQLite database, run every query and write the results to RESULTS.md.

Needs only Python: python run.py
"""
import csv
import sqlite3
from pathlib import Path

HERE = Path(__file__).parent


def load(db):
    db.executescript((HERE / "schema.sql").read_text(encoding="utf-8"))
    for table in ("listings", "truth"):
        with open(HERE / "data" / f"{table}.csv", encoding="utf-8", newline="") as f:
            rows = csv.reader(f)
            header = next(rows)
            marks = ", ".join("?" * len(header))
            db.executemany(f"INSERT INTO {table} ({', '.join(header)}) VALUES ({marks})",
                           ([value or None for value in row] for row in rows))
    db.commit()


def show(value):
    if value is None:
        return ""
    return f"{value:.0f}" if isinstance(value, float) and value.is_integer() else str(value)


def as_table(cursor):
    head = [c[0] for c in cursor.description]
    lines = ["| " + " | ".join(head) + " |", "|" + " --- |" * len(head)]
    lines += ["| " + " | ".join(show(v) for v in row) + " |" for row in cursor]
    return "\n".join(lines)


if __name__ == "__main__":
    path = HERE / "business.db"
    path.unlink(missing_ok=True)
    db = sqlite3.connect(path)
    load(db)
    out = ["# Results\n\nWritten by `run.py`. All data is synthetic."]
    for file in sorted(HERE.glob("queries/*.sql")):
        sql = file.read_text(encoding="utf-8")
        question = sql.splitlines()[0].removeprefix("-- ")
        link = file.relative_to(HERE).as_posix()
        out.append(f"## {question}\n\n[{link}]({link})\n\n{as_table(db.execute(sql))}")
        print("ok", link)
    (HERE / "RESULTS.md").write_text("\n\n".join(out) + "\n", encoding="utf-8")
    db.close()
