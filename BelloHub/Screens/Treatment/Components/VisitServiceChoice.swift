//
//  VisitServiceChoice.swift
//  BelloHub
//

import SwiftUI

/// "Which service was it?" before the fields, for a visit with no booking (D163, R9): the fields follow the service.
/// Her services with Edit and Delete as in the service's sheet, a new one, and going on without one.
struct VisitServiceChoice: View {
    @Bindable var viewModel: TreatmentFlowViewModel
    let onSkip: () -> Void

    @State private var addsService = false
    @State private var request: CatalogChoiceRequest?

    var body: some View {
        VStack(spacing: Spacing.lg) {
            EmptyState(icon: .scissors, title: "visitForm.service.ask", message: "visitForm.service.askDetail")
            ListCard(dividerInset: Spacing.md) {
                ForEach(Array(viewModel.services.enumerated()), id: \.element.id) { index, service in
                    row(service.name, identifier: "visitForm.service.\(index)") {
                        viewModel.selectService(service.id)
                    }
                    .contextMenu {
                        Button { request = .edit(service.id) } label: {
                            Label { Text("choice.action.edit") } icon: { Image(icon: .pencil) }
                        }
                        Button(role: .destructive) { request = .delete(service.id) } label: {
                            Label { Text("choice.action.delete") } icon: { Image(icon: .trash) }
                        }
                    }
                }
                Button { addsService = true } label: { AddRowLabel(title: "newAppointment.service.new") }
                    .padding(.horizontal, Spacing.md)
                    .accessibilityIdentifier("visitForm.service.newButton")
            }
            Button(action: onSkip) { Text("visitForm.service.skip") }
                .buttonStyle(.belloTertiary)
                .accessibilityIdentifier("visitForm.service.none")
        }
        .environment(\.isOnMist, false)
        .belloSheet(isPresented: $addsService) {
            NewServiceSheet { created in
                if !viewModel.services.contains(where: { $0.id == created.id }) { viewModel.services.append(created) }
                viewModel.selectService(created.id)
            }
        }
        .serviceChoiceActions($request, idPrefix: "visitForm.service") {
            Task { await viewModel.servicesDidChange() }
        }
    }

    private func row(_ title: String, identifier: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            ListRowContent(title: Text(verbatim: title), titleFont: Typography.body, accessories: [.chevron]) {
                EmptyView()
            }
            .padding(.horizontal, Spacing.md)
            .frame(minHeight: Spacing.gloveTarget)
            .contentShape(Rectangle())
        }
        .buttonStyle(ChoicePressStyle())
        .accessibilityIdentifier(identifier)
    }
}
