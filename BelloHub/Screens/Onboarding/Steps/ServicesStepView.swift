//
//  ServicesStepView.swift
//  BelloHub
//

import SwiftUI

/// 1.4 Onb-3, "Your first service" (routine-a item 3). One service is enough to start: the most common one of her
/// first profession is chosen, with its usual duration and an optional price in her region's currency. Other
/// suggestions are offered as optional extras, and her own service is one sheet away (1.5). Everything else about
/// services waits in More, Services.
struct ServicesStepView: View {
    @Bindable var viewModel: OnboardingViewModel
    @State private var showsCustomService = false
    @State private var priceText = ""
    @Environment(\.locale) private var locale

    var body: some View {
        OnboardingStepLayout(
            title: Text("onb.firstService.title"), subtitle: Text("onb.firstService.subtitle"),
            canContinue: canContinue, identifier: "services", onContinue: viewModel.goNext
        ) {
            VStack(alignment: .leading, spacing: Spacing.lg) {
                if let first = viewModel.firstService { firstServiceCard(first) }
                customServices
                if !viewModel.otherServices.isEmpty { extras }
                Button { showsCustomService = true } label: {
                    Label { Text("onb.services.addOwn") } icon: { Image(icon: .plus) }
                }
                .buttonStyle(.belloSecondary)
                .accessibilityIdentifier("onboarding.services.addCustomButton")
            }
        }
        .sheet(isPresented: $showsCustomService) {
            CustomServiceSheet(currencyCode: viewModel.draft.currencyCode) { viewModel.addCustomService($0) }
        }
        .onAppear(perform: showStoredPrice)
        .onChange(of: viewModel.draft.firstServiceKey) { showStoredPrice() }
    }

    // MARK: - First service

    private func firstServiceCard(_ service: SuggestedService) -> some View {
        ListCard(dividerInset: Spacing.md) {
            // F2-09: the whole row is the menu (56 pt, spoken "Service, Brow design"), not the system's 34 pt capsule.
            MenuRow(
                title: "onb.firstService.service", selection: firstServiceBinding, value: service.name,
                titleFont: Typography.body, titleColor: Palette.ink2
            ) {
                ForEach(viewModel.suggestedServices) { item in
                    Text(verbatim: item.name).tag(item.key)
                }
            }
            .padding(.horizontal, Spacing.md)
            .accessibilityIdentifier("onboarding.services.firstMenu")
            MenuRow(
                title: "onb.service.duration", selection: minutesBinding(service),
                value: formatters.minutes(minutesBinding(service).wrappedValue),
                titleFont: Typography.body, titleColor: Palette.ink2
            ) {
                ForEach(durationOptions(for: service), id: \.self) { minutes in
                    Text(verbatim: formatters.minutes(minutes)).tag(minutes)
                }
            }
            .padding(.horizontal, Spacing.md)
            .accessibilityIdentifier("onboarding.services.durationMenu")
            // "Optional", not "R$ 0,00": a zero price read as free (D115).
            LabeledFieldRow(label: "onb.firstService.priceLabel") {
                TextField(text: $priceText, prompt: .prompt("onb.firstService.pricePrompt")) {
                    Text("onb.firstService.price")
                }
                .keyboardType(.decimalPad)
                .foregroundStyle(parsedPrice.isInvalid ? Palette.coralText : Palette.ink)
                .onChange(of: priceText) { viewModel.setPrice(parsedPrice.amount, of: service) }
                .accessibilityIdentifier("onboarding.services.priceField")
            }
        }
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("onboarding.services.firstCard")
    }

    // MARK: - Her own and the extras

    @ViewBuilder
    private var customServices: some View {
        ForEach(viewModel.draft.customServices) { service in
            ChoiceCard(
                title: service.name, subtitle: customSubtitle(for: service), emphasizesSubtitle: true,
                isSelected: true, identifier: "onboarding.services.custom.\(service.id.uuidString)"
            ) { viewModel.removeCustomService(id: service.id) }
                .accessibilityHint(Text("onb.services.removeHint"))
        }
    }

    private var extras: some View {
        VStack(alignment: .leading, spacing: Spacing.row) {
            Text("onb.firstService.more").font(Typography.metaStrong).foregroundStyle(Palette.ink2)
                .accessibilityAddTraits(.isHeader)
            ForEach(viewModel.otherServices) { service in
                // The duration at the card's end: digits, short in every language (ROW-1).
                ChoiceCard(
                    title: service.name, detail: formatters.minutes(service.minutes),
                    isSelected: viewModel.isServiceSelected(service.key),
                    identifier: "onboarding.services.choice.\(service.key)"
                ) { viewModel.toggleService(service.key) }
            }
        }
    }

    // MARK: - Helpers

    /// A first service is needed to continue, unless she added one of her own.
    private var canContinue: Bool {
        (viewModel.firstService != nil || !viewModel.draft.customServices.isEmpty) && !parsedPrice.isInvalid
    }

    private var parsedPrice: PriceInput { PriceInput(priceText, locale: locale) }

    private var formatters: Formatters {
        Formatters(locale: locale, timeZone: .current, currencyCode: viewModel.draft.currencyCode)
    }

    private var firstServiceBinding: Binding<String> {
        Binding(get: { viewModel.draft.firstServiceKey ?? "" }, set: viewModel.chooseFirstService)
    }

    private func minutesBinding(_ service: SuggestedService) -> Binding<Int> {
        Binding(get: { viewModel.minutes(of: service) }, set: { viewModel.setMinutes($0, of: service) })
    }

    /// The menu's durations, with the catalog's own value even when it is not one of the usual steps.
    private func durationOptions(for service: SuggestedService) -> [Int] {
        Array(Set(OnboardingRules.durationOptions + [service.minutes, viewModel.minutes(of: service)])).sorted()
    }

    /// The price field shows what is stored for the chosen service (after a relaunch, or after switching back).
    private func showStoredPrice() {
        guard let service = viewModel.firstService else { return }
        priceText = viewModel.price(of: service).map { $0.formatted(.number.locale(locale).grouping(.never)) } ?? ""
    }

    /// "Your service · R$120 · 90 min".
    private func customSubtitle(for service: DraftService) -> String {
        let yours = LocalizedStringResource("onb.services.yourService", defaultValue: "Your service")
        var parts = [yours.resolved(in: locale)]
        if let price = service.priceAmount { parts.append(formatters.money(price)) }
        parts.append(formatters.minutes(service.minutes))
        return parts.joined(separator: " · ")
    }
}
