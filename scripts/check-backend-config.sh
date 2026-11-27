#!/usr/bin/env bash
# Checks the backend of the app (LP-01, D106) without running xcodebuild: for Debug and Release it resolves
# BELLO_FIREBASE_PROJECT_ID, BELLO_FIREBASE_OPTIONS_FILE and BELLO_FUNCTIONS_BASE_URL from Config/App.xcconfig and fails if
#   - any of them is empty or names a project the app must never use (a demo- emulator id, the unused bello-hub-c6f5b),
#   - Debug and Release name different projects (D106: bello-hub is the one project, production included),
#   - the options file BelloHub/SupportFiles/<name>.plist is missing, names another project or another bundle id,
#   - the functions address does not belong to the same project.
# Run by scripts/check-project-settings.sh (check-warnings.sh) and scripts/test.sh. Usage: scripts/check-backend-config.sh
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"

python3 - "$ROOT" <<'PY'
import os
import plistlib
import re
import sys

root = sys.argv[1]
# D106: one project. A demo- id only exists on the emulators; bello-hub-c6f5b is an empty project that is never used.
FORBIDDEN = ("demo-", "bello-hub-c6f5b")
ASSIGNMENT = re.compile(r"^\s*([A-Za-z0-9_]+)(\[config=([A-Za-z0-9_]+)\])?\s*=\s*(.*?)\s*$")


def settings(path):
    """[(name, configuration or None, value)] in file order; `//` starts a comment (URLs write the scheme as `:/$()/`)."""
    found = []
    with open(path, encoding="utf-8") as handle:
        for line in handle:
            line = line.split("//", 1)[0]
            match = ASSIGNMENT.match(line)
            if match:
                found.append((match.group(1), match.group(3), match.group(4)))
    return found


def resolve(table, configuration):
    values = {}
    for name, condition, value in table:
        if condition is None or condition == configuration:
            values[name] = value

    def expand(value, depth=0):
        if depth > 10:
            sys.exit(f"error: Config/*.xcconfig: a setting refers to itself ({value})")
        return re.sub(r"\$\(([A-Za-z0-9_]*)\)", lambda m: expand(values.get(m.group(1), ""), depth + 1), value)

    return {name: expand(value) for name, value in values.items()}


table = settings(os.path.join(root, "Config", "Project.xcconfig")) + settings(os.path.join(root, "Config", "App.xcconfig"))
errors = []
projects = {}
for configuration in ("Debug", "Release"):
    values = resolve(table, configuration)
    project = values.get("BELLO_FIREBASE_PROJECT_ID", "")
    options = values.get("BELLO_FIREBASE_OPTIONS_FILE", "")
    functions = values.get("BELLO_FUNCTIONS_BASE_URL", "")
    bundle = values.get("PRODUCT_BUNDLE_IDENTIFIER", "")
    for name, value in (("BELLO_FIREBASE_PROJECT_ID", project), ("BELLO_FIREBASE_OPTIONS_FILE", options),
                        ("BELLO_FUNCTIONS_BASE_URL", functions)):
        if not value:
            errors.append(f"{configuration}: {name} is empty")
        elif any(forbidden in value for forbidden in FORBIDDEN):
            errors.append(f"{configuration}: {name} is {value}, a project the app never uses (D106)")
    projects[configuration] = project
    if functions and project and functions != f"https://europe-west1-{project}.cloudfunctions.net":
        errors.append(f"{configuration}: BELLO_FUNCTIONS_BASE_URL {functions} is not the functions of {project}")
    plist_path = os.path.join(root, "BelloHub", "SupportFiles", f"{options}.plist")
    if options:
        if not os.path.isfile(plist_path):
            errors.append(f"{configuration}: BelloHub/SupportFiles/{options}.plist does not exist")
        else:
            with open(plist_path, "rb") as handle:
                plist = plistlib.load(handle)
            if plist.get("PROJECT_ID") != project:
                errors.append(f"{configuration}: {options}.plist is for {plist.get('PROJECT_ID')}, not {project}")
            if plist.get("BUNDLE_ID") != bundle:
                errors.append(f"{configuration}: {options}.plist is for bundle {plist.get('BUNDLE_ID')}, not {bundle}")
    print(f"{configuration}: Firebase project {project or '?'} ({options or '?'}.plist)")

stray = os.path.join(root, "BelloHub", "SupportFiles", "GoogleService-Info.plist")
if os.path.exists(stray):
    errors.append("BelloHub/SupportFiles/GoogleService-Info.plist exists: name it per project (GoogleService-Info-<Project>.plist)")

if projects.get("Debug") != projects.get("Release"):
    errors.append(f"Debug uses {projects.get('Debug')} and Release {projects.get('Release')}: one project, bello-hub (D106)")

if errors:
    print("error: the per-configuration backend is not consistent:", file=sys.stderr)
    for error in errors:
        print(f"    {error}", file=sys.stderr)
    sys.exit(1)
print("backend configuration is consistent")
PY
