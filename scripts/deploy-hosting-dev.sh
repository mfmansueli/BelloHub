#!/usr/bin/env bash
# Builds the web app and deploys it to Firebase Hosting of bello-hub, the one project, production included (D106). Kept
# for the notes and runbooks that name it; the work is done by scripts/deploy-firebase.sh hosting (which needs --yes and a
# clean tree, and tags the deploy). Usage: scripts/deploy-hosting-dev.sh [--dry-run] [--yes]
set -euo pipefail
exec "$(cd "$(dirname "$0")" && pwd)/deploy-firebase.sh" hosting "$@"
