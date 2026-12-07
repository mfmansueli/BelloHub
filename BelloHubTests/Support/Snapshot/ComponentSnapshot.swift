//
//  ComponentSnapshot.swift
//  BelloHubTests
//

@testable import BelloHub
import SwiftUI
import Testing

/// The fast layout check of a card or a row (docs/13-TESTING-QUALITY.md, "Component snapshots"): each state of the
/// component is drawn with `ImageRenderer` in every cell of a sweep (localization x theme x text size x iPhone width,
/// `SnapshotSweep`) and held to `SnapshotLayoutCheck`: no text cut with an ellipsis, no word split by a line
/// break, no text over another, nothing past the width. Each problem is one test issue naming the cells it shows in
/// (worst first) and a PNG under `build/snapshots/<Component>/` with the texts boxed.
///
///     ComponentSnapshot("InlineNotice")
///         .state("warning") { context in
///             InlineNotice(style: .warning, title: Text(verbatim: context.string("health.error.load")))
///         }
///         .sweep()  // in an `async` test: `await ComponentSnapshot(…)…sweep()`
///
/// Whole screens with system bars and sheets stay with the UI tests' screenshots; this draws what a unit test can.
@MainActor
struct ComponentSnapshot {
    /// One way the component looks, built per cell with the cell's words.
    struct State {
        let name: String
        /// The host's margin on each side: the component is drawn at the screen's width minus twice this.
        let inset: CGFloat
        let make: @MainActor (SnapshotContext) -> AnyView
    }

    /// One problem, with every cell it showed in.
    struct Finding {
        let state: String
        let defect: SnapshotDefect
        var cells: [SnapshotConfiguration]
        var image: URL?
    }

    /// What a sweep found and what it cost.
    struct Report {
        let findings: [Finding]
        let drawings: Int
        let duration: Duration
    }

    /// A finding already reported to the owner of the component, recorded as a known issue until it is fixed.
    struct KnownIssue {
        /// Text the finding's message contains (a word, a quoted string).
        let match: String
        /// Who owns the fix and where it is tracked.
        let reason: String
    }

    /// The cell where every component must draw words: English, the default size, a 402 pt iPhone.
    static let canary = SnapshotConfiguration(localization: .en, theme: .light, typeSize: .large, screenWidth: 402)

    /// At most this many finding images per component: the first ones say enough, and the disk stays small.
    static let maxImages = 24

    let component: String
    private(set) var states: [State] = []
    private(set) var knownIssues: [KnownIssue] = []

    init(_ component: String) {
        self.component = component
    }

    /// Adds a state drawn by `make` in each cell.
    func state<Content: View>(
        _ name: String, inset: CGFloat = Spacing.gutter,
        @ViewBuilder _ make: @escaping @MainActor (SnapshotContext) -> Content
    ) -> ComponentSnapshot {
        var copy = self
        copy.states.append(State(name: name, inset: inset) { AnyView(make($0)) })
        return copy
    }

    /// Records findings whose message contains `match` as known issues (`withKnownIssue`), so a defect reported to
    /// another owner keeps its image and its message without failing the run; every other finding still fails it.
    func knownIssue(_ match: String, because reason: String) -> ComponentSnapshot {
        var copy = self
        copy.knownIssues.append(KnownIssue(match: match, reason: reason))
        return copy
    }

    /// Draws every state in every cell (`SnapshotSweep.current`: the everyday sweep, or every cell with
    /// `BELLO_SNAPSHOT_SWEEP=full`) and records one issue per problem found. One sweep draws at a time
    /// (`SnapshotTurn`), and it lets the main actor go after every drawing, so the tests running beside it wait at
    /// most one drawing for each of their steps.
    @discardableResult
    func sweep(
        _ configurations: [SnapshotConfiguration] = SnapshotSweep.current,
        sourceLocation: SourceLocation = #_sourceLocation
    ) async -> Report {
        await SnapshotTurn.take()
        defer { SnapshotTurn.give() }
        let clock = ContinuousClock()
        let start = clock.now
        FontRegistry.registerAll()
        SnapshotImages.reset(component)
        var findings: [String: Finding] = [:]
        var order: [String] = []
        var drawings = 0
        requireText(in: Self.canary, sourceLocation: sourceLocation)
        for configuration in configurations {
            let context = SnapshotContext(configuration: configuration)
            for state in states {
                let view = state.make(context)
                let (defects, cost) = check(view, state: state, in: configuration)
                drawings += cost
                for defect in defects {
                    let key = "\(state.name)|\(defect.key)"
                    if let seen = findings[key] {
                        // Two words cut in one text are one problem in that cell.
                        if seen.cells.last != configuration { findings[key]?.cells.append(configuration) }
                        continue
                    }
                    order.append(key)
                    let image = order.count <= Self.maxImages
                        ? writeImage(view, state: state, defect: defect, in: configuration, number: order.count)
                        : nil
                    findings[key] = Finding(state: state.name, defect: defect, cells: [configuration], image: image)
                }
                await Task.yield()
            }
        }
        let report = Report(
            findings: order.compactMap { findings[$0] }, drawings: drawings, duration: clock.now - start
        )
        if SnapshotSweep.writesSheets { writeSheet() }
        record(report, of: configurations.count, sourceLocation: sourceLocation)
        return report
    }

    // MARK: - Checking

    /// A state whose words `ImageRenderer` cannot see or draw (a UIKit-backed control such as a segmented picker
    /// or a menu) would pass every cell while checking nothing, so each state must draw at least one of its texts.
    /// Hidden copies (`WordFitLayout`'s measured words) are fine beside a drawn text.
    private func requireText(in configuration: SnapshotConfiguration, sourceLocation: SourceLocation) {
        for state in states {
            let view = state.make(SnapshotContext(configuration: configuration))
            let drawn = SnapshotRenderer.capture(view, in: configuration, inset: state.inset, drawsImage: true)
            let bare = SnapshotRenderer.capture(
                view, in: configuration, inset: state.inset, drawsImage: true, hidesText: true
            )
            let invisible = SnapshotRenderer.invisibleTexts(in: drawn, bare: bare)
            if invisible.count == drawn.texts.count {
                let names = drawn.texts.map(\.name)
                let what = names.isEmpty ? "no text" : names.joined(separator: ", ") + " not drawn"
                let message = "\(component) · \(state.name): \(what) in \(configuration); the harness checks nothing "
                    + "it cannot draw (docs/13-TESTING-QUALITY.md, \"Component snapshots\")"
                Issue.record(Comment(rawValue: message), sourceLocation: sourceLocation)
            }
        }
    }

    /// The problems of one drawing. A drawing with problems is drawn once more without its texts, so a hidden copy
    /// (which publishes a layout like any text) is set aside before anything is reported.
    private func check(
        _ view: AnyView, state: State, in configuration: SnapshotConfiguration
    ) -> (defects: [SnapshotDefect], drawings: Int) {
        let layout = SnapshotRenderer.capture(view, in: configuration, inset: state.inset)
        let defects = SnapshotLayoutCheck.defects(
            texts: layout.texts, contentSize: layout.contentSize, width: layout.width
        )
        guard !defects.isEmpty else { return (defects, 1) }
        let drawn = SnapshotRenderer.capture(view, in: configuration, inset: state.inset, drawsImage: true)
        let bare = SnapshotRenderer.capture(
            view, in: configuration, inset: state.inset, drawsImage: true, hidesText: true
        )
        let invisible = SnapshotRenderer.invisibleTexts(in: drawn, bare: bare)
        guard !invisible.isEmpty else { return (defects, 3) }
        let visible = drawn.texts.filter { !invisible.contains($0.index) }
        return (SnapshotLayoutCheck.defects(texts: visible, contentSize: drawn.contentSize, width: drawn.width), 3)
    }

    private func writeImage(
        _ view: AnyView, state: State, defect: SnapshotDefect, in configuration: SnapshotConfiguration, number: Int
    ) -> URL? {
        let capture = SnapshotRenderer.capture(view, in: configuration, inset: state.inset, drawsImage: true, scale: 2)
        let prefix = String(format: "%02d", number)
        let name = "\(prefix)-\(slug(state.name))-\(defect.kind.tag)-\(configuration.fileStem).png"
        return SnapshotImages.writeFinding(
            capture, rects: defect.rects, to: SnapshotImages.directory(component).appending(path: name)
        )
    }

    /// One sheet with every state in the review cells (`SnapshotSweep.review`), for a person to look at.
    private func writeSheet() {
        var cells: [(label: String, image: CGImage)] = []
        for state in states {
            for configuration in SnapshotSweep.review {
                let view = state.make(SnapshotContext(configuration: configuration))
                let capture = SnapshotRenderer.capture(view, in: configuration, inset: state.inset, drawsImage: true)
                if let image = capture.image { cells.append(("\(state.name) · \(configuration)", image)) }
            }
        }
        let url = SnapshotImages.directory(component).appending(path: "sheet-\(component).png")
        _ = SnapshotImages.writeSheet(cells, columns: 3, to: url)
    }

    // MARK: - Reporting

    private func record(_ report: Report, of cellCount: Int, sourceLocation: SourceLocation) {
        let seconds = Double(report.duration.components.seconds)
            + Double(report.duration.components.attoseconds) / 1e18
        print(
            "Snapshot \(component): \(states.count) states x \(cellCount) cells, \(report.drawings) drawings in "
                + String(format: "%.2f s", seconds) + ", \(report.findings.count) findings"
        )
        for finding in report.findings {
            let first = finding.cells.prefix(3).map(\.description).joined(separator: "; ")
            let more = finding.cells.count > 3 ? " and \(finding.cells.count - 3) more" : ""
            let image = finding.image.map { " Image: \($0.path(percentEncoded: false))" } ?? ""
            let message = "\(component) · \(finding.state): \(finding.defect.message), in \(finding.cells.count) of "
                + "\(cellCount) cells: \(first)\(more).\(image)"
            if let known = knownIssues.first(where: { message.contains($0.match) }) {
                withKnownIssue(Comment(rawValue: known.reason)) {
                    Issue.record(Comment(rawValue: message), sourceLocation: sourceLocation)
                }
            } else {
                Issue.record(Comment(rawValue: message), sourceLocation: sourceLocation)
            }
        }
    }

    private func slug(_ name: String) -> String {
        name.map { $0.isLetter || $0.isNumber ? $0 : "-" }.reduce(into: "") { $0.append($1) }
    }
}
