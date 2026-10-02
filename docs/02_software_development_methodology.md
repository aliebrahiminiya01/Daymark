# Daymark Software Development Methodology

## 1. Method used

Daymark was developed with **Scrumban**. Iterations were used to split the work into features, and a Kanban flow was
used to manage Android UI fixes, bugs and repeated reviews.

## 2. Iterations

### Iteration 1 — Core and database

- Design of the task, subtask and category models
- SQLite schema design
- Repository and CRUD implementation
- Transactions
- Recurrence
- First core and database tests

### Iteration 2 — Task management

- Tasks screen
- Task composer
- History
- Categories and search
- Connecting the UI to the core and the database
- Design and review of the task flow

### Iteration 3 — Planner and personalization

- Day, week and month planner
- Settings
- Mine/Insights
- English and Turkish languages
- Light/dark mode and three palettes

### Iteration 4 — Android stability

- Keyboard and back button fixes
- Scrolling and clipping fixes
- Schedule fixes
- Swipe fixes
- Geometry and animation fixes
- Testing on a real Android phone

### Iteration 5 — Testing and documentation

- Unit and integration tests
- System tests and UAT
- Coverage measurement
- Static analysis
- GitHub Actions setup
- Final documentation and demo

## 3. Workflow

Every work item moved from *defined* to *in progress*, *review*, *testing* and *done*. Android bugs were closed only
after they had been reproduced, fixed and covered by a regression test.

## 4. Planning and reviews

- Iteration planning to choose the features of each stage
- Integration checkpoints when connecting modules
- Reviewing the UI against the design
- Reviewing the schema and repository contracts
- A test cycle after each feature was stabilized
- A final review at the end of each iteration

## 5. Definition of Done

A work item was marked as done when:

- its code was placed in the right module,
- the main functionality worked,
- data was stored correctly,
- the related automated or manual tests passed,
- the UI matched the UX design,
- no known regression was introduced,
- the documentation for that feature was completed.

## 6. Outcome

Scrumban made it possible to work on the core, UI, database and design in parallel streams, and to handle Android
fixes without breaking the iteration structure.
