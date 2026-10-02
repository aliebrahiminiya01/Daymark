# Project Scripts

## `02_verify_project.sh`

Runs compilation, the repository quality check, Ruff, pytest, coverage, Bandit and pip-audit, and saves a report.

```bash
chmod +x scripts/02_verify_project.sh
./scripts/02_verify_project.sh
```

## `03_collect_installed_app_evidence.sh`

Launches the installed Daymark app on a connected phone and saves the device details, package information, Logcat,
activity state, window state and a screenshot. This script does not build or install an APK.

```bash
chmod +x scripts/03_collect_installed_app_evidence.sh
./scripts/03_collect_installed_app_evidence.sh
```

## `04_run_uat.sh`

Runs the UAT scenarios and produces Markdown and JSON reports.

```bash
chmod +x scripts/04_run_uat.sh
./scripts/04_run_uat.sh all
```

## `06_generate_final_evidence.sh`

Combines the latest verification, UAT and device evidence reports into one summary report.

```bash
chmod +x scripts/06_generate_final_evidence.sh
./scripts/06_generate_final_evidence.sh
```
