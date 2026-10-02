#!/usr/bin/env python3
from __future__ import annotations

import argparse
import datetime as dt
import json
import subprocess
from pathlib import Path

SECTIONS = {
    "core": [
        ("UAT-CORE-01", "A recurring task creates exactly one next occurrence"),
        ("UAT-CORE-02", "Completing a task again does not create a duplicate"),
        ("UAT-CORE-03", "Mine and the streak are shown correctly with sample data"),
    ],
    "database": [
        ("UAT-DB-01", "Tasks, subtasks and categories are kept after a restart"),
        ("UAT-DB-02", "Deleting a category does not delete its tasks"),
        ("UAT-DB-03", "Upgrading the app keeps the existing data"),
    ],
    "tasks_ui": [
        ("UAT-UI-01", "A simple task is created and shown in the list"),
        ("UAT-UI-02", "An empty title is not saved"),
        ("UAT-UI-03", "Editing does not remove notes or subtasks"),
        ("UAT-UI-04", "Complete, history and restore work correctly"),
        ("UAT-UI-05", "Swiping does not interfere with vertical scrolling"),
    ],
    "planner_ui": [
        ("UAT-PLAN-01", "Day, week and month views show the correct dates"),
        ("UAT-PLAN-02", "Back closes the keyboard first, then the dialog"),
        ("UAT-PLAN-03", "The schedule has no horizontal scrolling or clipping"),
        ("UAT-PLAN-04", "Background, foreground and relaunch work without errors"),
    ],
    "task_ux": [
        ("UAT-UX-01", "A tester can create a task without any explanation"),
        ("UAT-UX-02", "The main actions and feedback messages are clear"),
        ("UAT-UX-03", "Deleting is never accidental or ambiguous"),
    ],
    "design_accessibility": [
        ("UAT-DES-01", "All three palettes are readable in light and dark mode"),
        ("UAT-DES-02", "Text and controls are not clipped"),
        ("UAT-DES-03", "The main controls are large enough for touch"),
        ("UAT-DES-04", "English and Turkish are displayed without visual issues"),
    ],
}

def command_output(command: list[str]) -> str:
    try:
        return subprocess.check_output(command, text=True, stderr=subprocess.STDOUT).strip()
    except Exception:
        return "unavailable"

def main() -> int:
    parser = argparse.ArgumentParser()
    parser.add_argument("section", choices=["all", *SECTIONS])
    parser.add_argument("--root", default=".")
    args = parser.parse_args()

    root = Path(args.root).resolve()
    stamp = dt.datetime.now().strftime("%Y%m%d-%H%M%S")
    out_dir = root / "artifacts" / "uat"
    out_dir.mkdir(parents=True, exist_ok=True)
    report_path = out_dir / f"UAT_REPORT_{stamp}.md"
    json_path = out_dir / f"UAT_REPORT_{stamp}.json"

    adb = command_output(["bash", "-lc", "command -v adb || true"])
    device = "unavailable"
    android = "unavailable"
    resolution = "unavailable"
    if adb:
        device = command_output([adb, "shell", "getprop", "ro.product.manufacturer"]) + " " + command_output(
            [adb, "shell", "getprop", "ro.product.model"]
        )
        android = command_output([adb, "shell", "getprop", "ro.build.version.release"])
        resolution = command_output([adb, "shell", "wm", "size"])

    selected = list(SECTIONS) if args.section == "all" else [args.section]
    results = []

    print("For each scenario enter:")
    print("  p = PASS, f = FAIL, b = BLOCKED")
    print()

    for section_name in selected:
        print(f"\n=== {section_name} ===")
        for test_id, description in SECTIONS[section_name]:
            while True:
                answer = input(f"{test_id}: {description} [p/f/b]: ").strip().lower()
                if answer in {"p", "f", "b"}:
                    break
            status = {"p": "PASS", "f": "FAIL", "b": "BLOCKED"}[answer]
            results.append(
                {
                    "section": section_name,
                    "id": test_id,
                    "description": description,
                    "status": status,
                }
            )

    passed = sum(item["status"] == "PASS" for item in results)
    failed = sum(item["status"] == "FAIL" for item in results)
    blocked = sum(item["status"] == "BLOCKED" for item in results)
    decision = "APPROVED" if failed == 0 and blocked == 0 else ("REJECTED" if failed else "CONDITIONAL")

    lines = [
        "# Android Device UAT Report",
        "",
        f"- Run at: {dt.datetime.now().isoformat(timespec='seconds')}",
        f"- Commit: {command_output(['git', '-C', str(root), 'rev-parse', '--short', 'HEAD'])}",
        f"- Device: {device}",
        f"- Android: {android}",
        f"- Resolution: {resolution}",
        f"- Result: {decision}",
        "",
        "## Summary",
        "",
        f"- PASS: {passed}",
        f"- FAIL: {failed}",
        f"- BLOCKED: {blocked}",
        "",
        "## Results",
        "",
        "| ID | Section | Scenario | Result |",
        "|---|---|---|---|",
    ]
    for item in results:
        lines.append(f"| {item['id']} | {item['section']} | {item['description']} | **{item['status']}** |")
    lines += [
        "",
        "## Release decision",
        "",
        f"UAT status of this run: **{decision}**.",
        "",
        "This report was generated by a script and does not need manual editing.",
    ]
    report_path.write_text("\n".join(lines) + "\n", encoding="utf-8")
    json_path.write_text(json.dumps(results, ensure_ascii=False, indent=2), encoding="utf-8")

    print()
    print(f"UAT report: {report_path}")
    return 0 if failed == 0 else 1

if __name__ == "__main__":
    raise SystemExit(main())
