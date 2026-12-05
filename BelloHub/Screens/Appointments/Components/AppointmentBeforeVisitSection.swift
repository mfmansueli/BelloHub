//
//  AppointmentBeforeVisitSection.swift
//  BelloHub
//

import SwiftUI

/// The summary on the appointment (boards 9C to 9F), with the one step it can offer: the health form on a first visit,
/// or the notes of a last visit that has none.
struct AppointmentBeforeVisitSection: View {
    let summary: BeforeVisitSummary
    let firstName: String
    let formatters: Formatters
    let now: Date
    let onOpenAbout: () -> Void
    let onOpenVisit: (VisitSummary) -> Void
    let onNoteVisit: (Appointment) -> Void
    /// Nil when it is not time to ask for the health form.
    let onSendHealthForm: (() -> Void)?
    @Environment(\.locale) private var locale
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    /// The last visit, when nothing was written about it.
    private var unwritten: Appointment? {
        if case .unwritten(let booking) = summary.last.first { booking } else { nil }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.row) {
            BeforeVisitCard(
                summary: summary, firstName: firstName, formatters: formatters, now: now,
                identifier: "appointment.beforeVisit", onOpenAbout: onOpenAbout, onOpenLast: open
            )
            if let unwritten {
                Button { onNoteVisit(unwritten) } label: {
                    Label { Text("beforeVisit.noteThatDay") } icon: { Image(icon: .register) }
                }
                .buttonStyle(.belloSecondary)
                .accessibilityIdentifier("appointment.beforeVisit.noteButton")
            } else if summary.isFirstTime, let onSendHealthForm {
                Button(action: onSendHealthForm) {
                    // No icon at the accessibility sizes: the longest word needs the whole width.
                    if dynamicTypeSize.isAccessibilitySize {
                        Text("appointment.sendHealthForm")
                    } else {
                        Label { Text("appointment.sendHealthForm") } icon: { Image(icon: .document) }
                    }
                }
                .buttonStyle(.belloSecondary)
                .accessibilityIdentifier("appointment.sendHealthFormButton")
                Text(spoken: LocalizedStringResource(
                    "beforeVisit.answersAppear", defaultValue: "\(firstName)'s answers show here."
                ), locale: locale)
                .font(Typography.footnote)
                .foregroundStyle(Palette.ink2)
                .frame(maxWidth: .infinity)
                .multilineTextAlignment(.center)
            }
        }
    }

    private func open(_ last: BeforeVisitSummary.LastTime) {
        switch last {
        case .written(let visit): onOpenVisit(visit)
        case .unwritten(let booking): onNoteVisit(booking)
        }
    }
}
