//
//  ServiceSuggestedSection.swift
//  BelloHub
//

import SwiftUI

/// "Suggested" in the service form (forms plan P8, canvas F18, D247): her consent for this service and the aftercare
/// words she shares after it. Only these two: the health form already covers every new client, so a service suggests
/// no form. The consent shows in "Before you start" (F13); the aftercare in "What now" once the visit is saved (F14).
/// Only suggestions: they never stop a booking or a visit.
struct ServiceSuggestedSection: View {
    @Binding var draft: ServiceDraft

    @Environment(FormsService.self) private var forms: FormsService?
    @Environment(\.locale) private var locale

    /// Her consents the client can sign (not archived, with words or a document).
    private var consents: [CustomForm] {
        ClientModeEntryRules.offered(forms?.forms ?? [], kind: .consent)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.md) {
            SectionHeader("services.suggested.title", placement: .inline)
            ListCard(dividerInset: Spacing.md) {
                MenuRow(
                    title: "service.suggested.consent", selection: $draft.suggestedConsentID, value: consentValue
                ) {
                    Text("choice.none").tag(UUID?.none)
                    ForEach(consents) { form in
                        Text(verbatim: form.title).tag(UUID?.some(form.formID))
                    }
                }
                .padding(.horizontal, Spacing.md)
                .accessibilityIdentifier("serviceEditor.suggestedConsentMenu")
                ToggleRow(
                    title: text("onb.service.aftercare"), subtitle: text("onb.service.aftercareHint"),
                    isOn: $draft.sharesAftercare, identifier: "serviceEditor.aftercareToggle"
                )
            }
            if draft.sharesAftercare {
                BelloNoteField(
                    title: Text("services.aftercare.template"), text: $draft.aftercareText,
                    prompt: "services.aftercare.prompt", identifier: "serviceEditor.aftercareField"
                )
            }
            Text("services.suggested.note").font(Typography.footnote).foregroundStyle(Palette.ink2)
        }
        .task { if let forms, !forms.hasLoaded { try? await forms.load() } }
    }

    /// The consent's title, or "None" (also for one she archived since: it is no longer suggested).
    private var consentValue: String {
        consents.first { $0.formID == draft.suggestedConsentID }?.title
            ?? LocalizedStringResource("choice.none", defaultValue: "None").resolved(in: locale)
    }

    private func text(_ key: LocalizedStringResource) -> String {
        String(localized: key.localized(in: locale))
    }
}
