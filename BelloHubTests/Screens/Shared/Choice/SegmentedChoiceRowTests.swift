//
//  SegmentedChoiceRowTests.swift
//  BelloHubTests
//

@testable import BelloHub
import SwiftUI
import Testing
import UIKit

/// SEG-1 (D113): a segmented choice shows its segments only while every word fits whole in its segment at the width
/// it has; otherwise it is the menu row. The owner's case: "Wochen…" and "Seman…" cut at the default size, where the
/// old rule kept the segments until the accessibility sizes. The words are measured in the system control's own font
/// (`Typography.systemSegmentLabel`), and the real `UISegmentedControl` is checked to show every word whole wherever
/// the rule keeps the segments, for every segmented choice of the app, in every localization.
@MainActor
@Suite("SegmentedChoiceRow")
struct SegmentedChoiceRowTests {
    /// A choice on the page of a 375 pt iPhone (the two gutters), and one in a row of a card (its padding too).
    private static let pageWidth: CGFloat = 375 - 2 * Spacing.gutter
    private static let cardRowWidth: CGFloat = pageWidth - 2 * Spacing.md

    // MARK: - The rule

    @Test("The rule: the widest word and its two insets fit an equal share of the width")
    func rule() {
        let inset = SegmentFitLayout.wordInset
        #expect(SegmentFitLayout.requiredWidth(wordWidths: [40, 60]) == 2 * (60 + 2 * inset))
        #expect(SegmentFitLayout.fits(wordWidths: [40, 60], in: 2 * (60 + 2 * inset)))
        #expect(!SegmentFitLayout.fits(wordWidths: [40, 60.2], in: 2 * (60 + 2 * inset)), "widths round up")
        #expect(!SegmentFitLayout.fits(wordWidths: [10, 10, 60], in: 2 * (60 + 2 * inset)), "a third segment")
        #expect(SegmentFitLayout.fits(wordWidths: [500, 500], in: nil))
        #expect(SegmentFitLayout.requiredWidth(wordWidths: []) == 0)
    }

    @Test("German at 375 pt: long words leave the segments for the one row, short ones keep them")
    func germanAt375() {
        let german = AppLocalization.de
        #expect(!fits(Self.wordSets(german)["patch result"] ?? [], in: Self.pageWidth), "Leichte Reaktion")
        #expect(!fits(Self.wordSets(german)["export audience"] ?? [], in: Self.pageWidth), "Fachperson im …")
        #expect(fits(Self.wordSets(german)["calendar mode"] ?? [], in: Self.pageWidth), "Tag, Woche")
        #expect(fits(Self.wordSets(german)["clock"] ?? [], in: Self.cardRowWidth), "24 Stunden, 12 Stunden")
        #expect(fits(["Day", "Week"], in: Self.pageWidth))
    }

    @Test("What DESIGN.md says the rule gives on a 375 pt iPhone")
    func designExamples() {
        for localization in AppLocalization.allCases {
            let modes = Self.wordSets(localization)["calendar mode"] ?? []
            #expect(fits(modes, in: Self.pageWidth), "\(localization.rawValue): Day and Week stay segments")
        }
        let english = Self.wordSets(.en)["record sections"] ?? []
        #expect(fits(english, in: Self.pageWidth), "History, Photos, Info, Documents: \(widths(english))")
        let portuguese = Self.wordSets(.ptBR)["record sections"] ?? []
        #expect(!fits(portuguese, in: 393 - 2 * Spacing.gutter), "Informações on a 393 pt iPhone")
    }

    @Test("The rendered row: the German patch-test result is the one row, English Day and Week the system segments")
    func renderedForms() throws {
        let german = Self.wordSets(.de)["patch result"] ?? []
        let menu = try Rendered(words: german, width: Self.pageWidth, localization: .de)
        defer { menu.close() }
        #expect(menu.control == nil, "no segments for \(german)")
        let segments = try Rendered(words: ["Day", "Week"], width: Self.pageWidth, localization: .en)
        defer { segments.close() }
        #expect(segments.control?.numberOfSegments == 2)
    }

    @Test("The system control keeps 13 pt words at the larger text sizes, so the measure does not scale")
    func controlFontIsFixed() throws {
        for category in [UIContentSizeCategory.large, .extraExtraExtraLarge] {
            let rendered = try Rendered(words: ["Day", "Week"], width: Self.pageWidth, localization: .en,
                                        category: category)
            defer { rendered.close() }
            let control = try #require(rendered.control)
            #expect(Rendered.labels(in: control).count == 2)
            for label in Rendered.labels(in: control) {
                #expect(label.font.pointSize == 13, "\(category.rawValue): \(label.font.pointSize) pt")
            }
        }
    }

    @Test("Every segmented choice: where the segments show, the system control shows each word whole, Bold Text too",
          arguments: AppLocalization.allCases)
    func everyChoiceKeepsItsWordsWhole(localization: AppLocalization) throws {
        for (name, words) in Self.wordSets(localization).sorted(by: { $0.key < $1.key }) {
            let cases = [Self.pageWidth, Self.cardRowWidth].flatMap { width in [(width, false), (width, true)] }
            for (width, bold) in cases {
                let rendered = try Rendered(words: words, width: width, localization: localization, bold: bold)
                defer { rendered.close() }
                let weight = bold ? " with Bold Text" : ""
                let tag = "\(localization.rawValue) \(name) at \(Int(width)) pt\(weight)"
                if let control = rendered.control {
                    #expect(bold || fits(words, in: width), "\(tag): segments although \(widths(words)) do not fit")
                    #expect(Rendered.labels(in: control).count == words.count, "\(tag): every word is read")
                    for label in Rendered.labels(in: control) {
                        let natural = label.intrinsicContentSize.width
                        #expect(natural <= label.bounds.width + 0.5,
                                "\(tag): '\(label.text ?? "")' cut, \(natural) pt in \(label.bounds.width)")
                    }
                } else if !bold {
                    #expect(!fits(words, in: width), "\(tag): the one row although \(widths(words)) fit")
                }
            }
        }
    }

    // MARK: - D136: always one row

    @Test("The owner's case: Portuguese sections on a 393 pt iPhone take one row, not two rows or a menu")
    func portugueseSectionsTakeOneRow() throws {
        let words = Self.wordSets(.ptBR)["record sections"] ?? []
        let width: CGFloat = 393 - 2 * Spacing.gutter
        for category in [UIContentSizeCategory.large, .accessibilityLarge] {
            let rendered = try Rendered(words: words, width: width, localization: .ptBR, category: category)
            defer { rendered.close() }
            #expect(rendered.control == nil, "no system segments for \(words)")
            #expect(rendered.height < 2 * Spacing.touchTarget, "\(category.rawValue): one row, \(rendered.height) pt")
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

    @Test("The row's words stop growing where all four fit whole: AX5 lays out no wider than the width it has")
    func rowTextStopsWhereItFits() {
        let words = Self.wordSets(.ptBR)["record sections"] ?? []
        let width: CGFloat = 375 - 2 * Spacing.gutter
        let size = SegmentedChoiceForm.textSizes(upTo: .accessibility5).first {
            gridWidth(words, columns: 4, size: $0, localization: .ptBR) <= width
        }
        #expect(size != nil, "the four sections fit one row of a 375 pt iPhone at some size")
        #expect(gridWidth(words, columns: 4, size: .large, localization: .ptBR)
            < gridWidth(words, columns: 4, size: .accessibility1, localization: .ptBR), "the words follow Dynamic Type")
    }

    // MARK: - Helpers

    /// The form `SegmentedChoiceRow` takes for these words, as its `ViewThatFits` decides: the first candidate whose
    /// ideal width fits.
    private func chosenForm(
        _ words: [String], width: CGFloat, size: DynamicTypeSize, localization: AppLocalization
    ) -> SegmentedChoiceForm {
        let forms = SegmentedChoiceForm.candidates(
            optionCount: words.count, accessibilitySize: size.isAccessibilitySize
        )
        for form in forms {
            switch form {
            case .segments where fits(words, in: width): return form
            // The one row is the last resort before nothing: it never gives way (D136).
            case .grid: return form
            case .menu: return form
            default: continue
            }
        }
        return .menu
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

    private func widths(_ words: [String]) -> [CGFloat] {
        words.map { word in
            let view = Text(verbatim: word).font(Typography.systemSegmentLabel)
            return UIHostingController(rootView: view)
                .sizeThatFits(in: CGSize(width: CGFloat.infinity, height: CGFloat.infinity)).width
        }
    }

    private func fits(_ words: [String], in width: CGFloat) -> Bool {
        SegmentFitLayout.fits(wordWidths: widths(words), in: width)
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

/// A `SegmentedChoiceRow` drawn once in a window of the test host, at a width, in a localization and a text size.
@MainActor
private struct Rendered {
    let window: UIWindow
    let control: UISegmentedControl?
    /// The row's height at its width: two rows of cells for the grid, one row for the segments and the menu.
    let height: CGFloat

    init(
        words: [String], width: CGFloat, localization: AppLocalization,
        category: UIContentSizeCategory = .large, bold: Bool = false
    ) throws {
        let row = SegmentedChoiceRow(
            title: "calendar.mode.label", selection: .constant(0), options: Array(words.indices),
            label: { words[$0] }, identifier: "test.choice", titleStyle: .menuOnly
        )
        .frame(width: width)
        .environment(\.locale, localization.locale)
        .environment(\.layoutDirection, localization == .ar ? .rightToLeft : .leftToRight)
        .environment(\.legibilityWeight, bold ? .bold : .regular)
        let scene = try #require(
            UIApplication.shared.connectedScenes.compactMap { $0 as? UIWindowScene }.first, "no window scene"
        )
        window = UIWindow(windowScene: scene)
        window.traitOverrides.preferredContentSizeCategory = category
        window.traitOverrides.legibilityWeight = bold ? .bold : .regular
        window.frame = CGRect(x: 0, y: 0, width: width + 40, height: 400)
        let host = UIHostingController(rootView: row)
        window.rootViewController = host
        window.isHidden = false
        host.view.frame = window.bounds
        host.view.setNeedsLayout()
        host.view.layoutIfNeeded()
        control = Self.segmented(in: host.view)
        control?.layoutIfNeeded()
        height = host.sizeThatFits(in: CGSize(width: width, height: CGFloat.infinity)).height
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

    static func labels(in view: UIView) -> [UILabel] {
        view.subviews.flatMap { sub in (sub as? UILabel).map { [$0] } ?? labels(in: sub) }
    }
}
