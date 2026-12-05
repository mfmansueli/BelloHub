//
//  XCUIApplication+AccessibilityAudit.swift
//  BelloHubUITests
//

import XCTest

extension XCUIApplication {
    /// The accessibility audit every audited screen runs (accessibility-excellence.md section 4, parity items 2 and 9):
    /// Xcode's audit with every type but pixel contrast (`AuditIssueKind.audited`), then the label sweep, the reach
    /// check and the header check over a snapshot of the screen. What the system draws and the heuristics' known
    /// mistakes are left out (`AuditIssueFilter`); a suite adds its own in `options`. A finding fails the test unless
    /// `AccessibilityFindings` lists it for a screen slice.
    ///
    /// - Parameter taggedScreen: `"<locale>[ AX5] <screen>"`, as the walks write it (`AuditScreen`).
    @MainActor
    func auditAccessibility(
        _ taggedScreen: String, _ options: AuditOptions = AuditOptions(),
        file: StaticString = #filePath, line: UInt = #line
    ) throws {
        let screen = AuditScreen(taggedScreen)
        let geometry = AuditGeometry(app: self)
        var settled: AuditGeometry?
        var findings: [AuditFinding] = []
        try performAccessibilityAudit(for: AuditIssueKind.audited) { issue in
            let kind = AuditIssueKind(issue.auditType)
            let element = issue.element.map { AuditedElement(element: $0) }
            let detail = issue.detailedDescription
            // The short description says how much ("partially unsupported" or "unsupported"); the long one does not.
            var dismissed = AuditIssueFilter.dismissal(
                kind: kind, element: element, detail: "\(issue.compactDescription): \(detail)", screen: screen,
                geometry: geometry
            )
            // A page still gliding after a drag (bringIntoView) moves between the first look and the audit's: at AX5
            // the record's tabs were reported where the first look had not seen their grid ("consents", 2026-12-05).
            // A second look, taken once and only for a text-size finding, sees the page where the audit found it.
            if dismissed == nil, kind == .dynamicType || kind == .clipped {
                let fresh = settled ?? AuditGeometry(app: self)
                settled = fresh
                dismissed = AuditIssueFilter.dismissal(
                    kind: kind, element: element, detail: "\(issue.compactDescription): \(detail)", screen: screen,
                    geometry: fresh
                )
            }
            guard dismissed == nil else { return true }
            if let element, options.exceptions.ignores(kind, element) { return true }
            findings.append(AuditFinding(
                screen: screen, rule: .audit(kind), element: element, detail: "\(issue.compactDescription): \(detail)"
            ))
            return true // collected; keep auditing the rest of the screen
        }
        if options.sweeps {
            findings += try sweep(screen, geometry: geometry, options: options)
        }
        AuditReport.handle(findings, file: file, line: line)
    }

    /// The label sweep, the reach check and the header check over one snapshot of the screen.
    @MainActor
    private func sweep(
        _ screen: AuditScreen, geometry: AuditGeometry, options: AuditOptions
    ) throws -> [AuditFinding] {
        let elements = AuditSnapshot.elements(of: try snapshot())
        var findings: [AuditFinding] = []
        let onScreen = elements.filter { element in
            geometry.isFullyVisible(element.frame) && !geometry.isUnderKeyboard(element.frame)
                && !geometry.isPredictionBarCell(element)
        }
        for element in onScreen {
            for rule in LabelSweep.problems(of: element) {
                let shown = element.childTexts.joined(separator: " | ")
                let detail = rule == .labelInName ? "shows \(shown)" : element.label
                findings.append(AuditFinding(screen: screen, rule: .label(rule), element: element, detail: detail))
            }
            let size = options.reach(for: element)
            if LabelSweep.isOutOfReach(element, minimum: size.rawValue) {
                let box = element.frame
                let detail = "answers in \(Int(box.width)) x \(Int(box.height)) pt, under \(Int(size.rawValue))"
                findings.append(AuditFinding(screen: screen, rule: .reach(size), element: element, detail: detail))
            }
        }
        if AuditRun.isReportOnly {
            let headings = elements.filter(\.isHeader).map(\.label)
            let traits = LabelSweep.hasHeader(elements) == nil ? "no traits" : "\(headings.count) headings"
            print("A11Y-HEADINGS\t\(screen)\t\(traits)\t\(headings.joined(separator: " | "))")
        }
        // A part of a screen already audited ("home, lower half") has scrolled its heading away.
        if options.needsHeader, !screen.name.contains(","), LabelSweep.hasHeader(elements) == false {
            findings.append(
                AuditFinding(screen: screen, rule: .header, element: nil, detail: "no heading on the screen")
            )
        }
        return findings
    }

    /// The control answers in at least `minimum` on its shorter side, where the Simulator's hit-region audit does not
    /// look (a text button drawn smaller than its row; Cue Studio's `assertReach`). Call it on the main action of a
    /// screen after bringing it into view.
    @MainActor
    func assertReach(
        _ element: XCUIElement, _ name: String, minimum: ReachSize = .standard,
        file: StaticString = #filePath, line: UInt = #line
    ) {
        XCTAssertTrue(element.waitToExist(timeout: 5), "\(name) is not there", file: file, line: line)
        let frame = element.frame
        XCTAssertGreaterThanOrEqual(
            min(frame.width, frame.height), minimum.rawValue - 1, "\(name) answers in \(frame.size) only",
            file: file, line: line
        )
        XCTAssertTrue(element.isHittable, "\(name) cannot be tapped where it is", file: file, line: line)
    }
}
