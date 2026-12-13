# Daymark

**Daymark** is a local-first task manager and day planner for Android, built with Python, PySide6 (Qt) and SQLite.
It was developed for the Software Engineering Project course at Urmia University and has been installed and tested
on a real Android phone.

<p align="center">
  <img src="docs/screenshots/tasks.jpg" width="230" alt="Tasks">
  <img src="docs/screenshots/planner.jpg" width="230" alt="Planner">
  <img src="docs/screenshots/mine.jpg" width="230" alt="Mine / insights">
</p>

## Features

- Tasks with categories, notes, subtasks, stars, scheduled date/time and offline reminders in the open Android app
- Recurring tasks (daily, weekdays, weekly, monthly)
- Day, week and month planner
- History with restore
- Swipe actions to star, reschedule or delete a task
- Insights: weekly statistics, streaks and upcoming tasks
- English and Turkish interface, light/dark mode and multiple colour palettes
- All data stays on the device (SQLite, no account and no network access)

## Run on desktop

```bash
python3 -m pip install -r requirements.txt
python3 main.py
```

## Build for Android

Follow the [Android build guide](docs/09_deployment_and_devops.md#build-an-arm64-debug-apk)
to build a debug APK from a clean clone and install it through ADB.

## Tests and quality checks

```bash
python3 -m pip install -r requirements.txt -r requirements-dev.txt
QT_QPA_PLATFORM=offscreen python3 -m pytest -q
python3 -m ruff check main.py daymark tests tools
```

Or run every check (compile, quality check, Ruff, tests, coverage, Bandit, pip-audit) and save a report:

```bash
./scripts/02_verify_project.sh
```

CI (GitHub Actions) runs the tests with coverage, Ruff, Bandit and pip-audit on every push.

### Test results

```text
46 automated tests passed
31 formal test cases passed
0 failed
Core branch coverage: 93%
Manual and UAT scenarios: PASS
```

## Project structure

```text
Daymark/
├── .github/        CI workflow, issue and pull request templates
├── daymark/        application source
├── tests/          automated tests
├── tools/          quality check, UAT runner and evidence tools
├── scripts/        verification, UAT and device evidence scripts
├── docs/           project documentation and UML diagrams
├── main.py         entry point
├── requirements.txt
├── requirements-dev.txt
└── pyproject.toml
```

## Documentation

The full project documentation — requirements, methodology, architecture, UML diagrams, testing, QA, deployment,
security and accessibility — is in the [`docs`](docs/README.md) folder.

## Collecting evidence from an installed app

With a phone connected over ADB:

```bash
./scripts/03_collect_installed_app_evidence.sh
```
