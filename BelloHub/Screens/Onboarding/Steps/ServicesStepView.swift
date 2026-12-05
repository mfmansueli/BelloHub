//
//  ServicesStepView.swift
//  BelloHub
//

import SwiftUI

/// 1.4 Onb-3, "Your services". Six suggestions per profession, the ones usual in her business country, some already
/// chosen: a tap chooses, the pencil edits name, time and price, and her own service is one sheet away (1.5). At least
/// one is needed. Her own and the ones she edited that left the list come first, as hers.
struct ServicesStepView: View {
    @Bindable var viewModel: OnboardingViewModel
    @State private var sheet: ServiceSheetMode?
    @Environment(\.locale) private var locale

    var body: some View {
        let list = viewModel.serviceList
        OnboardingStepLayout(
            title: Text("onb.services.title"), subtitle: subtitle, canContinue: viewModel.canContinue,
            identifier: "services", status: status(count: list.chosen.count),
            statusNeedsAttention: list.chosen.isEmpty, onContinue: viewModel.goNext
        ) {
            VStack(alignment: .leading, spacing: Spacing.md) {
                VStack(alignment: .leading, spacing: Spacing.lg) {
                    if let dropped = viewModel.draft.droppedServiceNames { droppedLine(dropped) }
                    ForEach(list.groups) { group in section(group) }
                }
                Button { sheet = .add } label: {
                    Label { Text("onb.services.addOwn") } icon: { Image(icon: .plus) }
                }
                .buttonStyle(.belloSecondary)
                .accessibilityIdentifier("onboarding.services.addCustomButton")
            }
        }
        .belloSheet(item: $sheet) { mode in
            CustomServiceSheet(mode: mode, viewModel: viewModel)
        }
        .onAppear(perform: viewModel.servicesShown)
    }

    // MARK: - Sections

    private func section(_ group: OnboardingServiceGroup) -> some View {
        VStack(alignment: .leading, spacing: Spacing.sm) {
            if let title = group.title {
                Text(verbatim: title).font(Typography.metaStrong).foregroundStyle(Palette.ink2)
                    .accessibilityAddTraits(.isHeader)
                    .accessibilityIdentifier("onboarding.services.section.\(group.id)")
            }
            ForEach(group.rows) { row in
                ServiceChoiceRow(
                    row: row, formatters: formatters, onToggle: { viewModel.toggleService(row) },
                    onEdit: { sheet = .edit(row) }
                )
            }
        }
    }

    /// After a country change: which of her picks that country does not suggest.
    private func droppedLine(_ names: [String]) -> some View {
        let country = RegionPhrase.text(for: viewModel.draft.regionCode, locale: locale)
        let names = formatters.list(names)
        let text = LocalizedStringResource("onb.services.updatedDropped \(country) \(names)").resolved(in: locale)
        return StatusLine(text: Text(verbatim: text), icon: .info)
            .accessibilityIdentifier("onboarding.services.droppedLine")
    }

    // MARK: - Helpers

    private var subtitle: Text {
        let country = RegionPhrase.text(for: viewModel.draft.regionCode, locale: locale)
        // Spoken without the isolate marks the system puts around the country in Arabic ("السعودية").
        return Text(spoken: LocalizedStringResource("onb.services.subtitle \(country)"), locale: locale)
    }

    private func status(count: Int) -> Text {
        count == 0 ? Text("onb.services.needOne") : Text("onb.services.chosen \(count)")
    }

    private var formatters: Formatters {
        Formatters(locale: locale, timeZone: .current, currencyCode: viewModel.draft.currencyCode)
    }
}
