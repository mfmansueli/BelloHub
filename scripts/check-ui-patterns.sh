#!/bin/zsh
# Fails when a layout-round fix is undone anywhere in the app; see check-ui-patterns.py for the rules (1-9; 8: every
# confirmation dialog through anchoredConfirmation, on the control that asks or the row a swipe acts on; 9: every sheet
# and full-screen cover through belloSheet / belloFullScreenCover, one surface edge to edge).
set -euo pipefail
exec python3 "$(cd "$(dirname "$0")" && pwd)/check-ui-patterns.py"
