//
//  NewAppointmentServiceCard.swift
//  BelloHub
//

import SwiftUI

/// What the visit is (D108): one card of rows. Service and Add-ons push their lists ("New service" and "New add-on"
/// first, a new one comes back chosen); the visit type, three fixed options, is the native menu; the total duration
/// closes the card.
struct NewAppointmentServiceCard: View {
    @Bindable var viewModel: NewAppointmentViewModel
    let formatters: Formatters
    let onNewService: () -> Void
    let onNewAddOn: () -> Void

    @Environment(\.locale) private var locale

    var body: some View {
        ListCard(dividerInset: Spacing.md) {
            ChoiceLink(
                title: LocalizedStringResource("newAppointment.section.service"),
                value: viewModel.selectedService?.name,
                identifier: "newAppointment.serviceRow"
            ) { serviceList }
            if !viewModel.addOns.isEmpty {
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
        }
    }

    // MARK: - Parts

    private var durationRow: some View {
        VStack(alignment: .leading, spacing: Spacing.xs) {
            // Side by side only while both fit whole; otherwise the length under its label (ROW-1).
            LabelValueLayout {
                Text("newAppointment.duration").font(Typography.bodyStrong).foregroundStyle(Palette.ink)
                    .fixedSize(horizontal: false, vertical: true)
                Text(verbatim: formatters.duration(minutes: viewModel.totalMinutes))
                    .font(Typography.body).foregroundStyle(Palette.ink2)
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

    private var serviceList: some View {
        ChoiceListView(
            title: LocalizedStringResource("newAppointment.serviceList.title", defaultValue: "Choose service"),
            options: viewModel.services.map {
                ChoiceOption(id: $0.id, title: $0.name, subtitle: formatters.duration(minutes: $0.durationMinutes))
            },
            selection: .single(Binding(
                get: { viewModel.serviceID },
                set: { id in if let id { viewModel.selectService(id) } }
            )),
            idPrefix: "newAppointment.service",
            addTitle: "newAppointment.service.new",
            onAdd: onNewService,
            emptyIcon: .sparkle,
            emptyTitle: "newAppointment.serviceList.empty.title",
            emptyMessage: "newAppointment.serviceList.empty.message",
            isLoading: !viewModel.hasLoaded,
            errorMessage: viewModel.errorMessage,
            retry: viewModel.load
        )
    }

    private var addOnList: some View {
        ChoiceListView(
            title: LocalizedStringResource("newAppointment.section.addOns"),
            options: viewModel.addOns.map {
                ChoiceOption(id: $0.id, title: $0.name, subtitle: "+ \(formatters.minutes($0.minutes))")
            },
            selection: .multiple(Binding(get: { viewModel.addOnIDs }, set: { viewModel.setAddOns($0) })),
            idPrefix: "newAppointment.addOn",
            addTitle: "addOns.new",
            onAdd: onNewAddOn,
            isLoading: !viewModel.hasLoaded,
            errorMessage: viewModel.errorMessage,
            retry: viewModel.load
        )
    }
}
