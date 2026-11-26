#!/usr/bin/env bash
# Deploys the server to one Firebase project, always in the order that keeps older clients working (LP-02):
#   functions -> hosting -> rules (Firestore + Storage) -> indexes (with the TTL policies).
# A new page calls new functions (so functions go first); the rules and indexes come last because the deployed code
# never depends on them being newer. `lifecycle` (the Storage backstop, firebase/storage-lifecycle.json) is separate
# and needs gcloud.
#
# Usage: scripts/deploy-firebase.sh <dev|prod> <all|functions|hosting|rules|indexes|lifecycle>... [--dry-run] [--yes]
#   dev     the alias `dev` = bello-hub, the only project today (D43, D78).
#   prod    the alias `prod` in firebase/.firebaserc. While it is the placeholder (a demo- id, D78) the script refuses.
#           A prod deploy needs --yes and a clean tree, runs scripts/test-firebase.sh static first, and tags HEAD
#           `deploy/prod/<UTC time>` (local tag; push it yourself) so a rollback knows what was live.
#   --dry-run  prints every command and runs none (no build, no tag).
# Rollback: firebase/README.md, "Deploy and roll back".
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"

usage() {
    awk 'NR > 1 && /^#/ { sub(/^# ?/, ""); print; next } NR > 1 { exit }' "$0" >&2
    exit 2
}

env_name="${1:-}"
[[ "$env_name" == dev || "$env_name" == prod ]] || usage
shift

dry_run=0
confirmed=0
wanted=()
for argument in "$@"; do
    case "$argument" in
        --dry-run) dry_run=1 ;;
        --yes) confirmed=1 ;;
        all) wanted+=(functions hosting rules indexes) ;;
        functions | hosting | rules | indexes | lifecycle) wanted+=("$argument") ;;
        *) echo "error: unknown argument $argument" >&2; usage ;;
    esac
done
[[ ${#wanted[@]} -gt 0 ]] || usage

# The canonical order, whatever order the arguments came in.
steps=()
for step in functions hosting rules indexes lifecycle; do
    for item in "${wanted[@]}"; do
        if [[ "$item" == "$step" ]]; then steps+=("$step"); break; fi
    done
done

project="$(python3 -c 'import json, sys; print(json.load(open(sys.argv[1]))["projects"].get(sys.argv[2], ""))' \
    "$ROOT/firebase/.firebaserc" "$env_name")"
if [[ -z "$project" ]]; then
    echo "error: firebase/.firebaserc has no alias $env_name" >&2
    exit 1
fi
if [[ "$project" == demo-* ]]; then
    echo "error: the alias $env_name is the placeholder $project: there is no production project yet (D78)." >&2
    echo "       When the owner sends it, set the alias, firebase/functions/.env.prod and Config/App.xcconfig (LP-07)." >&2
    exit 1
fi
if [[ "$env_name" == dev && "$project" != bello-hub ]]; then
    echo "error: the alias dev must be bello-hub (D43), found $project" >&2
    exit 1
fi
if [[ "$env_name" == prod ]]; then
    if [[ "$project" == bello-hub ]]; then
        echo "error: the alias prod points at the dev project bello-hub; production is its own project (D78)" >&2
        exit 1
    fi
    if [[ ! "$project" =~ ^bello-?hub ]]; then
        # functions/src/http/callable.ts ALLOWED_ORIGINS accepts *.web.app and *.firebaseapp.com only for site ids that
        # start with bellohub or bello-hub; bellohub.app itself is always accepted.
        echo "warning: $project does not start with bellohub or bello-hub: its default *.web.app site fails the CORS list" >&2
    fi
    if [[ $confirmed -ne 1 ]]; then
        echo "error: a production deploy needs --yes" >&2
        exit 1
    fi
    if [[ -n "$(git -C "$ROOT" status --porcelain)" ]]; then
        echo "error: a production deploy needs a clean tree, so its tag is exactly what goes live" >&2
        exit 1
    fi
fi

run() {
    echo "+ $*"
    if [[ $dry_run -eq 0 ]]; then "$@"; fi
}

in_firebase() {
    (cd "$ROOT/firebase" && run "$@")
}

if [[ "$env_name" == prod ]]; then
    run "$ROOT/scripts/test-firebase.sh" static
    tag="deploy/prod/$(date -u +%Y%m%d-%H%M%S)"
    run git -C "$ROOT" tag -a "$tag" -m "Production deploy of ${steps[*]} to $project"
fi

deploy_hosting() {
    # hosting.public in firebase/firebase.json is ../web/dist, which the emulator accepts but a real deploy refuses
    # ("outside of project directory"): the build is copied into firebase/.hosting-public and a derived config points
    # there.
    (cd "$ROOT/web" && run npm ci --no-audit --no-fund && run npm run build)
    echo "+ copy web/dist to firebase/.hosting-public and write firebase/firebase.hosting-deploy.json"
    if [[ $dry_run -eq 0 ]]; then
        rm -rf "$ROOT/firebase/.hosting-public"
        cp -R "$ROOT/web/dist" "$ROOT/firebase/.hosting-public"
        python3 - "$ROOT/firebase" <<'PY'
import json, os, sys
folder = sys.argv[1]
config = json.load(open(os.path.join(folder, "firebase.json")))
config["hosting"]["public"] = ".hosting-public"
config["hosting"].pop("predeploy", None)
json.dump(config, open(os.path.join(folder, "firebase.hosting-deploy.json"), "w"), indent=2)
PY
    fi
    trap 'rm -f "$ROOT/firebase/firebase.hosting-deploy.json"' EXIT
    in_firebase firebase deploy --config firebase.hosting-deploy.json --project "$env_name" --only hosting
}

for step in "${steps[@]}"; do
    echo "== $step -> $project"
    case "$step" in
        functions) in_firebase firebase deploy --project "$env_name" --only functions ;;
        hosting) deploy_hosting ;;
        rules) in_firebase firebase deploy --project "$env_name" --only firestore:rules,storage ;;
        indexes) in_firebase firebase deploy --project "$env_name" --only firestore:indexes ;;
        lifecycle)
            if [[ $dry_run -eq 0 ]] && ! command -v gcloud > /dev/null; then
                echo "error: lifecycle needs gcloud (brew install --cask google-cloud-sdk, then gcloud auth login);" >&2
                echo "       or Cloud Console > Storage > $project.firebasestorage.app > Lifecycle: Delete, age 31, prefix inbox/" >&2
                exit 1
            fi
            run gcloud storage buckets update "gs://$project.firebasestorage.app" \
                --lifecycle-file="$ROOT/firebase/storage-lifecycle.json" --project "$project"
            ;;
    esac
done

if [[ "$env_name" == prod && $dry_run -eq 0 ]]; then
    echo "Tagged $tag. Push it with: git push origin $tag"
fi
if [[ $dry_run -eq 1 ]]; then
    echo "Dry run: nothing ran (${steps[*]} -> $project)"
else
    echo "Done: ${steps[*]} -> $project"
fi
