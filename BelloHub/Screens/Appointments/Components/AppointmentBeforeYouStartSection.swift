//
//  AppointmentBeforeYouStartSection.swift
//  BelloHub
//

import SwiftUI

/// "Before you start" on the appointment screen, while the visit still holds its time (D127, which deleted the sheet of
/// the same name): the note she left for today on the last visit, her photo reminder for the service (level 1) and the
/// pre-visit checks, whose lines carry their own steps. It informs and never blocks (D16). Her allergies, sensitivities
/// and important note are above it, in the client header.
struct AppointmentBeforeYouStartSection: View {
    let checklist: PreVisitChecklist
    let serviceName: String
    let showsPhotoReminder: Bool
    let formatters: Formatters
    let now: Date
    let onRecord: (ClientHealthStart) -> Void
    /// Nil when it is not time to ask for the health form (`HealthFormRequestRule`).
    let onSendHealthForm: (() -> Void)?
    /// False while the summary above already offers to send the form (9E).
    var showsHealthForm = true
    let onOpenHealth: () -> Void
    @Environment(\.locale) private var locale

    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.sm) {
            SectionHeader("appointment.beforeYouStart", placement: .inline)
            if showsPhotoReminder {
                StatusLine(text: Text(spoken: LocalizedStringResource(
                    "appointment.photoReminder",
                    defaultValue: "Take the before and after photos. You set this reminder for \(serviceName)."
                ), locale: locale), icon: .camera)
                .accessibilityIdentifier("appointment.photoReminder")
            }
            PreVisitChecksCard(
                checklist: checklist, serviceName: serviceName, formatters: formatters, now: now,
                onRecord: onRecord, onSendHealthForm: onSendHealthForm, showsHealthForm: showsHealthForm,
                onOpenHealth: onOpenHealth
            )
        }
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("appointment.beforeYouStart")
    }
}
