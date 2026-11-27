//
//  AuditRun.swift
//  BelloHubUITests
//

import Foundation

/// The localizations every accessibility audit walks, and the tag that starts each screen name of a report
/// (`"pt-BR AX5 home, lower half"`). Every audit suite reads its localizations here, so one environment variable
/// narrows all of them and no suite can quietly leave a language out again (wave 5 AX-A: the Account, time-zone and
/// S12 audits had never run in German or Hindi).
enum AuditRun {
    /// English and Brazil (D65), the longest words (German), right to left (Arabic) and Devanagari (Hindi).
    static let standardLocales = ["en", "pt-BR", "de", "ar", "hi"]

    /// `TEST_RUNNER_AUDIT_LOCALES=en,ar scripts/test.sh only ...` narrows every audit suite while iterating.
    static var locales: [String] {
        ProcessInfo.processInfo.environment["AUDIT_LOCALES"]?.split(separator: ",").map(String.init)
            ?? standardLocales
    }

    /// The tag a walk puts in front of every screen name: `"de"`, `"de AX5"`.
    static func tag(locale: String, largestText: Bool) -> String {
        "\(locale)\(largestText ? " AX5" : "")"
    }

    /// `TEST_RUNNER_AUDIT_REPORT=1`: nothing fails; every finding, known or new, is printed as one `A11Y-FINDING`
    /// line (tab-separated) for the findings list of the screen slices (docs/plans/accessibility-findings.md).
    static var isReportOnly: Bool {
        ProcessInfo.processInfo.environment["AUDIT_REPORT"] == "1"
    }
}
