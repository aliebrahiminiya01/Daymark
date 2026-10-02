# Daymark Design and Architecture

## 1. High-level architecture

Daymark is implemented as a local-first **modular monolith**. All features live in a single Android app, but the
logic, the user interface and persistence are kept in separate modules.

Logical layers:

1. **Presentation:** window, views, dialogs, widgets, theme and i18n
2. **Domain/Application:** models, recurrence, analytics and calendar utilities
3. **Persistence/Infrastructure:** database, SQLite, settings and the device adapter

<p align="center">
  <img src="diagrams/03_component_architecture.svg" width="720" />
</p>

The component diagram source is [`diagrams/03_component_architecture.puml`](diagrams/03_component_architecture.puml).

## 2. Main modules

| File                       | Responsibility                                        |
|----------------------------|-------------------------------------------------------|
| `main.py`                  | Starts the QApplication, event handling, crash logging |
| `daymark/window.py`        | Main shell, navigation and coordination of the views  |
| `daymark/views.py`         | Tasks, planner and history                            |
| `daymark/dialogs.py`       | Task composer and interactive dialogs                 |
| `daymark/widgets.py`       | Reusable controls and swipe                           |
| `daymark/models.py`        | Task, subtask and category models                     |
| `daymark/database.py`      | Schema, repository, CRUD, transactions and migrations |
| `daymark/recurrence.py`    | Calculation of the next occurrence                    |
| `daymark/analytics.py`     | Streaks, summaries and heatmap                        |
| `daymark/theme.py`         | Colour tokens, themes and palettes                    |
| `daymark/i18n.py`          | English and Turkish translations                      |
| `daymark/device.py`        | Screen size and Android-specific behaviour            |
| `daymark/notifications.py` | Reminder state                                        |

## 3. Low-level design

### Class diagram

The main classes are `Database`, `Task`, `Subtask` and `Category`. Views read data from the database and work with
the domain models.

<p align="center">
  <img src="diagrams/04_class_diagram.svg" width="720" />
</p>

The class diagram source is [`diagrams/04_class_diagram.puml`](diagrams/04_class_diagram.puml).

### Sequence diagram

Creating a task consists of reading the input in the dialog, converting it to a model, calling `save_task` on the
repository, running the SQLite transaction and refreshing the view.

<p align="center">
  <img src="diagrams/05_create_task_sequence.svg" width="720" />
</p>

The sequence diagram source is [`diagrams/05_create_task_sequence.puml`](diagrams/05_create_task_sequence.puml).

### ER diagram

Main relationships:

- A category has many tasks.
- A task has many subtasks.
- A recurring task is linked to its original task through `generated_from_id`.
- Deleting a category does not delete its tasks.
- Deleting a task deletes its subtasks.

<p align="center">
  <img src="diagrams/06_er_diagram.svg" width="720" />
</p>

The ER diagram source is [`diagrams/06_er_diagram.puml`](diagrams/06_er_diagram.puml).

## 4. Design patterns used

### Repository pattern

All SQLite operations are centralized in `Database`. Views and dialogs never run SQL directly.

### Model/view separation

The domain models are independent of the Qt widgets; data moves between layers as `Task`, `Subtask` and `Category`.

### Observer with signals and slots

UI changes are delivered to handlers through Qt signals, and views are refreshed after data changes.

### Strategy for themes and palettes

Themes and palettes are applied through interchangeable colour tokens. Views only use semantic colour roles.

### Adapter for device behaviour

Behaviour that depends on Android or on the screen size is isolated in a small number of modules.

## 5. Maintainability and extensibility

- Each feature lives in its own module.
- SQL is kept in one central repository.
- Recurrence and analytics logic is tested independently of the UI.
- Theming is controlled by tokens.
- Migrations apply schema changes to existing data.
- Shared widgets are reused.

<p align="center">
  <img src="diagrams/07_package_dependencies.svg" width="720" />
</p>

The package dependency diagram source is [`diagrams/07_package_dependencies.puml`](diagrams/07_package_dependencies.puml).
