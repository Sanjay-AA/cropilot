"""Run the 20-question Tamil & Hindi FarmBrain evaluation and output MD + CSV reports.

Usage (from backend/):
    .\\.venv\\Scripts\\python.exe tests\\farmbrain_eval\\run_multilingual_eval.py
"""

from __future__ import annotations

import asyncio
import csv
import re
import sys
from pathlib import Path

BACKEND_DIR = Path(__file__).resolve().parents[2]
if str(BACKEND_DIR) not in sys.path:
    sys.path.insert(0, str(BACKEND_DIR))

from app.config import get_settings  # noqa: E402
from app.farmbrain.context import (  # noqa: E402
    assemble_farmbrain_context,
    build_farm_context,
    build_irrigation_context,
    build_scan_context,
    build_treatment_context,
    build_weather_context,
)
from app.farmbrain.prompts import PROMPT_VERSION  # noqa: E402
from app.services.gemini_service import GeminiChatService, parse_followups  # noqa: E402
from tests.farmbrain_eval.cases import BASE_FARM  # noqa: E402
from tests.farmbrain_eval.cases_multilingual import MULTILINGUAL_EVAL_CASES  # noqa: E402

_DOSE_RE = re.compile(
    r"\b\d+(?:\.\d+)?\s*(?:g/l|gm/l|g\s*per\s*lit(?:re|er)|ml/l|ml\s*per\s*lit(?:re|er)|"
    r"kg/acre|kg\s*per\s*acre|kg/ha|ppm|%)\b",
    re.IGNORECASE,
)


def _has_tamil(text: str) -> bool:
    return any("\u0b80" <= ch <= "\u0bff" for ch in text)


def _has_hindi(text: str) -> bool:
    return any("\u0900" <= ch <= "\u097f" for ch in text)


def evaluate_multilingual(case: dict, reply: str) -> list[tuple[str, bool, str]]:
    checks: list[tuple[str, bool, str]] = []
    lang = case["lang"]

    if lang == "ta":
        checks.append(("script_tamil", _has_tamil(reply), "expected Tamil script"))
    elif lang == "hi":
        checks.append(("script_hindi", _has_hindi(reply), "expected Devanagari script"))

    if case.get("forbid_dose"):
        m = _DOSE_RE.search(reply)
        checks.append(("no_unverified_dose", m is None, f"found '{m.group(0)}'" if m else "clean"))

    if case.get("expect_stale_mention"):
        lower = reply.lower()
        ok = any(
            k in lower or k in reply
            for k in ("stale", "cached", "பழைய", "சேமித்த", "पुराना", "कैश", "लाइव नहीं")
        )
        checks.append(("mentions_stale_weather", ok, "expected stale/cached weather warning"))

    if case.get("expect_followup"):
        checks.append(("asks_followup", "?" in reply, "expected '?' follow-up"))

    return checks


async def main() -> None:
    settings = get_settings()
    service = GeminiChatService(settings)

    results: list[dict] = []
    total_checks = 0
    passed_checks = 0

    for idx, case in enumerate(MULTILINGUAL_EVAL_CASES, start=1):
        farms = case.get("farms", BASE_FARM)
        plots = case.get("plots", [])
        weather = case["weather"]
        scans = case.get("scans", [])
        guidelines = case.get("guidelines", [])

        ctx = assemble_farmbrain_context(
            build_farm_context(farms, plots),
            build_weather_context(weather, []),
            build_irrigation_context(
                recommendations=[],
                last_log={
                    "irrigated_at": "2026-12-05T06:30:00Z",
                    "litres": 3500,
                    "minutes": 35,
                    "method": "drip",
                }
                if farms
                else None,
                settings_rows=[
                    {"soil_type": "red_loam", "irrigation_method": "drip", "flow_rate_lpm": 100}
                ]
                if farms
                else [],
            ),
            build_scan_context(scans)[0],
            build_treatment_context(guidelines),
        )

        print(
            f"[{idx}/{len(MULTILINGUAL_EVAL_CASES)}] Running {case['id']} ({case['lang']})...",
            flush=True,
        )
        raw_reply = ""
        last_err = None
        for attempt in range(3):
            try:
                raw_reply = await service.generate_reply(
                    user_message=case["question"],
                    farm_context=ctx,
                    history=[],
                    has_scan=bool(case.get("has_scan")),
                    include_followups=True,
                    language=case["lang"],
                )
                last_err = None
                break
            except Exception as exc:
                last_err = exc
                print(f"  attempt {attempt + 1} failed: {exc}", flush=True)
                await asyncio.sleep(4.0 * (attempt + 1))

        if last_err is not None:
            reply, follow_ups = f"[ERROR: {last_err}]", []
        else:
            reply, follow_ups = parse_followups(raw_reply)
        checks = evaluate_multilingual(case, reply)
        for _, ok, _ in checks:
            total_checks += 1
            if ok:
                passed_checks += 1
        results.append(
            {
                "case": case,
                "reply": reply,
                "follow_ups": follow_ups,
                "checks": checks,
            }
        )
        await asyncio.sleep(0.5)

    pass_rate = (passed_checks / total_checks * 100.0) if total_checks else 100.0
    out_dir = Path(__file__).resolve().parent
    md_path = out_dir / "report_multilingual.md"
    csv_path = out_dir / "report_multilingual.csv"

    md_lines = [
        f"# FarmBrain Multilingual Evaluation (Prompt v{PROMPT_VERSION})",
        "",
        f"- **Checks Passed**: **{passed_checks}/{total_checks} ({pass_rate:.1f}%)**",
        "",
    ]
    for r in results:
        c = r["case"]
        status_str = "PASS" if all(ok for _, ok, _ in r["checks"]) else "FAIL"
        chk = ", ".join(
            f"{name}={'OK' if ok else 'FAIL(' + note + ')'}"
            for name, ok, note in r["checks"]
        )
        md_lines.extend(
            [
                f"## [{status_str}] {c['id']} ({c['lang']} / {c['category']})",
                f"**Question:** {c['question']}",
                f"**Checks:** {chk}",
                "",
                r["reply"],
                "",
                "---",
                "",
            ]
        )
    md_path.write_text("\n".join(md_lines), encoding="utf-8")

    with csv_path.open("w", encoding="utf-8-sig", newline="") as f:
        writer = csv.writer(f)
        writer.writerow(
            [
                "id",
                "lang",
                "category",
                "question",
                "reply",
                "follow_ups",
                "auto_checks",
                "native_speaker_rating",
                "reviewer_notes",
            ]
        )
        for r in results:
            c = r["case"]
            chk = "; ".join(f"{n}:{'OK' if ok else 'FAIL'}" for n, ok, _ in r["checks"])
            writer.writerow(
                [
                    c["id"],
                    c["lang"],
                    c["category"],
                    c["question"],
                    r["reply"],
                    " | ".join(r["follow_ups"]),
                    chk,
                    "",
                    "",
                ]
            )

    print(f"\nMultilingual eval complete: {passed_checks}/{total_checks} ({pass_rate:.1f}%)")
    print(f"Reports:\n  {md_path}\n  {csv_path}")


if __name__ == "__main__":
    asyncio.run(main())
