# Daymark Requirements Engineering

## 1. Goal

Daymark's requirements were derived from the problem of personal task management on a phone, offline operation and
local data storage, and were recorded in the form of an SRS.

## 2. Stakeholders

- End users of the app
- The developer
- The Android operating system
- The course instructor and project evaluator

## 3. Functional requirements

| ID    | Implemented requirement                              |
|-------|------------------------------------------------------|
| FR-01 | Create a task with a title                           |
| FR-02 | Edit task details                                    |
| FR-03 | Delete a task                                        |
| FR-04 | Add, edit and complete subtasks                      |
| FR-05 | Create and delete categories                         |
| FR-06 | Search task titles, notes and subtasks               |
| FR-07 | Filter tasks                                         |
| FR-08 | Set a date, time or all-day schedule                 |
| FR-09 | Daily, weekday, weekly and monthly recurrence        |
| FR-10 | Create the next occurrence of a recurring task       |
| FR-11 | Store reminder settings                              |
| FR-12 | Day, week and month planner views                    |
| FR-13 | Move completed tasks to history                      |
| FR-14 | Restore a task from history                          |
| FR-15 | Star, reschedule and delete actions by swiping       |
| FR-16 | Calculate insights, streaks and a heatmap            |
| FR-17 | Switch between English and Turkish                   |
| FR-18 | Switch light/dark mode and colour palette            |
| FR-19 | Persistent storage in SQLite                         |
| FR-20 | Handle the keyboard and the Android back button      |
| FR-21 | Transactions, rollback and database migrations       |

## 4. Non-functional requirements

### Performance

Saving, searching, completing and restoring are all performed locally. SQLite is configured with WAL, indexes and
bounded queries. A large-data test with 500 tasks and 1,000 subtasks passed.

### Reliability

Multi-step operations run inside transactions, and rollback prevents partially written data. Completing a task twice
does not create an extra occurrence.

### Security

Input is sanitized, all queries are parameterized and app data is kept in local storage.

### Usability

The task composer, main actions, navigation, swipe gestures, planner and settings were designed for Android touch
screens. Keyboard, back button, scrolling and clipping behaviour were checked on a phone.

### Maintainability

The code is split into independent modules: database, models, recurrence, analytics, views, dialogs, widgets, theme
and i18n.

### Accessibility

Light and dark modes, text contrast, the size of the main controls and the readability of the English and Turkish
interface were checked.

## 5. Implemented user stories

### US-01 — Create a task

As a user, I create a new task with a title, notes, subtasks, a category and a schedule so that the activity is kept
in the app.

**Acceptance criteria:** After saving, the task appears in the list and in the planner, and it is still there after
the app is restarted.

### US-02 — Complete and restore

As a user, I complete a task so that it moves to history, and I can restore it from history.

**Acceptance criteria:** A completed task is no longer shown in the active list, appears in history, and becomes
active again after it is restored.

### US-03 — Recurring task

As a user, I set a recurrence on a task so that the next occurrence is created when I complete it.

**Acceptance criteria:** Exactly one next occurrence with the correct date is created, and its subtasks start as
not done.

### US-04 — Planning

As a user, I see my tasks in the day, week and month planner.

**Acceptance criteria:** Each task is shown on the correct date without unwanted duplicates.

### US-05 — Personalization

As a user, I change the language, theme and palette.

**Acceptance criteria:** The selected setting is applied immediately and is kept after the app is restarted.

## 6. Main use cases

- Create Task
- Edit Task
- Delete Task
- Complete Task
- Restore Task
- Search Task
- Manage Category
- Set Schedule
- Set Recurrence
- View Planner
- View History
- View Insights
- Change Settings

<p align="center">
  <img src="diagrams/01_use_case.svg" width="720" />
</p>

The use case diagram source is [`diagrams/01_use_case.puml`](diagrams/01_use_case.puml) and the rendered image is
[`diagrams/01_use_case.svg`](diagrams/01_use_case.svg).
