# Contribution Rules

Rules for changes to Daymark:

- Code for a feature goes into the module responsible for that area.
- The related tests are run together with every change.
- Ruff, pytest and coverage are run before a change is committed.
- APK files, databases, logs, caches and keystores are never committed.
- Commit messages start with one of `feat`, `fix`, `test`, `docs` or `chore`.
- Database changes come with a migration and a regression test.
- UI changes must match the design system and the Android behaviour.
