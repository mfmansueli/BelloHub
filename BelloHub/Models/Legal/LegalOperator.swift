//
//  LegalOperator.swift
//  BelloHub
//

/// Who runs Bello Hub, as the legal notices name it (`{{OPERATOR_NAME}}`, `{{OPERATOR_EMAIL}}`,
/// `{{OPERATOR_ADDRESS}}`). The source is `Config/Legal/operator.json`, which the web build reads as well
/// (`web/scripts/build-legal.ts`). The app keeps these three values in code instead of bundling the file because
/// `Config/` sits outside the synchronized app folder: bundling it would take a copy phase in `project.pbxproj` (build
/// settings live in xcconfig) or a second, synced copy of the file. `scripts/check-legal-status.py`, which
/// `scripts/test.sh` runs before every test run, fails as soon as the two differ, so the JSON stays the one place to
/// change them.
/// Owner's decision of 2026-11-25: the same operator as Cue Studio. The postal address is the owner's of 2026-11-27
/// (D105, superseding D84's "Italia"), which the German and Austrian legal notice (Impressum) needs in full.
enum LegalOperator {
    static let name = "Appolium Labs (Iago Xavier de Lima)"
    static let email = "appolium.labs@gmail.com"
    static let address = "Via Venasca 25, 10139 Torino (TO), Italia"
}
