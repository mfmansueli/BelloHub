#!/usr/bin/env bash
# Builds the web app and deploys it to Firebase Hosting of the dev project (bello-hub, D43). Kept for the notes and
# runbooks that name it; the work is done by scripts/deploy-firebase.sh (which also deploys functions, rules and
# indexes in the right order). Usage: scripts/deploy-hosting-dev.sh [--dry-run]
set -euo pipefail
exec "$(cd "$(dirname "$0")" && pwd)/deploy-firebase.sh" dev hosting "$@"
