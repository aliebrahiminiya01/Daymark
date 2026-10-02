# Version Control

## 1. Repository

The Daymark source code is kept in a public GitHub repository:

```text
https://github.com/aliebrahiminiya01/Daymark
```

The repository contains the app source, tests, documentation, diagrams, quality-check scripts and configuration files.

## 2. Repository structure

```text
Daymark/
├── .github/
├── daymark/
├── tests/
├── tools/
├── scripts/
├── docs/
├── main.py
├── requirements.txt
├── requirements-dev.txt
├── pyproject.toml
├── README.md
└── .gitignore
```

## 3. `.gitignore`

The `.gitignore` file keeps generated and private files out of the repository:

- Virtual environments
- Python caches
- pytest and coverage caches
- Build directories
- APK and AAB files
- SQLite databases
- Logs
- Keystores
- Android toolchain caches
- Local evidence files

## 4. README and contribution guidelines

The README describes the project, its features, technologies, source layout and how to run the tests.
`CONTRIBUTING.md` defines the commit naming rules and the tests and quality checks to run before a change.

## 5. Commit categories

Changes are recorded with the following prefixes:

- `feat` for features
- `fix` for bug fixes
- `test` for tests
- `docs` for documentation
- `chore` for configuration and maintenance

## 6. Generated files

APKs, databases, logs, caches and environments are not committed. Only source code, tests, documentation and
reproducible configuration are stored in the repository.
