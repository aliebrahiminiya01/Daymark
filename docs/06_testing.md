# Daymark Software Testing

## 1. Results

All automated, integration, system and manual tests passed.

```text
Automated tests: 46 PASS
Automated failures: 0
Core branch coverage: 93%
Formal test cases: 31 PASS
Manual/UAT failures: 0
```

## 2. Unit tests

Unit tests cover the independent logic:

- Daily, weekday, weekly and monthly recurrence
- End-of-month handling
- Calendar conversion
- Date and time formatting
- Analytics
- Completion streaks
- Palettes and contrast
- Responsive layout decisions
- Language selection
- Model behaviour

## 3. Integration tests

Integration tests cover the interaction between the database and the domain:

- Saving and editing tasks
- Completing and restoring
- Creating the next occurrence
- Idempotency
- Subtask persistence
- Search
- Reminder state
- Category integrity
- Transaction rollback
- Migration from the old schema
- Cascading deletion
- Data preservation

## 4. System and end-to-end tests

Complete user flows were run in the app:

- Creating a task
- Adding subtasks, a category and a schedule
- Editing a task
- Search and filters
- Completing a task and history
- Restoring
- Planner
- Swipe actions
- Settings
- Themes and palettes
- Restarting the app and keeping the data

## 5. User acceptance testing

The app was tested on a real Android phone. The UAT scenarios included:

- Using the keyboard
- The Android back button
- Swiping
- Scrolling
- Scheduling
- Day, week and month views
- History
- Settings
- English and Turkish
- Light and dark mode
- All three palettes
- Backgrounding and relaunching
- Persistence
- Large amounts of data

All UAT scenarios passed.

## 6. Automated testing

The automated tests run with pytest:

```bash
PYTHONPATH=. QT_QPA_PLATFORM=offscreen python -m pytest -q
```

Result:

```text
46 passed
```

Coverage of the non-GUI core:

```text
analytics.py        93%
calendar_utils.py   91%
database.py         92%
device.py          100%
formatting.py       91%
i18n.py             94%
models.py           98%
recurrence.py      100%
TOTAL               93%
```

## 7. Testing approach

The project used **test-after development with regression tests**: once a feature was stable, tests were added for it.
Every bug that was found was first reproduced with a test case and the test was run again after the fix.

Examples of regression tests:

- Completing a recurring task twice
- Restoring without deleting a manual duplicate
- Migration of the `generated_from_id` column
- Rollback for a non-existent ID
- Schedule width guard
- Vertical scrolling
- Swipe position animation
- Category strip sizing when shown from a hidden page

## 8. Formal test cases

| ID             | Scenario                                         | Result   |
|----------------|--------------------------------------------------|----------|
| `TC-TASK-01`   | Create a valid task                              | **PASS** |
| `TC-TASK-02`   | Edit a task and keep its data                    | **PASS** |
| `TC-TASK-03`   | Reject an empty or space-only title              | **PASS** |
| `TC-TASK-04`   | Complete and restore a task                      | **PASS** |
| `TC-TASK-05`   | Delete a task and its subtasks                   | **PASS** |
| `TC-SUB-01`    | Save and search subtasks                         | **PASS** |
| `TC-CAT-01`    | Create a category and prevent duplicates         | **PASS** |
| `TC-CAT-02`    | Delete a category without deleting its tasks     | **PASS** |
| `TC-SEARCH-01` | Search titles, notes and subtasks                | **PASS** |
| `TC-SCH-01`    | Save date, time and all-day                      | **PASS** |
| `TC-SCH-02`    | Quick date actions and clearing the schedule     | **PASS** |
| `TC-SCH-03`    | Schedule without horizontal scrolling or clipping | **PASS** |
| `TC-REC-01`    | Next daily and weekly occurrence                 | **PASS** |
| `TC-REC-02`    | Weekdays skipping the weekend                    | **PASS** |
| `TC-REC-03`    | Monthly at the end of the month                  | **PASS** |
| `TC-REC-04`    | Idempotent completion                            | **PASS** |
| `TC-REST-01`   | Safe restore of a recurring task                 | **PASS** |
| `TC-REM-01`    | Keep and reset the reminder state                | **PASS** |
| `TC-PLAN-01`   | Day, week and month views                        | **PASS** |
| `TC-HIST-01`   | History and restore from the UI                  | **PASS** |
| `TC-SWIPE-01`  | Swipe and axis lock                              | **PASS** |
| `TC-IME-01`    | Order of closing the keyboard and dialog on back | **PASS** |
| `TC-IME-02`    | Continue typing after a pause                    | **PASS** |
| `TC-SET-01`    | English and Turkish at runtime                   | **PASS** |
| `TC-PAL-01`    | Palette, contrast and persistence                | **PASS** |
| `TC-AN-01`     | Streak and insight snapshot                      | **PASS** |
| `TC-DB-01`     | Rollback and orphan prevention                   | **PASS** |
| `TC-MIG-01`    | Migration and data preservation                  | **PASS** |
| `TC-LIFE-01`   | Restart, background and relaunch                 | **PASS** |
| `TC-PERF-01`   | 500 tasks and 1,000 subtasks                     | **PASS** |
| `TC-DEVICE-01` | Running the installed build on an Android phone  | **PASS** |

<p align="center">
  <img src="diagrams/08_test_strategy.svg" width="720" />
</p>

<p align="center">
  <img src="diagrams/15_test_execution_flow.svg" width="720" />
</p>

The test strategy diagram source is [`diagrams/08_test_strategy.puml`](diagrams/08_test_strategy.puml) and the test
execution diagram source is [`diagrams/15_test_execution_flow.puml`](diagrams/15_test_execution_flow.puml).
