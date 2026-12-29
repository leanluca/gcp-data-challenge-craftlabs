import csv
import math
import sys
from datetime import date

REQUIRED = ["sale_id", "store_id", "sale_date", "category", "product", "quantity", "unit_price"]

def get_error(row):
    """Return why a row is invalid, or None if it is valid."""
    for column in REQUIRED:
        if not (row.get(column) or "").strip():
            return f"missing {column}"
    try:
        sale_date = date.fromisoformat(row["sale_date"]) 
        quantity = int(row["quantity"])
        price = float(row["unit_price"])
    except ValueError:
        return "bad date or number format"
    if sale_date > date.today():
        return "sale_date is in the future"
    if quantity <= 0 or price <= 0 or not math.isfinite(price):
        return "quantity and price must be positive"
    return None

def validate(lines):
    reader = csv.DictReader(lines)
    missing = set(REQUIRED) - set(reader.fieldnames or [])
    if missing:
        raise ValueError(f"missing columns: {sorted(missing)}")
    valid, rejected = [], []
    seen_ids = set()
    for row in reader:
        error = get_error(row)
        if not error and row["sale_id"] in seen_ids:
            error = "duplicate sale_id"
        if error:
            rejected.append({**row, "error": error})
        else:
            seen_ids.add(row["sale_id"])
            valid.append(row)
    return valid, rejected

if __name__ == "__main__":
    with open(sys.argv[1], encoding="utf-8-sig", newline="") as file:
        valid, rejected = validate(file)
    print(f"valid={len(valid)} rejected={len(rejected)}")
    for row in rejected:
        print(row["sale_id"], "->", row["error"])