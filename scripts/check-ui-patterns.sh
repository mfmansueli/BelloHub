#!/bin/zsh
# Fails when a layout-round fix is undone anywhere in the app; see check-ui-patterns.py for the rules (1-8; 8: every
# confirmation dialog through anchoredConfirmation, on the control that asks or the row a swipe acts on).
set -euo pipefail
exec python3 "$(cd "$(dirname "$0")" && pwd)/check-ui-patterns.py"
