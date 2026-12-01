#!/usr/bin/env bash
# Usage: scripts/check-form-templates.sh
# Checks her own forms' profession templates (D122): structure and the fourteen words files; fails on any gap.
set -euo pipefail
exec python3 "$(cd "$(dirname "$0")" && pwd)/check-form-templates.py" "$@"
