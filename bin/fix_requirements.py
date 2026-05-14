#!/usr/bin/env python3
"""Fix version pins in requirements.txt based on currently installed packages."""

import re
import subprocess
import sys
from pathlib import Path


def get_pip_list() -> dict[str, str]:
    """Return {package_name_lower: version} from pip list --format=columns."""
    result = subprocess.run(
        ["pip", "list", "--format=columns"],
        capture_output=True,
        text=True,
    )
    packages: dict[str, str] = {}
    for line in result.stdout.splitlines():
        parts = line.split()
        if len(parts) >= 2:
            packages[parts[0].lower()] = parts[1]
    return packages


def parse_requirements(path: Path) -> list[tuple[str, str | None, int]]:
    """Return [(original_line, normalized_name, version_spec, line_no), ...]."""
    entries: list[tuple[str, str | None, str, int]] = []
    text = path.read_text()
    for idx, line in enumerate(text.splitlines(), start=1):
        stripped = line.strip()
        if not stripped or stripped.startswith("#") or stripped.startswith("-"):
            continue
        # Match package name and optional version specifier
        m = re.match(r"^([A-Za-z0-9_][A-Za-z0-9._-]*)(.*)", stripped)
        if not m:
            continue
        name = m.group(1)
        version_spec = m.group(2).strip()
        entries.append((stripped, name.lower(), version_spec, idx))
    return entries


def main():
    req_path = Path("requirements.txt")
    if len(sys.argv) == 2:
        req_path = Path(sys.argv[1])
    elif len(sys.argv) > 2:
        print(f"Usage: {sys.argv[0]} [requirements_file]")
        sys.exit(1)
    else:
        print(f"Usage: {sys.argv[0]} [requirements_file]")
        sys.exit(1)

    if not req_path.exists():
        print(f"Error: {req_path} not found")
        sys.exit(1)

    pip_pkgs = get_pip_list()
    entries = parse_requirements(req_path)

    changes: list[str] = []
    warnings: list[str] = []

    for original, name_lower, version_spec, line_no in entries:
        installed = pip_pkgs.get(name_lower)

        if not installed:
            warnings.append(f"  Line {line_no}: {original!r} — NOT INSTALLED")
            continue

        if not version_spec:
            # No version pin — add one
            changes.append(f"  Line {line_no}: {original!r} -> {original}{installed}")
        elif installed not in version_spec:
            # Version mismatch
            warnings.append(
                f"  Line {line_no}: {original!r} — installed={installed}"
            )

    if changes:
        print("=== Adding version pins ===")
        for c in changes:
            print(c)

    if warnings:
        print()
        print("=== Warnings ===")
        for w in warnings:
            print(w)

    if not changes and not warnings:
        print("All packages are pinned and match installed versions.")

    if changes:
        print()
        # Apply changes to file
        lines = req_path.read_text().splitlines()
        for change in changes:
            line_no = int(re.search(r"Line (\d+):", change).group(1))
            new_line = lines[line_no - 1]
            m = re.match(r"^([A-Za-z0-9_][A-Za-z0-9._-]*)(.*)", new_line.strip())
            if m:
                lines[line_no - 1] = m.group(1) + "==" + pip_pkgs[m.group(1).lower()]
        req_path.write_text("\n".join(lines) + "\n")
        print(f"Updated {req_path}")


if __name__ == "__main__":
    main()
