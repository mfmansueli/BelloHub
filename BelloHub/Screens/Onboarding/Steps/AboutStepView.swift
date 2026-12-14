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

    /// The same field and checks as the WhatsApp row of Booking page (D288); checked when she continues.
    private var whatsAppField: some View {
        VStack(alignment: .leading, spacing: Spacing.sm) {
            // MR-O4: the question names why the number is asked, before the field.
            SectionHeader(title: Text("onb.about.reachQuestion"), placement: .inline)
            PhoneNumberField(
                title: "onb.about.whatsApp",
                value: Binding(get: { viewModel.clientWhatsApp }, set: viewModel.setClientWhatsApp),
                editor: viewModel.phoneEditor,
                error: PhoneFailureText.resource(
                    viewModel.clientWhatsAppFailure, country: viewModel.clientWhatsApp.country, locale: locale
                ),
                identifier: "onboarding.about.whatsAppField"
            )
            .environment(\.fieldFocusRequest, viewModel.clientWhatsAppFocusRequest)
            // MR-O4: the same live line as Booking page's WhatsApp row, once there is a number and a name to show.
            let name = viewModel.draft.displayName.trimmingCharacters(in: .whitespaces)
            if let number = viewModel.clientWhatsAppOnPage, !name.isEmpty {
                WhatsAppLiveLine(displayName: name, number: number, identifier: "onboarding.about.whatsAppLive")
            } else {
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
