"""Re-import reviewed translations from docs/l10n_review.csv into mobile/lib/l10n/*.arb.

Usage (from repo root):
    python scripts/import_l10n_csv.py
"""

from __future__ import annotations

import csv
import json
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
CSV_PATH = ROOT / "docs" / "l10n_review.csv"
L10N_DIR = ROOT / "mobile" / "lib" / "l10n"


def _load_arb(path: Path) -> dict:
    return json.loads(path.read_text(encoding="utf-8"))


def _save_arb(path: Path, data: dict) -> None:
    path.write_text(
        json.dumps(data, ensure_ascii=False, indent=2) + "\n",
        encoding="utf-8",
    )


def main() -> None:
    if not CSV_PATH.exists():
        raise SystemExit(f"Review CSV not found: {CSV_PATH}")

    en_path = L10N_DIR / "app_en.arb"
    ta_path = L10N_DIR / "app_ta.arb"
    hi_path = L10N_DIR / "app_hi.arb"

    en_arb = _load_arb(en_path)
    ta_arb = _load_arb(ta_path)
    hi_arb = _load_arb(hi_path)

    updated = 0
    reviewed_count = 0

    with CSV_PATH.open("r", encoding="utf-8-sig", newline="") as f:
        reader = csv.DictReader(f)
        for row in reader:
            key = (row.get("key") or "").strip()
            if not key or key.startswith("@"):
                continue
            en_val = row.get("English", "")
            ta_val = row.get("Tamil", "")
            hi_val = row.get("Hindi", "")
            reviewed = (row.get("reviewed") or "").strip()

            if en_val and en_arb.get(key) != en_val:
                en_arb[key] = en_val
                updated += 1
            if ta_val and ta_arb.get(key) != ta_val:
                ta_arb[key] = ta_val
                updated += 1
            if hi_val and hi_arb.get(key) != hi_val:
                hi_arb[key] = hi_val
                updated += 1

            meta_key = f"@{key}"
            if reviewed:
                reviewed_count += 1
                ta_arb.pop(meta_key, None)
                hi_arb.pop(meta_key, None)
            else:
                ta_arb[meta_key] = {"description": "needs_review"}
                hi_arb[meta_key] = {"description": "needs_review"}

    _save_arb(en_path, en_arb)
    _save_arb(ta_path, ta_arb)
    _save_arb(hi_path, hi_arb)
    print(f"Imported {CSV_PATH}: {updated} translation updates, {reviewed_count} keys marked reviewed.")


if __name__ == "__main__":
    main()
