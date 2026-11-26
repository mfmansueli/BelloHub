//
//  AuditReport.swift
//  BelloHubUITests
//

import XCTest

/// Turns the findings of one screen into failures, or into lines of the findings report.
enum AuditReport {
    /// A new finding fails the test; a known or deferred one is printed (`A11Y-KNOWN`, `A11Y-DEFERRED`) so the run's
    /// log still lists it; with `TEST_RUNNER_AUDIT_REPORT=1` every one is an `A11Y-FINDING` line and nothing fails.
    @MainActor
    static func handle(_ findings: [AuditFinding], file: StaticString, line: UInt) {
        for finding in findings {
            let known = AccessibilityFindings.known(finding)
            if AuditRun.isReportOnly {
                print("A11Y-FINDING\t\(known?.id ?? "-")\t\(finding.reportLine)")
            } else if let known {
                print("A11Y-KNOWN\t\(known.id)\t\(finding.reportLine)")
            } else if let slice = AccessibilityFindings.deferredRules[finding.rule.description] {
                print("A11Y-DEFERRED\t\(slice)\t\(finding.reportLine)")
            } else {
                XCTFail(finding.message, file: file, line: line)
            }
        }
    }
}
