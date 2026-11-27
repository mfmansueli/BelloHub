//
//  AboutStepView.swift
//  BelloHub
//

import SwiftUI

/// Onb-1b About you (added in S3): her name, optionally the name of the business, the region she works in and,
/// optionally, the WhatsApp number her booking page offers clients (D62-1: Sign in with Apple gives no phone, so the
/// setup asks; with a phone sign-in the field starts with it). The name greets her in the app and appears on the page.
struct AboutStepView: View {
    @Bindable var viewModel: OnboardingViewModel
    @Environment(\.locale) private var locale

    var body: some View {
        OnboardingStepLayout(
            title: Text("onb.about.title"), subtitle: Text("onb.about.subtitle"), canContinue: viewModel.canContinue,
            identifier: "about", onContinue: viewModel.goNext
        ) {
            VStack(alignment: .leading, spacing: Spacing.md) {
                if viewModel.returningAccount != nil {
                    WelcomeBackNotice(link: viewModel.returningLink, iCloud: iCloudReturn)
                }
                BelloTextField(
                    title: "onb.about.name", text: nameBinding, prompt: "onb.about.namePrompt",
                    errorMessage: showsNameError ? "onb.about.nameError" : nil, identifier: "onboarding.about.nameField"
                )
                .textContentType(.name)
                BelloTextField(
                    title: "onb.about.business", text: businessBinding, prompt: "onb.about.businessPrompt",
                    identifier: "onboarding.about.businessField"
                )
                regionPicker
                whatsAppField
            }
        }
        // ENTRY-05: asked once per setup; offline it says nothing. Then, D102: her records may arrive from iCloud.
        .task {
            await viewModel.checkAccountAsync()
            await viewModel.watchForRecordsFromICloud()
        }
    }

    private var iCloudReturn: WelcomeBackNotice.ICloudReturn? {
        if viewModel.recordsFromICloud { return .found(open: viewModel.openRecordsFromICloud) }
        return viewModel.looksForRecordsInICloud ? .looking : nil
    }

    /// Where she works: sets the currency, the time zone and the booking page languages. Starts from the phone's
    /// region. A `MenuRow` (the system's menu, the whole row answers): the label and the chosen value lay themselves
    /// out at every text size, and VoiceOver reads "Where do you work?, United States, USD", without the " · " the row
    /// shows.
    private var regionPicker: some View {
        VStack(alignment: .leading, spacing: Spacing.sm) {
            MenuRow(
                title: "onb.about.region", selection: regionBinding, value: label(of: regionBinding.wrappedValue),
                titleFont: Typography.body, minHeight: 52
            ) {
                ForEach(viewModel.regions.presetsForPicker) { preset in
                    Text(verbatim: label(of: preset)).tag(preset)
                }
            }
            .padding(.horizontal, Spacing.md)
            .background(Palette.sunken, in: RoundedRectangle(cornerRadius: Radius.input, style: .continuous))
            .overlay {
                RoundedRectangle(cornerRadius: Radius.input, style: .continuous)
                    .strokeBorder(Palette.fieldBorder, lineWidth: 1.5)
            }
            .accessibilityIdentifier("onboarding.about.regionMenu")
            Text("onb.about.regionHint").font(Typography.footnote).foregroundStyle(Palette.ink2)
        }
    }

    /// The same field and checks as More, Booking page, WhatsApp for clients; checked in her region when she continues.
    private var whatsAppField: some View {
        VStack(alignment: .leading, spacing: Spacing.sm) {
            BelloTextField(
                title: "clientWhatsApp.title", text: whatsAppBinding, prompt: "clientForm.phone.prompt",
                errorMessage: PhoneFailureText.key(viewModel.clientWhatsAppFailure),
                identifier: "onboarding.about.whatsAppField"
            )
            .keyboardType(.phonePad)
            .textContentType(.telephoneNumber)
            Text("onb.about.whatsAppHint").font(Typography.footnote).foregroundStyle(Palette.ink2)
        }
    }

    private var whatsAppBinding: Binding<String> {
        Binding(get: { viewModel.clientWhatsAppText }, set: viewModel.setClientWhatsApp)
    }

    private var regionBinding: Binding<RegionPreset> {
        Binding(
            get: { viewModel.region ?? viewModel.regions.presetsForPicker[0] },
            set: viewModel.setRegion
        )
    }

    /// "Brazil · BRL". No flag (F2-10): VoiceOver read it as "flag: Brazil" before the name, and Voice Control cannot
    /// say an emoji; the country's name is the same information in words.
    private func label(of preset: RegionPreset) -> String {
        let name = locale.localizedString(forRegionCode: preset.code) ?? preset.code
        return "\(name) · \(preset.defaultCurrency)"
    }

    private var nameBinding: Binding<String> {
        Binding(get: { viewModel.draft.displayName }, set: viewModel.setDisplayName)
    }

    private var businessBinding: Binding<String> {
        Binding(get: { viewModel.draft.businessName }, set: viewModel.setBusinessName)
    }

    /// Only after she typed something that is not enough yet, so an empty field is not scolded.
    private var showsNameError: Bool {
        let name = OnboardingRules.cleaned(viewModel.draft.displayName)
        return !name.isEmpty && !OnboardingRules.isValidPersonName(name)
    }
}
