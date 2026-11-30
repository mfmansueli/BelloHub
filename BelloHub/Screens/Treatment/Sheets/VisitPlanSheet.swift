//
//  VisitPlanSheet.swift
//  BelloHub
//

import SwiftUI

/// "Change" on the plan row of the visit form (D62-9, the approved prototype): the client's plans, each with the
/// session this visit would be, and "No plan". Picking one closes the sheet.
struct VisitPlanSheet: View {
    @Bindable var viewModel: TreatmentFlowViewModel

    @Environment(\.dismiss) private var dismiss
    @Environment(\.locale) private var locale

    var body: some View {
        NavigationStack {
            ScrollView {
                ListCard(dividerInset: Spacing.md) {
                    ForEach(viewModel.planChoices) { choice in
                        row(title: choice.plan.title, subtitle: viewModel.sessionText(choice),
                            isOn: viewModel.sessionPlanID == choice.id,
                            identifier: "visitForm.plan.\(choice.id.uuidString)") { pick(choice.id) }
                    }
                    row(title: LocalizedStringResource("visitForm.plan.none").resolved(in: locale), subtitle: nil,
                        isOn: viewModel.sessionPlanID == nil, identifier: "visitForm.plan.none") { pick(nil) }
                }
                .padding(.horizontal, Spacing.gutter)
                .padding(.vertical, Spacing.md)
            }
            .background(Palette.bg)
            .navigationTitle(Text("visitForm.plan.title"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(role: .close) { dismiss() }
                        .accessibilityIdentifier("visitForm.plan.closeButton")
                }
            }
        }
        .presentationDetents([.medium, .large])
    }

    private func pick(_ id: UUID?) {
        viewModel.selectPlan(id)
        dismiss()
    }

    private func row(
        title: String, subtitle: String?, isOn: Bool, identifier: String, action: @escaping () -> Void
    ) -> some View {
        Button(action: action) {
            ListRowContent(title: Text(verbatim: title), accessories: isOn ? [.check] : []) {
                if let subtitle { Text(verbatim: subtitle) }
            }
            .padding(.horizontal, Spacing.md)
            .padding(.vertical, Spacing.row)
            .frame(minHeight: Spacing.gloveTarget)
            .contentShape(Rectangle())
        }
        .buttonStyle(ChoicePressStyle())
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(isOn ? [.isButton, .isSelected] : .isButton)
        .accessibilityIdentifier(identifier)
    }
}
