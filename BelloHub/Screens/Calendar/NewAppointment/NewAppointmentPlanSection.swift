//
//  NewAppointmentPlanSection.swift
//  BelloHub
//

import SwiftUI

/// "Part of a plan" on New appointment (D62-9): shown only when the chosen client has a treatment plan running. A
/// native menu picker with "Not part of a plan" first; each plan says which session this visit would be.
struct NewAppointmentPlanSection: View {
    @Bindable var viewModel: NewAppointmentViewModel
    @Environment(\.locale) private var locale

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            SectionHeader(title: "newAppointment.section.plan")
            Picker(selection: selection) {
                Text("newAppointment.plan.none").tag(UUID?.none)
                ForEach(viewModel.planChoices) { choice in
                    Text(verbatim: label(choice)).tag(UUID?.some(choice.id))
                }
            } label: {
                Text("newAppointment.section.plan")
            }
            .pickerStyle(.menu)
            .labelsHidden()
            .tint(Palette.ink)
            .frame(maxWidth: .infinity, minHeight: Spacing.touchTarget, alignment: .leading)
            .padding(.horizontal, Spacing.md)
            .belloCard(cornerRadius: Radius.tile)
            .accessibilityIdentifier("newAppointment.planPicker")
        }
    }

    private var selection: Binding<UUID?> {
        Binding(get: { viewModel.chosenPlanID }, set: { viewModel.selectPlan($0) })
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
