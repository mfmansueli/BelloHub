//
//  LabelValueLayoutTests.swift
//  BelloHubTests
//

@testable import BelloHub
import SwiftUI
import Synchronization
import Testing

/// ROW-1 (D110): a label and its value share a line only while both fit on it whole; otherwise the value goes under
/// the label at the same edge and the row grows. The owner's case: Language and region, "Fuso horário do negócio"
/// beside "Horário Padrão da Europa Central", where both wrapped and the card cut the label's second line.
@MainActor
@Suite("LabelValueLayout")
struct LabelValueLayoutTests {
    /// A settings card row on a 375 pt iPhone: the screen's gutters, the row's padding and the menu chevron.
    private let width: CGFloat = 375 - 2 * Spacing.gutter - 2 * Spacing.md - Spacing.row - 16

    private func makeRow(label: String, value: String, probe: LayoutProbe) -> some View {
        LabelValueLayout {
            Text(verbatim: label).font(Typography.bodyStrong).probe("label", in: probe)
            Text(verbatim: value).font(Typography.body).multilineTextAlignment(.leading).probe("value", in: probe)
        }
        .probe("row", in: probe)
    }

    /// Where the label, the value and the whole row end up.
    private struct Laid {
        let label: CGRect
        let value: CGRect
        let row: CGRect
    }

    private func layOut(label: String, value: String, direction: LayoutDirection = .leftToRight) throws -> Laid {
        let probe = LayoutProbe()
        probe.render(makeRow(label: label, value: value, probe: probe).environment(\.layoutDirection, direction),
                     width: width)
        return Laid(
            label: try #require(probe.frames["label"]), value: try #require(probe.frames["value"]),
            row: try #require(probe.frames["row"])
        )
    }

    @Test("The rule: side by side only while both one-line widths and the gap fit")
    func rule() {
        #expect(LabelValueLayout.fitsSideBySide(label: 100, value: 80, spacing: 12, width: 200))
        #expect(!LabelValueLayout.fitsSideBySide(label: 100, value: 89, spacing: 12, width: 200))
        #expect(!LabelValueLayout.fitsSideBySide(label: 100.2, value: 88, spacing: 12, width: 200))
        #expect(LabelValueLayout.fitsSideBySide(label: 500, value: 500, spacing: 12, width: nil))
        #expect(LabelValueLayout.fitsSideBySide(label: 90, value: 400, spacing: 12, width: 200, labelColumn: 96))
        #expect(!LabelValueLayout.fitsSideBySide(label: 97, value: 10, spacing: 12, width: 200, labelColumn: 96))
    }

    @Test("Short label and value share one line, the value at the trailing edge")
    func sideBySide() throws {
        let laid = try layOut(label: "Time zone", value: "CET")
        #expect(abs(laid.label.midY - laid.value.midY) < 1)
        #expect(abs(laid.value.maxX - laid.row.maxX) < 0.5)
        #expect(abs(laid.row.height - max(laid.label.height, laid.value.height)) < 0.5)
    }

    @Test("Portuguese: a medium label beside a short value stays on one line, never split in half")
    func mediumLabelShortValue() throws {
        // The owner's screenshot: "Região do negócio" wrapped beside "Itália" when the row gave each half.
        let laid = try layOut(label: "Região do negócio", value: "Itália")
        let line = LayoutProbe.lineSize("Região do negócio", font: Typography.bodyStrong)
        #expect(abs(laid.label.height - line.height) < 1, "the label keeps its one line")
        #expect(abs(laid.label.midY - laid.value.midY) < 1, "the value beside it")
        #expect(abs(laid.value.maxX - laid.row.maxX) < 0.5)
    }

    @Test("Portuguese: the time zone goes under its label, both whole, and the row holds both")
    func stacksPortuguese() throws {
        let label = "Fuso horário do negócio"
        let laid = try layOut(label: label, value: "Horário Padrão da Europa Central")
        let line = LayoutProbe.lineSize(label, font: Typography.bodyStrong)
        #expect(laid.value.minY >= laid.label.maxY, "the value is under the label")
        #expect(abs(laid.value.minX - laid.label.minX) < 0.5, "at the same edge")
        #expect(abs(laid.label.height - line.height) < 1, "the label keeps its one line")
        #expect(laid.row.maxY >= laid.value.maxY - 0.5, "nothing hangs out of the row, so nothing can be cut")
        #expect(laid.row.height >= laid.label.height + laid.value.height)
    }

    @Test("Arabic: stacked at the right edge")
    func stacksRightToLeft() throws {
        let laid = try layOut(
            label: "المنطقة الزمنية للنشاط", value: "توقيت وسط أوروبا الرسمي", direction: .rightToLeft
        )
        #expect(laid.value.minY >= laid.label.maxY)
        #expect(abs(laid.value.maxX - laid.label.maxX) < 0.5)
    }

    @Test("Stacked, each text is placed at the width it was measured at, not at its own line's width")
    func stackedPlacementKeepsTheMeasuringWidth() throws {
        // Laid out in exactly the width of its longest line, a text can round past it and wrap or cut its last word:
        // Clients' "On your list twice" and its Merge at AX5 (W8 audit), the stacked `LineWithAction`.
        let log = ProposalLog()
        let row = LabelValueLayout(alwaysStacks: true) {
            ProposalRecorder(name: "label", log: log) { Text(verbatim: "On your list twice").font(Typography.body) }
            ProposalRecorder(name: "value", log: log) { Text(verbatim: "Merge").font(Typography.bodyStrong) }
        }
        LayoutProbe().render(row, width: width)
        let label = try #require(log.placedWidth("label"))
        let value = try #require(log.placedWidth("value"))
        #expect(abs(label - width) < 0.01)
        #expect(abs(value - width) < 0.01)
    }

    @Test("A form row's label column: beside the field while the label fits it, above it when it does not")
    func labelColumn() {
        func height(_ label: String) -> CGFloat {
            let row = LabelValueLayout(labelColumn: 96) {
                Text(verbatim: label).font(Typography.body)
                Color.clear.frame(height: 20)
            }
            return UIHostingController(rootView: row).sizeThatFits(in: CGSize(width: 300, height: CGFloat.infinity))
                .height
        }
        let line = LayoutProbe.lineSize("Name", font: Typography.body).height
        #expect(abs(height("Name") - max(line, 20)) < 0.5)
        #expect(height("Dienstleistungskategorie") > line + 20)
    }

    // MARK: - Helpers

    /// The width each `ProposalRecorder` was offered when its parent placed it. A layout runs outside the main
    /// actor's checks (`Layout` is `Sendable`), so the log is locked.
    private final class ProposalLog: Sendable {
        private let widths = Mutex<[String: CGFloat]>([:])

        func record(_ name: String, width: CGFloat?) {
            widths.withLock { $0[name] = width }
        }

        func placedWidth(_ name: String) -> CGFloat? {
            widths.withLock { $0[name] }
        }
    }

    /// Passes its one child through and logs the width its parent proposes when it places it.
    private struct ProposalRecorder: Layout {
        let name: String
        let log: ProposalLog

        func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
            subviews.first?.sizeThatFits(proposal) ?? .zero
        }

        func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
            log.record(name, width: proposal.width)
            subviews.first?.place(at: bounds.origin, proposal: proposal)
        }
    }
}
