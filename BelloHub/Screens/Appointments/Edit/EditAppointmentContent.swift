//
//  EditAppointmentContent.swift
//  BelloHub
//

import SwiftUI

/// The body of the Edit appointment sheet: a native form with the service, the add-ons, the guests, the treatment plan
/// (when the client has one), the time (changed in Reschedule) and her private note. On a visit the booking page
/// holds, a new service, add-ons or number of guests reach the server too (`updateBookingByOwner`); guest names stay on
/// the phone (D48).
/// A longer visit that runs into another one is said before Save, which then stays off.
struct EditAppointmentContent: View {
    @State private var viewModel: EditAppointmentViewModel
    private let settings: CalendarSettings
    private let onChangeTime: () -> Void

    /// "New service" and "New add-on" on the pushed lists (D108).
    @State private var addsService = false
    @State private var addsAddOn = false
    /// Edit or Delete asked on a row of the service list (PICK-2).
    @State private var serviceRequest: CatalogChoiceRequest?
    /// Edit or Delete asked on a row of the add-on list (PICK-2).
    @State private var addOnRequest: CatalogChoiceRequest?
    @Environment(\.dismiss) private var dismiss
    @Environment(\.locale) private var locale

    init(viewModel: EditAppointmentViewModel, settings: CalendarSettings, onChangeTime: @escaping () -> Void) {
        _viewModel = State(initialValue: viewModel)
        self.settings = settings
        self.onChangeTime = onChangeTime
    }

    private var formatters: Formatters { settings.formatters(locale: locale) }

    var body: some View {
        NavigationStack {
            Group {
                switch viewModel.phase {
                case .loading:
                    ProgressView().frame(maxWidth: .infinity, maxHeight: .infinity)
                        .accessibilityIdentifier("appointmentEdit.loading")
                case .notFound: message(viewModel.errorMessage.map { Text(verbatim: $0) }
                    ?? Text("appointmentEdit.notFound"), identifier: "appointmentEdit.notFound")
                case .closed: message(Text("appointmentEdit.closed"), identifier: "appointmentEdit.closed")
                case .editing: form
                }
            }
            .onClientMist(viewModel.appointment?.clientID)
            .navigationTitle(Text("appointmentEdit.title"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar { toolbar }
            .belloSheet(isPresented: $addsService) {
                NewServiceSheet { viewModel.serviceWasCreated($0) }
            }
            .belloSheet(isPresented: $addsAddOn) {
                NewAddOnSheet { viewModel.addOnWasCreated($0) }
            }
        }
        .task { await viewModel.loadAsync() }
        .onChange(of: viewModel.didSave) { _, saved in if saved { dismiss() } }
        .alert(Text("appointment.error.actionTitle"), isPresented: saveFailed) {
            Button(role: .cancel) {} label: { Text("common.close") }
        } message: {
            Text(verbatim: viewModel.saveErrorMessage ?? "")
        }
    }

    @ToolbarContentBuilder
    private var toolbar: some ToolbarContent {
        ToolbarItem(placement: .cancellationAction) {
            Button(role: .cancel) { dismiss() }
                .accessibilityIdentifier("appointmentEdit.cancelButton")
                .keyboardShortcut(.cancelAction)
        }
        if viewModel.phase == .editing {
            ToolbarItem(placement: .confirmationAction) {
                ToolbarConfirmButton { viewModel.save() }
                    .disabled(!viewModel.canSave)
                    .accessibilityIdentifier("appointmentEdit.saveButton")
            }
        }
    }

    // MARK: - Form

    private var form: some View {
        Form {
            serviceSection
            addOnsSection
            guestsSection
            EditAppointmentPlanSection(viewModel: viewModel)
            timeSection
            noteSection
        }
        .scrollContentBackground(.hidden)
        // The rows are a surface of their own; only the titles and the notes between them stand on the mist.
        .environment(\.isOnMist, false)
        .accessibilityIdentifier("appointmentEdit.form")
    }

    private var serviceSection: some View {
        Section {
            if viewModel.canChangeService {
                // D108: one row that pushes the list of her services, "New service" first.
                ChoiceLink(
                    title: LocalizedStringResource("appointmentEdit.service"), value: chosenServiceName,
                    identifier: "appointmentEdit.servicePicker", isListRow: true
                ) { serviceList }
            } else if let current = viewModel.appointment {
                LabeledContent {
                    Text(verbatim: current.serviceName)
                } label: {
                    Text("appointmentEdit.service")
                }
                .accessibilityElement(children: .combine)
                .accessibilityIdentifier("appointmentEdit.serviceLocked")
            }
            if let preview = viewModel.preview {
                LabeledContent {
                    Text(verbatim: formatters.duration(minutes: preview.totalMinutes))
                } label: {
                    Text("appointmentEdit.length")
                }
                .accessibilityElement(children: .combine)
                .accessibilityIdentifier("appointmentEdit.length")
            }
            if !viewModel.overlaps.isEmpty {
                InlineNotice(style: .warning, title: "appointmentEdit.overlap")
                    .listRowBackground(Color.clear)
                    .accessibilityIdentifier("appointmentEdit.overlap")
            }
        } footer: {
            if viewModel.canChangeService, viewModel.appointment?.bookingID != nil {
                // WORK-07: the booking page holds this visit; a new service, add-ons or guests reach it.
                Text("appointmentEdit.service.onPage").foregroundStyle(Palette.ink2)
                    .accessibilityIdentifier("appointmentEdit.service.onPage")
            }
        }
        .listRowBackground(Palette.surface)
    }

    /// The add-ons she can tick, or the ones a link visit was booked with.
    private var showsAddOns: Bool {
        viewModel.canChangeExtras ? !viewModel.availableAddOns.isEmpty : !(viewModel.appointment?.addOns ?? []).isEmpty
    }

    @ViewBuilder
    private var addOnsSection: some View {
        if showsAddOns {
            Section {
                if viewModel.canChangeExtras {
                    // D108: one row with a short summary; the add-ons are ticked on their own list.
                    ChoiceLink(
                        title: LocalizedStringResource("newAppointment.section.addOns"), value: chosenAddOnsSummary,
                        placeholder: LocalizedStringResource("choice.none", defaultValue: "None"),
                        identifier: "appointmentEdit.addOnsRow", isListRow: true
                    ) { addOnList }
                } else {
                    ForEach(viewModel.appointment?.addOns ?? [], id: \.addOnID) { addOn in
                        LabeledContent {
                            Text(verbatim: "+ \(formatters.minutes(addOn.minutes))")
                        } label: {
                            Text(verbatim: addOn.name)
                        }
                        .accessibilityElement(children: .combine)
                    }
                }
            } header: {
                Text("newAppointment.section.addOns").foregroundStyle(Palette.ink2)
            }
            .listRowBackground(Palette.surface)
        }
    }

    @ViewBuilder
    private var guestsSection: some View {
        if viewModel.canChangeExtras || !viewModel.guestNames.isEmpty {
            Section {
                ForEach(viewModel.guestNames.indices, id: \.self) { index in
                    HStack(spacing: Spacing.sm) {
                        TextField(
                            text: Binding(
                                get: { guestName(at: index) },
                                set: { viewModel.renameGuest($0, at: index) }
                            ),
                            prompt: Text("newAppointment.guests.name")
                        ) { Text("newAppointment.guests.name") }
                            .accessibilityIdentifier("appointmentEdit.guestField.\(index)")
                        if viewModel.canChangeExtras {
                            Button { viewModel.removeGuest(at: index) } label: {
                                Image(icon: .close)
                                    .iconFont(15, weight: .semibold).foregroundStyle(Palette.ink)
                                    .frame(width: Spacing.touchTarget, height: Spacing.touchTarget)
                            }
                            .buttonStyle(.borderless)
                            .accessibilityLabel(Text("newAppointment.guests.remove"))
                            // Voice Control: the full name, then the short word she is likely to say (P4).
                            .accessibilityInputLabels([Text("newAppointment.guests.remove"), Text("common.remove")])
                            .accessibilityIdentifier("appointmentEdit.removeGuest.\(index)")
                        }
                    }
                }
                if viewModel.canAddGuest {
                    Button { viewModel.addGuest() } label: { AddRowLabel(title: "newAppointment.guests.add") }
                        .buttonStyle(.belloRow)
                        .accessibilityIdentifier("appointmentEdit.addGuestButton")
                }
            } header: {
                Text("newAppointment.section.guests").foregroundStyle(Palette.ink2)
            } footer: {
                Text("newAppointment.guests.note").foregroundStyle(Palette.ink2)
            }
            .listRowBackground(Palette.surface)
        }
    }

    private var timeSection: some View {
        Section {
            if let preview = viewModel.preview {
                LabeledContent {
                    Text(verbatim: formatters.timeSpan(from: preview.startsAt, to: preview.endsAt))
                } label: {
                    Text(verbatim: formatters.visitDay(
                        preview.startsAt, now: Date(),
                        today: LocalizedStringResource("appointment.today").resolved(in: locale),
                        tomorrow: LocalizedStringResource("appointment.tomorrow").resolved(in: locale)
                    ))
                }
                .accessibilityElement(children: .combine)
                .accessibilityIdentifier("appointmentEdit.time")
            }
            Button(action: onChangeTime) { Text("appointmentEdit.changeTime") }
                .buttonStyle(.belloLink)
                .accessibilityIdentifier("appointmentEdit.changeTimeButton")
        }
        .listRowBackground(Palette.surface)
    }

    private var noteSection: some View {
        Section {
            TextField(text: $viewModel.note, prompt: Text("appointmentEdit.note.prompt"), axis: .vertical) {
                Text("appointment.note.title")
            }
            .lineLimit(3 ... 8)
            .accessibilityIdentifier("appointmentEdit.noteField")
        } header: {
            Label { Text("appointment.note.title") } icon: { Image(icon: .lock) }.foregroundStyle(Palette.ink2)
        } footer: {
            Text("appointmentEdit.note.footer").foregroundStyle(Palette.ink2)
        }
        .listRowBackground(Palette.surface)
    }

    private func guestName(at index: Int) -> String {
        viewModel.guestNames.indices.contains(index) ? viewModel.guestNames[index] : ""
    }

    // MARK: - States

    private func message(_ text: Text, identifier: String) -> some View {
        text
            .font(Typography.body)
            .foregroundStyle(Palette.ink2)
            .multilineTextAlignment(.center)
            .padding(Spacing.gutter)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .accessibilityIdentifier(identifier)
    }

    private var saveFailed: Binding<Bool> {
        Binding(get: { viewModel.saveErrorMessage != nil }, set: { if !$0 { viewModel.dismissSaveError() } })
    }
}

// MARK: - Choice lists (D108)

extension EditAppointmentContent {
    private var chosenServiceName: String? {
        if let service = viewModel.services.first(where: { $0.id == viewModel.serviceID }) { return service.name }
        return viewModel.keepsUnlistedService ? viewModel.appointment?.serviceName : nil
    }

    private var chosenAddOnsSummary: String? {
        let names = viewModel.availableAddOns.filter { viewModel.addOnIDs.contains($0.addOnID) }.map(\.name)
        return ChoiceSummary.make(names).text(locale: locale) { count in
            LocalizedStringResource("newAppointment.addOns.count", defaultValue: "\(count) add-ons")
        }
    }

    private var serviceList: some View {
        ChoiceListView(
            title: LocalizedStringResource("newAppointment.serviceList.title", defaultValue: "Choose service"),
            options: viewModel.services.map {
                ChoiceOption(
                    id: $0.id, title: $0.name, subtitle: formatters.duration(minutes: $0.durationMinutes),
                    isEditable: true
                )
            },
            selection: .single($viewModel.serviceID),
            idPrefix: "appointmentEdit.service",
            // The service the visit was booked with, no longer on her list, stays a choice (keeps the visit as is).
            noneTitle: viewModel.keepsUnlistedService ? viewModel.appointment?.serviceName : nil,
            addTitle: "newAppointment.service.new",
            onAdd: { addsService = true },
            emptyTitle: "newAppointment.serviceList.empty.title",
            emptyMessage: "newAppointment.serviceList.empty.message",
            onEdit: { serviceRequest = .edit($0) },
            onDelete: { serviceRequest = .delete($0) }
        )
        // Read again after an edit or a deletion: a chosen service that is gone goes back to the visit's own.
        .serviceChoiceActions($serviceRequest, idPrefix: "appointmentEdit.service") {
            Task { await viewModel.servicesDidChange() }
        }
    }

    private var addOnList: some View {
        ChoiceListView(
            title: LocalizedStringResource("newAppointment.section.addOns"),
            options: viewModel.availableAddOns.map {
                ChoiceOption(
                    id: $0.addOnID, title: $0.name, subtitle: "+ \(formatters.minutes($0.minutes))",
                    // The visit's own add-ons that are no longer on her list stay as booked: nothing to edit.
                    isEditable: viewModel.offeredAddOnIDs.contains($0.addOnID)
                )
            },
            selection: .multiple(Binding(get: { viewModel.addOnIDs }, set: { viewModel.setAddOns($0) })),
            idPrefix: "appointmentEdit.addOn",
            addTitle: "addOns.new",
            onAdd: { addsAddOn = true },
            onEdit: { addOnRequest = .edit($0) },
            onDelete: { addOnRequest = .delete($0) }
        )
        .addOnChoiceActions($addOnRequest, idPrefix: "appointmentEdit.addOn") {
            Task { await viewModel.addOnsDidChange() }
        }
    }
}
