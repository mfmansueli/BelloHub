#!/usr/bin/env bash
# Rebuilds the synthetic fixtures of the form-import corpus (docs/plans/form-import-fidelity-2026-12.md) into
# BelloHubTests/Resources/FormImport/. macOS only. The golden files beside them are written by hand and never generated.
set -euo pipefail
HERE="$(cd "$(dirname "$0")" && pwd)"
ROOT="$(cd "$HERE/../.." && pwd)"
OUT="$ROOT/BelloHubTests/Resources/FormImport"
TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT
swiftc -O "$HERE/generate.swift" -o "$TMP/genform"
for name in intake-flat-en two-columns-en yesno-table-pt grid-es scales-pt diagram-en office-use-en continued-en arabic messy-pt; do
    "$TMP/genform" "$HERE/specs/$name.json" "$OUT/$name.pdf"
done
"$TMP/genform" "$HERE/specs/consent-signature.json" "$OUT/consent-signature.pdf" --fillable
# The photographed page: the first page drawn as a picture, turned a little, saved as a JPEG like a phone photo.
"$TMP/genform" "$HERE/specs/scan-es.json" "$TMP/scan-es.pdf" --image "$TMP/scan-es.png"
sips --rotate 1.2 -s format jpeg -s formatOptions 70 "$TMP/scan-es.png" --out "$OUT/scan-es.jpg" > /dev/null
# The Word document: written as HTML, converted by macOS's textutil.
textutil -convert docx "$HERE/specs/word-it.html" -output "$OUT/word-it.docx"
# The owner's anamnesis (fillable) is never kept as it came: ACNE_SOURCE=<its path> clears every typed value and the
# document's metadata, and draws the scanned copy (pages as pictures only) for the OCR path.
if [[ -n "${ACNE_SOURCE:-}" ]]; then
    swift "$HERE/clean-acne.swift" "$ACNE_SOURCE" "$OUT/acne-fillable.pdf" "$OUT/acne-scanned.pdf"
fi
