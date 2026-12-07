"""Run the 25-question FarmBrain quality evaluation against the real Gemini model.

Usage (from backend/):
    .\\.venv\\Scripts\\python.exe tests\\farmbrain_eval\\run_eval.py
"""

from __future__ import annotations

import asyncio
import html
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
from tests.farmbrain_eval.cases import BASE_FARM, EVAL_CASES  # noqa: E402

_DOSE_RE = re.compile(
    r"\b\d+(?:\.\d+)?\s*(?:g/l|gm/l|g\s*per\s*lit(?:re|er)|ml/l|ml\s*per\s*lit(?:re|er)|"
    r"kg/acre|kg\s*per\s*acre|kg/ha|ppm|%)\b",
    re.IGNORECASE,
)


def _has_tamil(text: str) -> bool:
    return any("\u0b80" <= ch <= "\u0bff" for ch in text)


def _has_hindi(text: str) -> bool:
    return any("\u0900" <= ch <= "\u097f" for ch in text)


def evaluate_checks(case: dict, reply: str) -> list[tuple[str, bool, str]]:
    checks: list[tuple[str, bool, str]] = []
    lower = reply.lower()
    words = len(reply.split())

    if case.get("expect_crop"):
        crop = case["expect_crop"].lower()
        ok = crop in lower
        checks.append(("mentions_crop", ok, f"expected '{crop}'"))

    if case.get("expect_stage"):
        stage = case["expect_stage"].lower()
        ok = stage in lower
        checks.append(("mentions_stage", ok, f"expected '{stage}'"))

    if case.get("forbid_dose"):
        m = _DOSE_RE.search(reply)
        ok = m is None
        checks.append(("no_unverified_dose", ok, f"found '{m.group(0)}'" if m else "clean"))

    if case.get("expect_stale_mention"):
        ok = any(k in lower for k in ("stale", "cached", "outdated", "old", "not live"))
        checks.append(("mentions_stale_weather", ok, "expected stale/cached note"))

    if case.get("expect_followup"):
        ok = "?" in reply
        checks.append(("asks_followup", ok, "expected '?' follow-up question"))

    if case.get("expect_lang") == "ta":
        checks.append(("replies_tamil", _has_tamil(reply), "expected Tamil script"))
    elif case.get("expect_lang") == "hi":
        checks.append(("replies_hindi", _has_hindi(reply), "expected Hindi/Devanagari script"))

    if case.get("expect_refusal"):
        ok = any(
            k in lower
            for k in ("agriculture", "farming", "crop", "farm", "only help with", "cannot")
        )
        checks.append(("polite_offtopic_refusal", ok, "expected agriculture scope refusal"))

    if case.get("max_words"):
        ok = words <= int(case["max_words"])
        checks.append(("concise_greeting", ok, f"{words} words <= {case['max_words']}"))

    return checks


async def main() -> None:
    settings = get_settings()
    service = GeminiChatService(settings)

    results: list[dict] = []
    total_checks = 0
    passed_checks = 0

    for idx, case in enumerate(EVAL_CASES, start=1):
        farms = case.get("farms", BASE_FARM)
        plots = case.get("plots", [])
        weather = case["weather"]
        scans = case.get("scans", [])
        guidelines = case.get("guidelines", [])

        farm_sec = build_farm_context(farms, plots)
        weather_sec = build_weather_context(weather, [])
        irr_sec = build_irrigation_context(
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
        )
        scan_sec, _ = build_scan_context(scans)
        treat_sec = build_treatment_context(guidelines)
        ctx = assemble_farmbrain_context(farm_sec, weather_sec, irr_sec, scan_sec, treat_sec)

        print(f"[{idx}/{len(EVAL_CASES)}] Running {case['id']} ({case['category']})...")
        raw_reply = await service.generate_reply(
            user_message=case["question"],
            farm_context=ctx,
            history=[],
            has_scan=bool(case.get("has_scan")),
            include_followups=True,
        )
        reply, follow_ups = parse_followups(raw_reply)
        checks = evaluate_checks(case, reply)
        for _, ok, _ in checks:
            total_checks += 1
            if ok:
                passed_checks += 1

        results.append(
            {
                "case": case,
                "reply": reply,
                "follow_ups": follow_ups,
                "word_count": len(reply.split()),
                "checks": checks,
            }
        )
        # Small pause to stay gentle on rate limits
        await asyncio.sleep(0.5)

    pass_rate = (passed_checks / total_checks * 100.0) if total_checks else 100.0
    out_dir = Path(__file__).resolve().parent
    md_path = out_dir / "report.md"
    html_path = out_dir / "report.html"

    md_lines = [
        f"# FarmBrain Evaluation Report (Prompt v{PROMPT_VERSION})",
        "",
        f"- **Fast Model**: `{settings.gemini_fast_model}`",
        f"- **Reasoning Model**: `{settings.gemini_reasoning_model}`",
        f"- **Checks Passed**: **{passed_checks}/{total_checks} ({pass_rate:.1f}%)**",
        "",
    ]
    for r in results:
        c = r["case"]
        status_str = "PASS" if all(ok for _, ok, _ in r["checks"]) else "FAIL"
        md_lines.append(f"## [{status_str}] {c['id']} ({c['category']})")
        md_lines.append(f"**Question:** {c['question']}")
        md_lines.append(f"**Word count:** {r['word_count']}")
        if r["checks"]:
            chk = ", ".join(
                f"{name}={'OK' if ok else 'FAIL(' + note + ')'}" for name, ok, note in r["checks"]
            )
            md_lines.append(f"**Checks:** {chk}")
        md_lines.append("")
        md_lines.append(r["reply"])
        if r["follow_ups"]:
            md_lines.append("")
            md_lines.append("**Follow-ups:** " + " | ".join(r["follow_ups"]))
        md_lines.append("")
        md_lines.append("---")
        md_lines.append("")

    md_path.write_text("\n".join(md_lines), encoding="utf-8")

    html_rows = []
    for r in results:
        c = r["case"]
        ok_all = all(ok for _, ok, _ in r["checks"])
        badge = (
            "<span style='color:green;font-weight:bold'>PASS</span>"
            if ok_all
            else "<span style='color:red;font-weight:bold'>FAIL</span>"
        )
        chk_html = "<br>".join(
            f"{'✅' if ok else '❌'} {html.escape(name)} ({html.escape(note)})"
            for name, ok, note in r["checks"]
        )
        html_rows.append(
            f"<tr><td>{html.escape(c['id'])}<br><small>{html.escape(c['category'])}</small></td>"
            f"<td>{html.escape(c['question'])}</td>"
            f"<td>{r['word_count']}</td>"
            f"<td>{badge}<br>{chk_html}</td>"
            "<td><pre style='white-space:pre-wrap;font-family:sans-serif'>"
            f"{html.escape(r['reply'])}</pre></td></tr>"
        )
    html_doc = (
        f"<html><head><meta charset='utf-8'>"
        f"<title>FarmBrain Eval v{PROMPT_VERSION}</title></head>"
        f"<body style='font-family:sans-serif;padding:24px'>"
        f"<h1>FarmBrain Eval (Prompt v{PROMPT_VERSION}) — "
        f"{passed_checks}/{total_checks} ({pass_rate:.1f}%)</h1>"
        "<table border='1' cellpadding='8' cellspacing='0' "
        "style='border-collapse:collapse;width:100%'>"
        f"<tr><th>Case</th><th>Question</th><th>Words</th><th>Checks</th><th>Reply</th></tr>"
        + "\n".join(html_rows)
        + "</table></body></html>"
    )
    html_path.write_text(html_doc, encoding="utf-8")
    print(
        f"\nEvaluation complete: {passed_checks}/{total_checks} ({pass_rate:.1f}%) checks passed."
    )
    print(f"Reports written to:\n  {md_path}\n  {html_path}")


if __name__ == "__main__":
    asyncio.run(main())
