//
//  SegmentedChoiceRowTests.swift
//  BelloHubTests
//

@testable import BelloHub
import SwiftUI
import Testing
import UIKit

/// D136 and D187 (owner 2026-12-05): every switch of two to four options is the one row of `SegmentGrid`, the
/// rounded-square track the owner chose over the system's capsule. Its words follow Dynamic Type up to the size where
/// every option fits whole (SEG-1, D113), it never becomes a menu, and the system segmented control never shows.
@MainActor
@Suite("SegmentedChoiceRow")
struct SegmentedChoiceRowTests {
    /// A choice on the page of a 375 pt iPhone (the two gutters), and one in a row of a card (its padding too).
    private static let pageWidth: CGFloat = 375 - 2 * Spacing.gutter
    private static let cardRowWidth: CGFloat = pageWidth - 2 * Spacing.md

    @Test(
        "Every segmented choice, in every localization: the one row, never the system segments",
        arguments: AppLocalization.allCases
    )
    func everyChoiceIsTheOneRow(localization: AppLocalization) throws {
        for (name, words) in Self.wordSets(localization).sorted(by: { $0.key < $1.key }) {
            for width in [Self.pageWidth, Self.cardRowWidth] {
                let rendered = try Rendered(words: words, width: width, localization: localization)
                defer { rendered.close() }
                let place = "\(localization.rawValue) \(name) at \(Int(width)) pt"
                #expect(rendered.control == nil, "\(place): system segments")
            }
        }
    }

    @Test("The four sections never hide in a menu: German, Portuguese and Arabic, default to AX5, SE and Pro Max",
          arguments: [AppLocalization.de, .ptBR, .ar])
    func sectionsNeverBecomeAMenu(localization: AppLocalization) {
        let words = Self.wordSets(localization)["record sections"] ?? []
        for size in [DynamicTypeSize.large, .xxxLarge, .accessibility1, .accessibility3, .accessibility5] {
            for screen in [375, 440] as [CGFloat] {
                let form = chosenForm(words, width: screen - 2 * Spacing.gutter, size: size, localization: localization)
                #expect(form != .menu, "\(localization.rawValue) \(size) on \(Int(screen)) pt: \(words)")
            }
        }
    }

    @Test("The row's words stop growing where all four fit whole: on a Pro Max some size holds them at AX5")
    func rowTextStopsWhereItFits() {
        let words = Self.wordSets(.ptBR)["record sections"] ?? []
        let width: CGFloat = 440 - 2 * Spacing.gutter
        let size = SegmentedChoiceForm.textSizes(upTo: .accessibility5).first {
            gridWidth(words, columns: 4, size: $0, localization: .ptBR) <= width
        }
        #expect(size != nil, "the four sections fit one row of a 440 pt iPhone at some size")
        #expect(gridWidth(words, columns: 4, size: .large, localization: .ptBR)
            < gridWidth(words, columns: 4, size: .accessibility1, localization: .ptBR), "the words follow Dynamic Type")
    }

    // MARK: - Helpers

    /// The form `SegmentedChoiceRow` takes for these words, as its `ViewThatFits` decides: the first candidate whose
    /// ideal width fits.
    private func chosenForm(
        _ words: [String], width: CGFloat, size: DynamicTypeSize, localization: AppLocalization
    ) -> SegmentedChoiceForm {
        // The one row is the last resort before nothing: it never gives way (D136).
        SegmentedChoiceForm.candidates(optionCount: words.count).first ?? .menu
    }

    /// The ideal width of the segment grid with these words, at a text size.
    private func gridWidth(
        _ words: [String], columns: Int, size: DynamicTypeSize, localization: AppLocalization
    ) -> CGFloat {
        let grid = SegmentGrid(
            accessibilityTitle: "", selection: .constant(0), options: Array(words.indices), label: { words[$0] },
            columns: columns, identifier: "test.grid"
        )
        .environment(\.dynamicTypeSize, size)
        .environment(\.locale, localization.locale)
        return UIHostingController(rootView: grid)
            .sizeThatFits(in: CGSize(width: CGFloat.infinity, height: CGFloat.infinity)).width
    }

    /// The words of every segmented choice in the app, as each screen builds them.
    private static func wordSets(_ localization: AppLocalization) -> [String: [String]] {
        let locale = localization.locale
        func text(_ key: String) -> String {
            LocalizedStringResource(String.LocalizationValue(key), locale: locale).resolved(in: locale)
        }
        let formatters = Formatters(locale: locale, timeZone: .current, currencyCode: "USD")
        return [
            "calendar mode": [text("calendar.mode.day"), text("calendar.mode.week")],
            "block time scope": [text("blockTime.scope.wholeDay"), text("blockTime.scope.someHours")],
            "week start": LanguageRegionRules.weekStartOptions.map { LocalePreview.weekdayName($0, locale: locale) },
            "clock": [text("languageRegion.clock.24"), text("languageRegion.clock.12")],
            "compare mode": BeforeAfterCompareView.Mode.allCases.map { $0.title.resolved(in: locale) },
            "record sections": ClientRecordSection.allCases.map { $0.title.resolved(in: locale) },
            "export audience": ExportAudience.allCases.map { $0.title.resolved(in: locale) },
            "patch hours": PatchTest.observationOptions.map { formatters.duration(minutes: $0 * 60) },
            "patch result": [
                text("health.patch.result.none"), text("health.patch.result.mild"), text("health.patch.result.reaction")
            ],
            "incident severity": IncidentSeverity.allCases.map { $0.title.resolved(in: locale) },
            "no-show months": NoShowPolicy.countingMonthOptions.map { months in
                LocalizedStringResource("noShowPolicy.period.months", defaultValue: "\(months) months")
                    .resolved(in: locale)
            }
        ]
    }
}

/// A `SegmentedChoiceRow` drawn once in a window of the test host, at a width, in a localization.
@MainActor
private struct Rendered {
    let window: UIWindow
    /// A system segmented control inside the row, which D187 removed: always nil.
    let control: UISegmentedControl?

    init(words: [String], width: CGFloat, localization: AppLocalization) throws {
        let row = SegmentedChoiceRow(
            title: "calendar.mode.label", selection: .constant(0), options: Array(words.indices),
            label: { words[$0] }, identifier: "test.choice", titleStyle: .menuOnly
        )
        .frame(width: width)
        .environment(\.locale, localization.locale)
        .environment(\.layoutDirection, localization == .ar ? .rightToLeft : .leftToRight)
        let scene = try #require(
            UIApplication.shared.connectedScenes.compactMap { $0 as? UIWindowScene }.first, "no window scene"
        )
        window = UIWindow(windowScene: scene)
        window.frame = CGRect(x: 0, y: 0, width: width + 40, height: 400)
        let host = UIHostingController(rootView: row)
        window.rootViewController = host
        window.isHidden = false
        host.view.frame = window.bounds
        host.view.setNeedsLayout()
        host.view.layoutIfNeeded()
        control = Self.segmented(in: host.view)
    }

    func close() {
        window.isHidden = true
        window.rootViewController = nil
    }

    static func segmented(in view: UIView) -> UISegmentedControl? {
        if let control = view as? UISegmentedControl { return control }
        for sub in view.subviews {
            if let found = segmented(in: sub) { return found }
        }
        return nil
    }
}
