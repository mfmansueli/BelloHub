#!/usr/bin/env bash
# Usage: scripts/prototype.sh [all|app [test...]|web|build|test|check]   (default: all)
#   all    capture the app and the client's web pages, then build the clickable page (build/prototype/player/index.html)
#   app    capture the app only, then build; names of PrototypeShotsUITests tests narrow it: scripts/prototype.sh app testHome
#   web    capture the client's web pages only, then build (needs web/node_modules: npm ci in web/)
#   build  build the page from the pictures already there
#   test   build the page, then in a browser tap every area of every picture, scroll every screen to its end, with and
#          without the proposals that wait for the owner, if any (needs web/node_modules)
#   check  check the catalog only
#
# The standard prototype: one phone that answers to taps, with every screen of design/prototype/app/catalog.json (its
# code, its real picture, what each part opens), the app's motion and the proposals in the place of the screen they
# change. A screen that scrolls is saved to its end and joined in one long picture. A screen with no picture yet says
# so. The raw pictures of a run go to build/prototype/ (not committed); the small ones the page uses go to
# design/prototype/app/captures/.
source "$(dirname "$0")/lib.sh"

HERE="$ROOT/design/prototype/app"
RAW="$ROOT/build/prototype"
CLASS="BelloHubUITests/PrototypeShotsUITests"

usage() {
    sed -n '2,9p' "$0" >&2
    exit 2
}

# The app's walk keeps going past a step it cannot reach, so its pictures are taken in even when the run is red; a run
# that made no picture at all stops here.
capture_app() {
    local ids=()
    local names=()
    local name
    local flags=()
    for name in "$@"; do
        if [[ "$name" == -* ]]; then flags+=("$name"); else names+=("$name"); fi
    done
    if [[ ${#names[@]} -eq 0 ]]; then
        while read -r name; do names+=("$name"); done < <(sed -nE 's/^    func (test[A-Za-z]+)\(\).*/\1/p' "$ROOT/BelloHubUITests/PrototypeShotsUITests.swift")
    fi
    # Two simulators: every other walk goes to the second class (see PrototypeShotsSecondUITests).
    if [[ ${#names[@]} -gt 1 ]]; then flags+=(--parallel 2); fi
    local second=0
    for name in "${names[@]}"; do
        if [[ $second -eq 1 ]]; then ids+=("${CLASS/PrototypeShotsUITests/PrototypeShotsSecondUITests}/$name"); else ids+=("$CLASS/$name"); fi
        second=$((1 - second))
    done
    rm -rf "$RAW/app"
    mkdir -p "$RAW/app"
    TEST_RUNNER_PROTOTYPE_DIR="$RAW/app" "$ROOT/scripts/test.sh" only "${ids[@]}" ${flags[@]+"${flags[@]}"} || echo "warning: the capture run was not clean"
    if ! compgen -G "$RAW/app/*.png" > /dev/null; then
        echo "error: the run saved no picture" >&2
        exit 1
    fi
    if compgen -G "$RAW/app/missed-*.txt" > /dev/null; then
        echo "Steps the walk could not reach:"
        cat "$RAW"/app/missed-*.txt
    fi
    mkdir -p "$RAW/trees"
    cp "$RAW"/app/*.png "$RAW"/app/*.tree.json "$RAW"/app/links-*.json "$RAW/trees/"
    for name in "$RAW"/app/*.tree.json; do
        name="long/$(basename "$name" .tree.json)"
        rm -rf "$RAW/trees/$name"
        if [[ -d "$RAW/app/$name" ]]; then mkdir -p "$RAW/trees/long" && cp -R "$RAW/app/$name" "$RAW/trees/long/"; fi
    done
    python3 "$HERE/build.py" --import "$RAW/app"
}

# The page and its packs of pictures are built, never committed: everything they are made of is.
build_page() {
    python3 "$HERE/build.py"
    python3 "$HERE/player.py" --out "$RAW/player"
}

# Playwright starts the mock API and stops it at the end.
capture_web() {
    if [[ ! -x "$ROOT/web/node_modules/.bin/playwright" ]]; then
        echo "error: run npm ci in web/ first" >&2
        exit 1
    fi
    rm -rf "$RAW/web"
    mkdir -p "$RAW/web"
    cd "$ROOT/web"
    npm run --silent build:e2e > "$LOG_DIR/prototype-web-build.log" 2>&1 || { tail -20 "$LOG_DIR/prototype-web-build.log" >&2; exit 1; }
    PROTOTYPE_DIR="$RAW/web" npx playwright test -c "$HERE/web/playwright.config.mts" || echo "warning: the web capture was not clean"
    cd "$ROOT"
    python3 "$HERE/build.py" --import "$RAW/web"
}

mode="${1:-all}"
[[ $# -gt 0 ]] && shift
case "$mode" in
    all)
        capture_web
        capture_app
        build_page
        ;;
    app)
        capture_app "$@"
        build_page
        ;;
    web)
        capture_web
        build_page
        ;;
    build) build_page ;;
    test)
        build_page
        node "$HERE/hits.cjs" "$RAW/player"
        node "$HERE/scrolls.cjs" "$RAW/player"
        ;;
    check) python3 "$HERE/build.py" --check ;;
    *) usage ;;
esac
