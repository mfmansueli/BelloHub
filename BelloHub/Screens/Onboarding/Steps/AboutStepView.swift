//
//  AboutStepView.swift
//  BelloHub
//

import SwiftUI

/// Onb-1b About you (added in S3, D115): her name, optionally the name of the business and, optionally, the WhatsApp
/// number her booking page offers clients, with its country code (D62-1: Sign in with Apple gives no phone, so the
/// setup asks; with a phone sign-in the field starts with it). The name greets her in the app and appears on the page.
/// Her country moved to the next step, "Where do you see clients?".
struct AboutStepView: View {
    @Bindable var viewModel: OnboardingViewModel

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

    /// The same field and checks as More, Booking page, WhatsApp for clients (`PhoneNumberField`); checked in the
    /// country of its code menu when she continues.
    @ViewBuilder
    private var whatsAppField: some View {
        if let region = viewModel.whatsAppRegion {
            VStack(alignment: .leading, spacing: Spacing.sm) {
                PhoneNumberField(
                    title: "onb.about.whatsApp",
                    region: Binding(get: { region }, set: viewModel.setWhatsAppRegion),
                    regions: viewModel.regions.presetsForPicker,
                    number: Binding(get: { viewModel.clientWhatsAppText }, set: viewModel.setClientWhatsApp),
                    prompt: "clientForm.phone.prompt",
                    errorMessage: PhoneFailureText.key(viewModel.clientWhatsAppFailure),
                    identifier: "onboarding.about.whatsAppField"
                )
                Text("onb.about.whatsAppNote").font(Typography.footnote).foregroundStyle(Palette.ink2)
            }
        }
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
