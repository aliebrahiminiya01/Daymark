# Security, Privacy, Accessibility and Ethics

## 1. Security boundary

Daymark is a local-first app. Tasks, subtasks, categories and settings are stored in the app's local SQLite database.
In normal use the app never sends data to a server.

<p align="center">
  <img src="diagrams/13_security_boundary.svg" width="720" />
</p>

The security boundary diagram source is [`diagrams/13_security_boundary.puml`](diagrams/13_security_boundary.puml).

## 2. Input validation

- Task titles are cleaned with `strip`.
- Empty titles are not saved.
- Empty subtask titles are not written to the database.
- Category names are cleaned.
- Date, time, reminder and recurrence are stored consistently.
- Clearing the date also clears the values that depend on it.

## 3. Database protection

- Queries use placeholders and parameters.
- User input is never concatenated into SQL strings.
- Foreign keys are enabled.
- Transactions and rollback are used.
- No orphaned subtasks are created.
- Deleting a category does not delete its tasks.
- Migrations were tested with data from the previous version.

## 4. Privacy

- Task data stays on the device.
- There is no cloud account and no network synchronization.
- No secrets, tokens or keystores are stored in the repository.
- `.gitignore` excludes the database, logs and local artifacts.
- Crash logs are kept in the app's data folder.

## 5. Vulnerability control

- SQL injection is prevented by parameterized queries.
- Bandit scans the Python code.
- pip-audit checks the runtime dependencies.
- The quality check looks for committed private keys and tokens.
- Input validation prevents invalid data from being stored.

## 6. Accessibility

- Main text has sufficient contrast.
- Light and dark modes are implemented.
- All three palettes were checked in both modes.
- The main controls are large enough for touch.
- Important information is never conveyed by colour alone.
- The English and Turkish interfaces were checked for truncation and readability.
- Scrolling and clipping were tested on a phone.

## 7. Design ethics

- The app uses no dark patterns.
- Deleting a task requires an explicit action.
- Insights are informative and do not judge the user.
- Personal data is never shared for advertising or external analytics.
- Features are designed to make task management simpler.

## 8. Result

The data security, privacy, input validation, accessibility and design ethics measures were implemented and tested
in the final version.
