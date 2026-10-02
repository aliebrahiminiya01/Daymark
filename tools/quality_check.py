#!/usr/bin/env python3
"""Dependency-free repository checks suitable for local use and CI."""

from __future__ import annotations

import ast
import re
import subprocess
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]

# Generated, external, build and environment directories are never project source.
IGNORED_PARTS = {
    ".git",
    ".venv",
    ".venv-quality",
    "venv",
    "env",
    "ENV",
    "__pycache__",
    ".pytest_cache",
    ".mypy_cache",
    ".ruff_cache",
    ".buildozer",
    "build",
    "dist",
    "dist-android",
    "android-wheels",
    "deployment",
    "artifacts",
    "htmlcov",
    ".eggs",
}

FORBIDDEN_SUFFIXES = {
    ".apk",
    ".aab",
    ".apks",
    ".jks",
    ".keystore",
    ".sqlite",
    ".sqlite3",
    ".db",
    ".log",
}

SECRET_PATTERNS = {
    "private key": re.compile(r"-----BEGIN (?:RSA |EC |OPENSSH )?PRIVATE KEY-----"),
    "GitHub token": re.compile(r"\bgh[pousr]_[A-Za-z0-9_]{30,}\b"),
}


def is_ignored(path: Path) -> bool:
    """Return True for generated or external paths."""
    try:
        relative = path.relative_to(ROOT)
    except ValueError:
        return True
    return any(part in IGNORED_PARTS for part in relative.parts)


def git_project_files() -> list[Path] | None:
    """Return tracked and untracked non-ignored files when ROOT is a Git repository."""
    if not (ROOT / ".git").exists():
        return None

    try:
        result = subprocess.run(
            [
                "git",
                "-C",
                str(ROOT),
                "ls-files",
                "-z",
                "--cached",
                "--others",
                "--exclude-standard",
            ],
            check=True,
            stdout=subprocess.PIPE,
            stderr=subprocess.PIPE,
        )
    except (OSError, subprocess.CalledProcessError):
        return None

    paths: list[Path] = []
    for raw in result.stdout.split(b"\0"):
        if not raw:
            continue
        try:
            relative = Path(raw.decode("utf-8"))
        except UnicodeDecodeError:
            continue
        path = ROOT / relative
        if path.is_file() and not is_ignored(path):
            paths.append(path)
    return sorted(set(paths))


def project_files() -> list[Path]:
    """Return only real project files, never virtualenv/build/evidence contents."""
    git_files = git_project_files()
    if git_files is not None:
        return git_files

    return sorted(
        path
        for path in ROOT.rglob("*")
        if path.is_file() and not path.is_symlink() and not is_ignored(path)
    )


def check_python(paths: list[Path]) -> list[str]:
    errors: list[str] = []
    for path in paths:
        if path.suffix != ".py":
            continue
        try:
            ast.parse(path.read_text(encoding="utf-8"), filename=str(path))
        except (SyntaxError, UnicodeError) as exc:
            errors.append(f"Python parse failed: {path.relative_to(ROOT)}: {exc}")
    return errors


def check_forbidden_artifacts(paths: list[Path]) -> list[str]:
    errors: list[str] = []
    for path in paths:
        if path.suffix.lower() in FORBIDDEN_SUFFIXES:
            errors.append(f"Forbidden repository artifact: {path.relative_to(ROOT)}")
    return errors


def check_secrets(paths: list[Path]) -> list[str]:
    errors: list[str] = []
    binary_suffixes = {
        ".png",
        ".jpg",
        ".jpeg",
        ".gif",
        ".webp",
        ".svgz",
        ".zip",
        ".gz",
        ".pdf",
        ".ico",
        ".icns",
    }

    for path in paths:
        if path.suffix.lower() in binary_suffixes:
            continue
        try:
            text = path.read_text(encoding="utf-8")
        except (UnicodeDecodeError, OSError):
            continue
        for name, pattern in SECRET_PATTERNS.items():
            if pattern.search(text):
                errors.append(f"Possible {name}: {path.relative_to(ROOT)}")
    return errors


def check_plantuml(paths: list[Path]) -> list[str]:
    errors: list[str] = []
    for path in paths:
        if path.suffix != ".puml":
            continue
        text = path.read_text(encoding="utf-8").strip()
        if not text.startswith("@startuml") or not text.endswith("@enduml"):
            errors.append(f"Invalid PlantUML wrapper: {path.relative_to(ROOT)}")
    return errors


def check_markdown_links(paths: list[Path]) -> list[str]:
    errors: list[str] = []

    for path in paths:
        if path.suffix.lower() != ".md":
            continue

        try:
            text = path.read_text(encoding="utf-8")
        except (UnicodeDecodeError, OSError):
            continue

        # Markdown links and image links.
        candidates = re.findall(r"!?\[[^]]*]\(([^)]+)\)", text)
        for raw in candidates:
            target = raw.strip().split()[0].strip("<>")
            if not target or target.startswith(("#", "http://", "https://", "mailto:")):
                continue

            target = target.split("#", 1)[0]
            if not target:
                continue

            resolved = (path.parent / target).resolve()
            if not resolved.exists():
                errors.append(
                    f"Broken relative link in {path.relative_to(ROOT)}: {target}"
                )

        # HTML image references.
        for target in re.findall(r'<img[^>]+src=["\']([^"\']+)', text):
            if target.startswith(("http://", "https://", "data:")):
                continue
            if not (path.parent / target).resolve().exists():
                errors.append(
                    f"Broken HTML image in {path.relative_to(ROOT)}: {target}"
                )

    return errors


def main() -> int:
    paths = project_files()
    errors: list[str] = []

    errors += check_python(paths)
    errors += check_forbidden_artifacts(paths)
    errors += check_secrets(paths)
    errors += check_plantuml(paths)
    errors += check_markdown_links(paths)

    if errors:
        print("Quality checks failed:")
        for error in errors:
            print(f"  - {error}")
        return 1

    print(f"Quality checks passed for {len(paths)} project files.")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
