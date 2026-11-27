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
            .background(Palette.bg)
            .navigationTitle(Text("appointmentEdit.title"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar { toolbar }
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
            Button { dismiss() } label: { Text("common.cancel") }
                .accessibilityIdentifier("appointmentEdit.cancelButton")
                .keyboardShortcut(.cancelAction)
        }
        if viewModel.phase == .editing {
            ToolbarItem(placement: .confirmationAction) {
                Button { viewModel.save() } label: { Text("appointmentEdit.save") }
                    .disabled(!viewModel.canSave)
                    .accessibilityIdentifier("appointmentEdit.saveButton")
                    .keyboardShortcut(.defaultAction)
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
        .accessibilityIdentifier("appointmentEdit.form")
    }

    private var serviceSection: some View {
        Section {
            if viewModel.canChangeService {
                Picker(selection: $viewModel.serviceID) {
                    if viewModel.keepsUnlistedService, let current = viewModel.appointment {
                        Text(verbatim: current.serviceName).tag(UUID?.none)
                    }
                    ForEach(viewModel.services) { service in
                        Text(verbatim: service.name).tag(Optional(service.id))
                    }
                } label: {
                    Text("appointmentEdit.service")
                }
                .accessibilityIdentifier("appointmentEdit.servicePicker")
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
                Text("appointmentEdit.service.onPage")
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
                    ForEach(viewModel.availableAddOns, id: \.addOnID) { addOn in
                        Toggle(isOn: Binding(
                            get: { viewModel.addOnIDs.contains(addOn.addOnID) },
                            set: { _ in viewModel.toggleAddOn(addOn.addOnID) }
                        )) {
                            VStack(alignment: .leading, spacing: Spacing.xxs) {
                                Text(verbatim: addOn.name)
                                Text(verbatim: "+ \(formatters.minutes(addOn.minutes))")
                                    .font(Typography.meta).foregroundStyle(Palette.ink2)
                            }
                        }
                        .tint(Palette.roseText)
                        .accessibilityIdentifier("appointmentEdit.addOn.\(addOn.addOnID.uuidString)")
                    }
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
                Text("newAppointment.section.addOns")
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
                                    .frame(width: Spacing.touchTarget, height: Spacing.touchTarget)
                            }
                            .buttonStyle(.borderless)
                            .accessibilityLabel(Text("newAppointment.guests.remove"))
                            // Voice Control: the name as VoiceOver says it, then the short word she is likely to say (P4).
                            .accessibilityInputLabels([Text("newAppointment.guests.remove"), Text("common.remove")])
                            .accessibilityIdentifier("appointmentEdit.removeGuest.\(index)")
                        }
                    }
                }
                if viewModel.canAddGuest {
                    Button { viewModel.addGuest() } label: { Text("newAppointment.guests.add") }
                        .accessibilityIdentifier("appointmentEdit.addGuestButton")
                }
            } header: {
                Text("newAppointment.section.guests")
            } footer: {
                Text("newAppointment.guests.note")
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
            Label { Text("appointment.note.title") } icon: { Image(icon: .lock) }
        } footer: {
            Text("appointmentEdit.note.footer")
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
