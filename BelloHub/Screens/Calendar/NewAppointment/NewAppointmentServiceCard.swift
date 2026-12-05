//
//  NewAppointmentServiceCard.swift
//  BelloHub
//

import SwiftUI

/// What is booked (D108): one card of rows. The plan, when the client has one; Service and Add-ons push their lists
/// ("New service" and "New add-on" first, a new one comes back chosen; her own rows offer Edit and Delete, PICK-2); the
/// visit type, three fixed options, is the native menu; then the total duration and the guests, who make it longer
/// (D170).
struct NewAppointmentServiceCard: View {
    @Bindable var viewModel: NewAppointmentViewModel
    let formatters: Formatters
    let onNewService: () -> Void
    let onNewAddOn: () -> Void

    /// Edit or Delete asked on a row of the service list (PICK-2).
    @State private var serviceRequest: CatalogChoiceRequest?
    /// Edit or Delete asked on a row of the add-on list (PICK-2).
    @State private var addOnRequest: CatalogChoiceRequest?
    @Environment(\.locale) private var locale

    var body: some View {
        ListCard(dividerInset: Spacing.md) {
            if !viewModel.planChoices.isEmpty { NewAppointmentPlanRow(viewModel: viewModel) }
            ChoiceLink(
                title: LocalizedStringResource("newAppointment.section.service"),
                value: viewModel.selectedService.map {
                    ServiceChooserRules.summary(of: $0, options: viewModel.optionIDs)
                },
                identifier: "newAppointment.serviceRow"
            ) { serviceList }
            if viewModel.needsOptions {
                Text("newAppointment.service.chooseOptions")
                    .font(Typography.footnote).foregroundStyle(Palette.coralText)
                    .padding(.horizontal, Spacing.md).padding(.bottom, Spacing.sm)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .accessibilityIdentifier("newAppointment.service.chooseOptions")
            }
            if !viewModel.offeredAddOns.isEmpty {
                ChoiceLink(
                    title: LocalizedStringResource("newAppointment.section.addOns"),
                    value: ChoiceSummary.make(viewModel.chosenAddOns.map(\.name)).text(locale: locale) { count in
                        LocalizedStringResource("newAppointment.addOns.count", defaultValue: "\(count) add-ons")
                    },
                    placeholder: LocalizedStringResource("choice.none", defaultValue: "None"),
                    identifier: "newAppointment.addOnsRow"
                ) { addOnList }
            }
            MenuRow(
                title: LocalizedStringResource("newAppointment.section.visitType"),
                selection: $viewModel.visitType,
                value: viewModel.visitType.schedulingTitle.resolved(in: locale)
            ) {
                ForEach(VisitType.allCases, id: \.self) { type in
                    Text(type.schedulingTitle.localized(in: locale)).tag(type)
                }
            }
            .padding(.horizontal, Spacing.md)
            .accessibilityIdentifier("newAppointment.visitTypePicker")
            durationRow
            NewAppointmentGuestRows(
                names: viewModel.guestNames, canAdd: viewModel.canAddGuest, onAdd: viewModel.addGuest,
                onRename: viewModel.setGuestName, onRemove: viewModel.removeGuest
            )
        }
        .environment(\.isOnMist, false)
    }

    // MARK: - Parts

    private var durationRow: some View {
        VStack(alignment: .leading, spacing: Spacing.xs) {
            LabeledValueRow("newAppointment.duration", style: .setting, placement: .inset) {
                Text(verbatim: formatters.duration(minutes: viewModel.totalMinutes))
                    .motionNumber(viewModel.totalMinutes)
                    .accessibilityIdentifier("newAppointment.durationValue")
            }
            if viewModel.exceedsMaximumDuration {
                Text("newAppointment.duration.tooLong")
                    .font(Typography.footnote).foregroundStyle(Palette.coralText)
                    .accessibilityIdentifier("newAppointment.durationTooLong")
            }
        }
        .padding(.horizontal, Spacing.md)
        .frame(minHeight: 56)
        .accessibilityElement(children: .combine)
    }

    /// The shared chooser (D182, D183): her blocks, and a service's options right after it is chosen.
    private var serviceList: some View {
        ServiceChooserList(
            services: viewModel.services, order: viewModel.profileService.profile?.categoryOrder,
            chosenID: viewModel.serviceID, chosenOptions: viewModel.optionIDs, formatters: formatters,
            idPrefix: "newAppointment.service", onAdd: onNewService, isLoading: !viewModel.hasLoaded,
            errorMessage: viewModel.errorMessage, retry: viewModel.load,
            onEdit: { serviceRequest = .edit($0) }, onDelete: { serviceRequest = .delete($0) },
            onChoose: { id, options in viewModel.selectService(id, options: options) }
        )
        // Read again after an edit or a deletion: a chosen service that is gone or switched off is dropped.
        .serviceChoiceActions($serviceRequest, idPrefix: "newAppointment.service") {
            Task { await viewModel.servicesDidChange() }
        }
    }

    private var addOnList: some View {
        ChoiceListView(
            title: LocalizedStringResource("newAppointment.section.addOns"),
            options: viewModel.offeredAddOns.map {
                ChoiceOption(
                    id: $0.id, title: $0.name, subtitle: "+ \(formatters.minutes($0.minutes))", isEditable: true
                )
            },
            selection: .multiple(Binding(get: { viewModel.addOnIDs }, set: { viewModel.setAddOns($0) })),
            idPrefix: "newAppointment.addOn",
            addTitle: "addOns.new",
            onAdd: onNewAddOn,
            isLoading: !viewModel.hasLoaded,
            errorMessage: viewModel.errorMessage,
            retry: viewModel.load,
            onEdit: { addOnRequest = .edit($0) },
            onDelete: { addOnRequest = .delete($0) }
        )
        // Read again after an edit or a deletion: an add-on that is gone or switched off leaves the visit.
        .addOnChoiceActions($addOnRequest, idPrefix: "newAppointment.addOn") {
            Task { await viewModel.addOnsDidChange() }
        }
    }
}
