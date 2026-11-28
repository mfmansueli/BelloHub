#!/bin/zsh
# Fails when a layout-round fix is undone anywhere in the app; see check-ui-patterns.py for the rules.
set -euo pipefail
exec python3 "$(cd "$(dirname "$0")" && pwd)/check-ui-patterns.py"
