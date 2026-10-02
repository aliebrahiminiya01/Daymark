# Implementation Best Practices in Daymark

## 1. Coding standard

The Python code follows PEP 8, with meaningful names, type hints and a clear split of responsibilities between
modules. `compileall` and Ruff run automatically on all Python files.

## 2. Modular code

- `models.py` holds the domain model.
- `database.py` centralizes all persistence.
- `recurrence.py` keeps the recurrence logic separate.
- `analytics.py` keeps statistics separate from the UI.
- `views.py` holds the screens.
- `dialogs.py` holds forms and dialogs.
- `widgets.py` implements reusable controls.
- `theme.py` manages colours and appearance.
- `i18n.py` holds the translations.

## 3. Readability

- Class and method names describe their responsibility.
- SQLite queries are centralized in the repository.
- Shared widgets reduce duplicated UI code.
- Platform-specific behaviour is separated from the domain logic.
- Theme constants live in central tokens.

## 4. Error handling

- Multi-step database operations run inside transactions.
- Updating a non-existent ID triggers a rollback.
- `sys.excepthook` writes unhandled errors to `daymark-crash.log`.
- UI errors never leave partially written data behind.
- Migrations from the previous schema are covered by a regression test.

## 5. Logging

The app stores crash reports with a timestamp and stack trace in its data folder. During Android testing, Logcat was
collected to check startup and runtime behaviour.

## 6. Dependency management

- `requirements.txt` lists the runtime dependencies.
- `requirements-dev.txt` lists the test and QA tools.
- `pyproject.toml` holds the pytest, coverage and Ruff configuration.
- PySide6 is pinned to major version 6.

## 7. Data integrity

- `PRAGMA foreign_keys = ON`
- WAL journal mode
- A busy timeout to reduce lock errors
- Parameterized queries
- Transactions and rollback
- Indexes on date, status, category and the generated-task link
- Cascading deletion of subtasks
- Tasks are kept when their category is deleted

## 8. Android UI optimizations

- Compression of high-frequency Qt events
- Controlled refreshes
- Position animations
- Controlled vertical scrolling
- Clipping prevention
- Keyboard and back button handling
- Swipe axis locking
