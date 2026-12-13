//
//  NewAppointmentPlanRow.swift
//  BelloHub
//

import SwiftUI

/// "Part of a plan" on New appointment (D62-9), the first row of the card of what is booked: there only while the
/// chosen client has a treatment plan running. A native menu picker with "No plan" first; each plan says which session
/// this visit would be.
struct NewAppointmentPlanRow: View {
    @Bindable var viewModel: NewAppointmentViewModel
    @Environment(\.locale) private var locale

    var body: some View {
        // The shared menu row (ROW-1): a long plan name wraps instead of being cut.
        MenuRow(title: "newAppointment.section.plan", selection: selection, value: chosenLabel) {
            Text("newAppointment.plan.none").tag(UUID?.none)
            ForEach(viewModel.planChoices) { choice in
                // Spoken without the plan name's isolates and the " · ", as on Edit appointment (W8 audit).
                Text(spoken: label(choice), locale: locale).tag(UUID?.some(choice.id))
            }
        }
        .padding(.horizontal, Spacing.md)
        .accessibilityIdentifier("newAppointment.planPicker")
    }

    private var selection: Binding<UUID?> {
        Binding(get: { viewModel.chosenPlanID }, set: { viewModel.selectPlan($0) })
    }

    private var chosenLabel: String {
        guard let choice = viewModel.planChoices.first(where: { $0.id == viewModel.chosenPlanID }) else {
            return LocalizedStringResource("newAppointment.plan.none").resolved(in: locale)
        }
        return label(choice)
    }

    /// "Legs, spring · session 3 of 6".
    private func label(_ choice: SessionPlanChoice) -> String {
        let name = choice.plan.title
        let session = choice.nextSession
        let total = choice.progress.totalSessions
        return LocalizedStringResource(
            "newAppointment.plan.option", defaultValue: "\(name) · session \(session) of \(total)"
        ).resolved(in: locale)
    }
}
