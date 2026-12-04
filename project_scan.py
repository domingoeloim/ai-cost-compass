#!/usr/bin/env python3
"""Read shallow project metadata and installed skill names; never reads source files."""
import json
import os
import pathlib
import shutil
import sys

HOME = pathlib.Path.home()
PROJECTS = pathlib.Path(os.environ.get("AI_COST_COMPASS_PROJECTS", HOME / "Projects")).expanduser()
SKILL_ROOTS = [
    HOME / ".agents/skills", HOME / ".claude/skills", HOME / ".config/opencode/skills",
    HOME / ".hermes/skills", HOME / ".codex/skills", HOME / ".local/share/skills",
]
MARKERS = {
    "TypeScript / JavaScript": {"package.json", "tsconfig.json", "bun.lock", "bun.lockb", "pnpm-lock.yaml"},
    "Python": {"pyproject.toml", "requirements.txt", "setup.py", "Pipfile"},
    "Rust": {"Cargo.toml"}, "Go": {"go.mod"},
    "Flutter / Dart": {"pubspec.yaml"}, "Android": {"settings.gradle", "settings.gradle.kts"},
}

def stack_for(names):
    found = [label for label, markers in MARKERS.items() if markers.intersection(names)]
    if {"manifest.json", "Panel.qml"}.issubset(names):
        found.insert(0, "Omarchy / QML")
    return found or ["À identifier"]

def project_list():
    try:
        entries = sorted((p for p in PROJECTS.iterdir() if p.is_dir() and not p.name.startswith(".")),
                         key=lambda p: p.name.casefold())
    except OSError:
        return []
    out = []
    for path in entries[:120]:
        try:
            names = set()
            for directory, subdirs, files in os.walk(path):
                depth = len(pathlib.Path(directory).relative_to(path).parts)
                subdirs[:] = [name for name in subdirs if not name.startswith(".") and name not in {
                    "node_modules", "vendor", ".venv", "venv", "build", "dist", "target"
                }] if depth < 2 else []
                names.update(files)
            out.append({"name": path.name, "path": str(path), "stack": stack_for(names),
                        "git": (path / ".git").exists(), "hasInstructions": "AGENTS.md" in names,
                        "modified": int(path.stat().st_mtime)})
        except OSError:
            continue
    return sorted(out, key=lambda p: (-p["modified"], p["name"].casefold()))

def installed_skills():
    skills = set()
    for root in SKILL_ROOTS:
        if not root.is_dir():
            continue
        for directory, subdirs, files in os.walk(root):
            depth = len(pathlib.Path(directory).relative_to(root).parts)
            subdirs[:] = [name for name in subdirs if not name.startswith(".")] if depth < 3 else []
            if "SKILL.md" in files:
                skills.add(pathlib.Path(directory).name)
    return sorted(skills)

def main():
    print(json.dumps({"projectsRoot": str(PROJECTS), "projects": project_list(),
                      "skills": installed_skills(), "agents": {
                          "hermes": bool(shutil.which("hermes") or (HOME / ".local/bin/hermes").exists()),
                          "opencode": bool(shutil.which("opencode") or (HOME / ".opencode/bin/opencode").exists())
                      }}, ensure_ascii=False))

if __name__ == "__main__":
    main()
