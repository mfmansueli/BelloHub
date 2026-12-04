//
//  ChecklistRowTests.swift
//  BelloHubTests
//

@testable import BelloHub
import SwiftUI
import Testing

/// The readiness rows say how much each one matters until it is done (owner, 2026-11-28, "Before going online"):
/// Required only for what keeps the page offline (which items those are is `BookingReadinessTests`), Check for the
/// starter hours, no chip for the place ("Optional" is a quiet word, D166) and none once done.
@MainActor
@Suite("ChecklistRow")
struct ChecklistRowTests {
    @Test("Each status shows its chip, and a done or optional row none")
    func chips() {
        #expect(ChecklistRow.chip(for: .done) == nil)
        #expect(ChecklistRow.chip(for: .missing)?.label == "checklist.required")
        #expect(ChecklistRow.chip(for: .missing)?.style.foreground == StatusPalette.attention.foreground)
        #expect(ChecklistRow.chip(for: .open) == nil)
        #expect(ChecklistRow.chip(for: .attention)?.label == "checklist.check")
        #expect(ChecklistRow.chip(for: .attention)?.style.foreground == StatusPalette.pending.foreground)
    }

    /// The chip sits under the row's words on an iPhone SE: its word holds one line in the room the row leaves.
    @Test("Every chip word holds one line on an iPhone SE", arguments: AppLocalization.allCases)
    func chipWordsHoldOneLine(localization: AppLocalization) {
        // 375 pt less the screen's gutters, the card's padding, the icon tile, its gap and the chevron.
        let room: CGFloat = 375 - 2 * Spacing.gutter - 2 * Spacing.md - IconTile.side - Spacing.row - 24
        for status in [ChecklistRow.Status.missing, .attention] {
            guard let chip = ChecklistRow.chip(for: status) else { continue }
            let view = StatusChip(label: chip.label, style: chip.style)
            let free = size(of: view, width: nil, localization: localization)
            let fitted = size(of: view, width: room, localization: localization)
            #expect(free.width <= room, "\(status) in \(localization.rawValue): \(free.width) pt for \(room)")
            #expect(fitted.height == free.height, "\(status) in \(localization.rawValue) wraps")
        }
    }

    // MARK: - Helpers

    private func size(of view: some View, width: CGFloat?, localization: AppLocalization) -> CGSize {
        FontRegistry.registerAll()
        let localized = view
            .environment(\.locale, localization.locale)
            .environment(\.layoutDirection, localization == .ar ? .rightToLeft : .leftToRight)
            .environment(\.dynamicTypeSize, .large)
        return UIHostingController(rootView: localized)
            .sizeThatFits(in: CGSize(width: width ?? .infinity, height: .infinity))
    }
}
