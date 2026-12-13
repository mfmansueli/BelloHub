//
//  VisitServiceSheet.swift
//  BelloHub
//

import SwiftUI

/// "Change" on the service row of the visit form (the approved prototype): what was done, which booking it was and
/// when, in one sheet. Her services to pick from (a visit with no booking), "New service", and Edit or Delete on each
/// by swipe or long press (PICK-2); the booking question when several of today's fit, or the booking it was linked to
/// with "Not this booking"; and the day and time, never in the future. The prototype put the day under "Change day and
/// time" of the visit's details; it stays here too, because a draft of an old visit needs its real day before it is
/// finalized (D129a). A tap already chooses and saves, so the sheet closes with the system X and has no ✓ (CV-DU3,
/// MR-R4), on the client's mist like the form under it.
struct VisitServiceSheet: View {
    @Bindable var viewModel: TreatmentFlowViewModel

    @Environment(\.dismiss) private var dismiss
    @Environment(\.locale) private var locale
    @Environment(ProfileService.self) private var profile
    @State private var addsService = false
    @State private var serviceRequest: CatalogChoiceRequest?

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: Spacing.xl) {
                    if viewModel.canPickService { services }
                    if viewModel.canChangeBooking, viewModel.bookingAutoLinked || !viewModel.bookingChoices.isEmpty {
                        booking
                    }
                    day
                }
                .padding(.horizontal, Spacing.gutter)
                .padding(.vertical, Spacing.md)
            }
            .onClientMist(viewModel.clientID)
            .navigationTitle(Text("visitForm.service"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(role: .close) { dismiss() }
                        .accessibilityIdentifier("visitService.closeButton")
                }
            }
        }
        .belloSheet(isPresented: $addsService) {
            NewServiceSheet { created in
                if !viewModel.services.contains(where: { $0.id == created.id }) { viewModel.services.append(created) }
                viewModel.selectService(created.id)
            }
        }
        .serviceChoiceActions($serviceRequest, idPrefix: "visitForm.service") {
            Task { await viewModel.servicesDidChange() }
        }
    }

    // MARK: - Sections

    private var services: some View {
        VStack(alignment: .leading, spacing: Spacing.row) {
            // Her services in the blocks of the Services screen (D182), with a title once there are two or more.
            ForEach(blocks) { block in
                if ServiceCategoryBlocks.showsTitles(blocks) {
                    Text(verbatim: block.categoryName ?? LocalizedStringResource("services.block.uncategorized")
                        .resolved(in: locale))
                    .font(Typography.metaStrong).foregroundStyle(Palette.ink2)
                    .accessibilityAddTraits(.isHeader)
                }
                ListCard(dividerInset: Spacing.md) {
                    ForEach(block.services) { service in serviceRows(service) }
                }
            }
            ListCard(dividerInset: Spacing.md) {
                radio(title: viewModel.names.serviceFallback, isOn: viewModel.service == nil,
                      identifier: "visitForm.service.none") { viewModel.selectService(nil) }
                Button { addsService = true } label: { AddRowLabel(title: "newAppointment.service.new") }
                    .padding(.horizontal, Spacing.md)
                    .accessibilityIdentifier("visitForm.service.newButton")
            }
            FooterNote(text: "visitService.footnote", icon: .info)
        }
    }

    @ViewBuilder
    private var booking: some View {
        VStack(alignment: .leading, spacing: Spacing.row) {
            Text("treatmentFlow.booking.question").font(Typography.metaStrong).foregroundStyle(Palette.ink2)
                .accessibilityAddTraits(.isHeader)
            ListCard(dividerInset: Spacing.md) {
                if viewModel.bookingAutoLinked, let linked = viewModel.appointment {
                    radio(title: label(linked), isOn: true, identifier: "treatmentFlow.booking.linked") {}
                    radio(title: noneText, isOn: false, identifier: "treatmentFlow.booking.unlink") {
                        viewModel.chooseBooking(nil)
                    }
                } else {
                    ForEach(viewModel.bookingChoices) { choice in
                        radio(title: label(choice), isOn: false,
                              identifier: "treatmentFlow.booking.choice.\(choice.id.uuidString)") {
                            viewModel.chooseBooking(choice)
                        }
                    }
                    radio(title: noneText, isOn: false, identifier: "treatmentFlow.booking.none") {
                        viewModel.chooseBooking(nil)
                    }
                }
            }
        }
    }

    private var day: some View {
        VStack(alignment: .leading, spacing: Spacing.row) {
            Text("visitForm.date").font(Typography.metaStrong).foregroundStyle(Palette.ink2)
                .accessibilityAddTraits(.isHeader)
            DatePicker(
                selection: Binding(get: { viewModel.performedAt }, set: { viewModel.setPerformedAt($0) }),
                in: ...viewModel.now(), displayedComponents: [.date, .hourAndMinute]
            ) {
                Text("visitForm.date")
            }
            .labelsHidden()
            .datePickerStyle(.graphical)
            .tint(Palette.roseText)
            .disabled(viewModel.isLocked)
            .padding(Spacing.sm)
            .belloCard()
            .accessibilityIdentifier("visitForm.date")
        }
    }

    // MARK: - Parts

    private var blocks: [ServiceCategoryBlock] {
        ServiceCategoryBlocks.blocks(of: viewModel.services, order: profile.profile?.categoryOrder)
    }

    /// A service, and under it its options once it is the chosen one (D183): radios for "Just one", check marks for
    /// "One or more".
    @ViewBuilder
    private func serviceRows(_ service: Service) -> some View {
        let index = viewModel.services.firstIndex { $0.id == service.id } ?? 0
        radio(title: service.name, isOn: viewModel.service?.id == service.id,
              identifier: "visitForm.service.\(index)") { viewModel.selectService(service.id) }
            .contextMenu {
                Button { serviceRequest = .edit(service.id) } label: {
                    Label { Text("choice.action.edit") } icon: { Image(icon: .pencil) }
                }
                Button(role: .destructive) { serviceRequest = .delete(service.id) } label: {
                    Label { Text("choice.action.delete") } icon: { Image(icon: .trash) }
                }
            }
        if viewModel.service?.id == service.id {
            ForEach(Array(ServiceOptionRules.options(of: service).enumerated()), id: \.element.id) { offset, option in
                radio(title: option.name, isOn: viewModel.serviceOptionIDs.contains(option.id),
                      identifier: "visitForm.service.option.\(offset)") { viewModel.toggleServiceOption(option.id) }
                    .padding(.leading, Spacing.lg)
            }
        }
    }

    private func radio(title: String, isOn: Bool, identifier: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            ListRowContent(title: Text(verbatim: title), titleFont: Typography.body,
                           accessories: isOn ? [.check] : []) { EmptyView() }
                .padding(.horizontal, Spacing.md)
                .frame(minHeight: Spacing.gloveTarget)
                .contentShape(Rectangle())
        }
        .buttonStyle(ChoicePressStyle())
        .accessibilityAddTraits(isOn ? .isSelected : [])
        .accessibilityIdentifier(identifier)
    }

    private var noneText: String {
        LocalizedStringResource("treatmentFlow.booking.none").resolved(in: locale)
    }

    /// "15:00 · Glow facial".
    private func label(_ booking: Appointment) -> String {
        "\(BidiIsolate.wrapLeftToRight(viewModel.formatters.time(booking.startsAt))) · "
            + BidiIsolate.wrap(booking.serviceName)
    }
}
