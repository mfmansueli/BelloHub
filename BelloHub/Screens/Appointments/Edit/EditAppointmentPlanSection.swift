//
//  EditAppointmentPlanSection.swift
//  BelloHub
//

import SwiftUI

/// "Part of a plan" on Edit appointment (D62-9, FT-02): the same native picker as New appointment, "No plan" first,
/// each plan with the session this visit is. Shown only when the client has a plan running, or the visit is in one.
/// The link stays on the iPhone; the booking page never hears of plans.
struct EditAppointmentPlanSection: View {
    @Bindable var viewModel: EditAppointmentViewModel
    @Environment(\.locale) private var locale

    var body: some View {
        if !viewModel.planChoices.isEmpty {
            Section {
                // The shared menu row, as on New appointment: the system picker drew the chosen plan itself, so
                // VoiceOver read its " · " and isolates (W8 audit); MenuRow says the value through SpokenLabel.
                MenuRow(title: "newAppointment.section.plan", selection: $viewModel.sessionPlanID, value: chosenLabel) {
                    Text("newAppointment.plan.none").tag(UUID?.none)
                        .accessibilityIdentifier("appointmentEdit.plan.none")
                    ForEach(viewModel.planChoices) { choice in
                        Text(spoken: label(choice), locale: locale).tag(UUID?.some(choice.id))
                    }
                }
                .accessibilityIdentifier("appointmentEdit.planPicker")
            }
            .listRowBackground(Palette.surface)
        }
    }

    private var chosenLabel: String {
        guard let choice = viewModel.planChoices.first(where: { $0.id == viewModel.sessionPlanID }) else {
            return LocalizedStringResource("newAppointment.plan.none").resolved(in: locale)
        }
        return label(choice)
    }

    /// "Legs, spring · session 3 of 6".
    private func label(_ choice: SessionPlanChoice) -> String {
        let name = choice.plan.title
        let session = viewModel.session(in: choice)
        let total = choice.progress.totalSessions
        return LocalizedStringResource(
            "newAppointment.plan.option", defaultValue: "\(name) · session \(session) of \(total)"
        ).resolved(in: locale)
    }
}
