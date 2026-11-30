//
//  VisitDetailsCard.swift
//  BelloHub
//

import SwiftUI

/// Who, what and when: the client, the service (chosen here for a visit with no appointment) and the real day and
/// time of the treatment, which can be earlier than today when she writes an old visit. A future time is not offered.
struct VisitDetailsCard: View {
    @Bindable var viewModel: TreatmentFlowViewModel
    /// "New service" on the pushed list (D108).
    @State private var addsService = false
    /// Edit or Delete asked on a row of the service list (PICK-2).
    @State private var serviceRequest: CatalogChoiceRequest?
    /// The client's record, opened from the header over the flow, so the draft stays where it is.
    @State private var showsRecord = false

    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.md) {
            ClientSummaryHeader(
                name: viewModel.client?.name ?? "", clientID: viewModel.clientID,
                important: viewModel.client.map { ImportantToKnow($0) }
                    ?? ImportantToKnow(allergies: [], sensitivities: [], note: nil),
                style: .embedded, onOpen: viewModel.client == nil ? nil : { showsRecord = true },
                identifier: "visitForm.client"
            )
            .belloSheet(isPresented: $showsRecord) {
                NavigationStack {
                    ClientRecordScreen(clientID: viewModel.clientID)
                        .toolbar {
                            ToolbarItem(placement: .cancellationAction) {
                                Button(role: .close) { showsRecord = false }
                                    .accessibilityIdentifier("visitForm.client.close")
                            }
                        }
                }
            }
            service
            DatePicker(
                selection: Binding(get: { viewModel.performedAt }, set: { viewModel.setPerformedAt($0) }),
                in: ...Date(), displayedComponents: [.date, .hourAndMinute]
            ) {
                Text("visitForm.date").font(Typography.meta).foregroundStyle(Palette.ink2)
            }
            .tint(Palette.roseText)
            .disabled(viewModel.isLocked)
            .accessibilityIdentifier("visitForm.date")
        }
        .padding(Spacing.md)
        .frame(maxWidth: .infinity, alignment: .leading)
        .belloCard()
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("treatmentFlow.visitCard")
    }

    /// The appointment's service is fixed; a visit without one picks from her services (or keeps the generic name).
    @ViewBuilder
    private var service: some View {
        if viewModel.appointment != nil || viewModel.services.isEmpty || viewModel.isLocked {
            // Side by side only while both fit whole; otherwise the service under its label (ROW-1).
            LabelValueLayout {
                Text("visitForm.service").font(Typography.meta).foregroundStyle(Palette.ink2)
                    .fixedSize(horizontal: false, vertical: true)
                Text(verbatim: viewModel.serviceName).font(Typography.body).foregroundStyle(Palette.ink)
                    .multilineTextAlignment(.leading)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .frame(maxWidth: .infinity, minHeight: Spacing.touchTarget, alignment: .leading)
            .accessibilityElement(children: .combine)
            .accessibilityIdentifier("visitForm.service")
        } else {
            // D108: one row at the flow's glove size (56 pt) that pushes her services, "New service" first.
            ChoiceLink(
                title: LocalizedStringResource("visitForm.service"),
                value: viewModel.service?.name ?? viewModel.names.serviceFallback,
                identifier: "visitForm.servicePicker", padsEdges: false
            ) { serviceList }
            .belloSheet(isPresented: $addsService) {
                NewServiceSheet { created in
                    if !viewModel.services.contains(where: { $0.id == created.id }) {
                        viewModel.services.append(created)
                    }
                    viewModel.selectService(created.id)
                }
            }
        }
    }

    private var serviceList: some View {
        ChoiceListView(
            title: LocalizedStringResource("newAppointment.serviceList.title", defaultValue: "Choose service"),
            options: viewModel.services.map { ChoiceOption(id: $0.id, title: $0.name, isEditable: true) },
            selection: .single(Binding(get: { viewModel.service?.id }, set: { viewModel.selectService($0) })),
            idPrefix: "visitForm.service",
            // No service of hers: the visit keeps the generic name ("Treatment").
            noneTitle: viewModel.names.serviceFallback,
            addTitle: "newAppointment.service.new",
            onAdd: { addsService = true },
            onEdit: { serviceRequest = .edit($0) },
            onDelete: { serviceRequest = .delete($0) }
        )
        .serviceChoiceActions($serviceRequest, idPrefix: "visitForm.service") {
            Task { await viewModel.servicesDidChange() }
        }
    }
}
