# Daymark Project Documentation

## 1. Documents

The documentation is organized by project evaluation area:

| Document                                   | Contents                                          |
|--------------------------------------------|---------------------------------------------------|
| `00_project_overview.md`                   | Product overview                                  |
| `01_requirements_engineering.md`           | SRS, functional/non-functional requirements, user stories and use cases |
| `02_software_development_methodology.md`   | Scrumban, iterations and workflow                 |
| `03_design_and_architecture.md`            | Architecture, class, sequence and ER diagrams, patterns |
| `04_version_control_and_collaboration.md`  | Repository, Git, README and `.gitignore`          |
| `05_implementation_best_practices.md`      | Coding standard, error handling and dependencies  |
| `06_testing.md`                            | Unit, integration, system and UAT tests and results |
| `07_quality_assurance_and_code_quality.md` | Static analysis, CI and coverage                  |
| `08_documentation.md`                      | Structure of the documentation                    |
| `09_deployment_and_devops.md`              | Android deployment, logging and maintenance       |
| `10_security_ethics_accessibility.md`      | Security, privacy, accessibility and ethics       |

## 2. SRS

The requirements document contains the functional and non-functional requirements, user stories, use cases and
acceptance criteria.

## 3. Design document

The design document contains:

- High-level architecture
- Module structure
- Component diagram
- Class diagram
- Sequence diagram
- ER diagram
- Design patterns
- Maintainability and extensibility

## 4. User documentation

The README describes the app's features and main user flows. Real screenshots of the app are in the
[`screenshots`](screenshots) folder:

<img src="screenshots/tasks.jpg" width=200>
<img src="screenshots/planner.jpg" width=200>
<img src="screenshots/mine.jpg" width=200>

## 5. Developer documentation

The developer documentation covers the source structure, module responsibilities, dependencies, tests, coverage,
database, CI and scripts.

## 6. Diagrams

The PlantUML sources are in the [`diagrams`](diagrams) folder. The diagrams match the implemented architecture and
behaviour.

## 7. Scope

The documents describe only features and processes that were actually implemented, and they match the source
structure, the tests and the app's user interface.
