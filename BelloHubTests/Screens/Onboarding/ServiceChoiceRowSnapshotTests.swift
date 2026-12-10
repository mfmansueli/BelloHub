//
//  ServiceChoiceRowSnapshotTests.swift
//  BelloHubTests
//

@testable import BelloHub
import SwiftUI
import Testing

/// The rows of the setup's service list in every snapshot cell (`ComponentSnapshot`): a chosen and an unchosen
/// suggestion, one with options, one of hers, and the longest names of the catalog.
@MainActor
@Suite("ServiceChoiceRow snapshots")
struct ServiceChoiceRowSnapshotTests {
    @Test("Every row fits in every language, theme, text size and width")
    func sweep() async {
        await ComponentSnapshot("ServiceChoiceRow")
            .state("a chosen and an unchosen suggestion") { context in
                VStack(spacing: Spacing.sm) {
                    Self.row(Self.suggestion("esthetician.hydra", context), chosen: true, context)
                    Self.row(Self.suggestion("esthetician.deep", context), chosen: false, context)
                }
            }
            .state("with options") { context in
                Self.row(Self.suggestion("hair.fullHighlights", context), chosen: true, options: 6, context)
            }
            .state("hers") { context in
                Self.row(Self.suggestion("massage.backNeckShoulders", context), chosen: true, hers: true, context)
            }
            .state("the longest name of the language") { context in
                Self.row(Self.longest(context), chosen: true, context)
            }
            .sweep()
    }

    // MARK: - Factories

    private static func catalog(_ context: SnapshotContext) -> ServiceCatalog? {
        try? ServiceCatalog.loadBundled(localization: context.configuration.localization)
    }

    private static func suggestion(_ key: String, _ context: SnapshotContext) -> SuggestedService {
        SuggestedService(
            key: key, name: catalog(context)?.name(of: key, region: nil) ?? key, categoryKey: "", category: "",
            minutes: 90, followUpWeeks: nil, selected: true, photos: false
        )
    }

    private static func longest(_ context: SnapshotContext) -> SuggestedService {
        let names = catalog(context)?.names[context.configuration.localization.rawValue]?.names ?? [:]
        let key = names.max { ($0.value.count, $0.key) < ($1.value.count, $1.key) }?.key ?? "hair.cut"
        return suggestion(key, context)
    }

    private static func row(
        _ suggestion: SuggestedService, chosen: Bool, options: Int = 0, hers: Bool = false,
        _ context: SnapshotContext
    ) -> some View {
        var service = DraftService(suggestion)
        if options > 0 {
            service.options = (1...options).map { DraftOption(name: "\($0)", minutes: 30) }
        }
        return ServiceChoiceRow(
            row: OnboardingServiceRow(
                source: hers ? .kept(suggestion.key) : .suggestion(suggestion.key), service: service,
                suggestion: hers ? nil : suggestion, isChosen: chosen
            ),
            formatters: Formatters(locale: context.locale, timeZone: .gmt, currencyCode: "BRL"),
            onToggle: {}, onEdit: {}
        )
    }
}
