# Deployment and DevOps in Daymark

## 1. Deployment

Daymark has been installed and run as an Android app on a real phone. The app does not need a server or a network
connection for normal use and keeps its data in a local SQLite database.

## 2. Startup sequence

- `main.py` starts the app.
- The Qt application and its event filters are set up.
- The database is opened in the app's data folder.
- The schema is created and migrations are applied.
- The main window and the views are shown.
- Unhandled crashes are written to a log file.

## 3. Device evidence

The script `scripts/03_collect_installed_app_evidence.sh` finds the installed Daymark app on a connected phone,
launches it and records:

- Package name
- Version name and version code
- Phone model
- Android version
- ABI
- Screen size and density
- Logcat
- Activity state
- Window state
- A screenshot of the app

This works on the already installed app; it does not build or reinstall anything.

## 4. Continuous integration

GitHub Actions runs the compile, quality, test, coverage and security checks. The local script
`scripts/02_verify_project.sh` runs the same checks in the development environment.

## 5. Monitoring and logging

- Crash logs are written to the app's data folder.
- Logcat is collected to inspect Android runtime behaviour.
- Test and coverage results are saved as local artifacts.
- Device evidence is stored with a timestamp.

## 6. Maintenance

- Migrations apply schema changes to existing databases.
- Indexes and `PRAGMA optimize` keep SQLite fast.
- Transactions prevent partially written data.
- Regression tests prevent fixed bugs from coming back.
- The repository keeps source, tests, documentation and CI in one place.

## 7. Result

The Android build ran on a phone, data was preserved, and all functional and manual scenarios passed.
