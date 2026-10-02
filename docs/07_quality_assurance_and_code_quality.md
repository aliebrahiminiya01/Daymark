# Quality Assurance and Code Quality

## 1. Checks

Daymark's quality checks consist of compilation, static analysis, tests, coverage, a security scan and a dependency
audit.

| Check                 | Tool                     | Result      |
|-----------------------|--------------------------|-------------|
| Python syntax         | `compileall`             | PASS        |
| Repository validation | `tools/quality_check.py` | PASS        |
| Lint and fatal errors | Ruff                     | PASS        |
| Automated tests       | pytest                   | 46 PASS     |
| Branch coverage       | coverage.py              | 93%         |
| Security static scan  | Bandit                   | Run         |
| Dependency audit      | pip-audit                | Run         |
| CI configuration      | GitHub Actions           | Implemented |

## 2. Static code analysis

Ruff checks `main.py`, `daymark`, `tests` and `tools`. The built-in quality check verifies that:

- every Python file can be parsed,
- no forbidden artifacts are committed,
- no private keys or tokens are committed,
- the PlantUML files have valid wrappers,
- internal Markdown links are valid,
- environments, caches and artifacts are excluded from the checks.

## 3. Continuous integration

The workflow is defined in `.github/workflows/ci.yml`. Its steps are:

1. Checkout
2. Set up Python
3. Install the Qt system libraries
4. Install the dependencies
5. Compile
6. Repository quality check
7. Ruff
8. pytest
9. Coverage
10. Bandit
11. pip-audit

<p align="center">
  <img src="diagrams/09_ci_quality.svg" width="720" />
</p>

The CI diagram source is [`diagrams/09_ci_quality.puml`](diagrams/09_ci_quality.puml).

## 4. Coverage

Coverage is measured on the non-GUI core modules. The total is 93%; `recurrence.py` and `device.py` reach 100% and
`models.py` 98%.

## 5. Regression control

Every Android stability fix came with a test or a static check. The covered cases are:

- Re-entrant refresh
- Nested event processing
- Schedule width
- Vertical-only scrolling
- Animation properties
- Child dialog guard
- Palette completeness
- Runtime language switching
- Database migration
- Category strip sizing

## 6. QA result

The final version passed the checks for syntax, automated tests, coverage, data integrity, manual testing and Android
stability.
