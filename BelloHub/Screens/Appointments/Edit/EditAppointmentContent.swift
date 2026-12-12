//
//  EditAppointmentContent.swift
//  BelloHub
//

import SwiftUI

/// The body of the Edit appointment sheet (CV-NA8): a native form with the pieces of New appointment in its order, the
/// client, the service, the add-ons, the guests, the treatment plan (when the client has one), Date and time (D338:
/// Reschedule opens here, scrolled to it) and the note for this visit (D318), the same field and live line as New
/// appointment. "Save" in the corner, dimmed until something changes (`editorToolbar`); a moved visit then offers the
/// client's message.
/// On a visit the booking page holds, a new service, add-ons or number of guests reach the server too
/// (`updateBookingByOwner`); guest names stay on the phone (D48).
/// A longer visit that runs into another one is said before Save; it stops Save only on a visit her booking page holds,
/// whose server re-checks her calendar (decision 9: her own visits never block).
struct EditAppointmentContent: View {
    @State private var viewModel: EditAppointmentViewModel
    private let settings: CalendarSettings
    /// Opened as Reschedule: the form scrolls to Date and time once it is there.
    private let focusesTime: Bool

    /// "New service" and "New add-on" on the pushed lists (D108).
    @State private var addsService = false
    @State private var addsAddOn = false
    /// Edit or Delete asked on a row of the service list (PICK-2).
    @State private var serviceRequest: CatalogChoiceRequest?
    /// Edit or Delete asked on a row of the add-on list (PICK-2).
    @State private var addOnRequest: CatalogChoiceRequest?
    @Environment(\.dismiss) private var dismiss
    @Environment(\.locale) private var locale
    @Environment(\.motionPolicy) private var policy
    @Environment(ProfileService.self) private var profile

    init(viewModel: EditAppointmentViewModel, settings: CalendarSettings, focusesTime: Bool = false) {
        _viewModel = State(initialValue: viewModel)
        self.settings = settings
        self.focusesTime = focusesTime
    }

    private var formatters: Formatters { settings.formatters(locale: locale) }

    var body: some View {
        NavigationStack {
            Group {
                if let moved = viewModel.moved {
                    EditAppointmentMovedView(
                        moved: moved, clientName: viewModel.time?.client?.name ?? "", formatters: formatters
                    )
                } else {
                    phaseContent
                }
            }
            .onClientMist(viewModel.appointment?.clientID)
            .navigationTitle(Text(viewModel.moved == nil ? "appointmentEdit.title" : "reschedule.title"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar { closeButton }
            .belloSheet(isPresented: $addsService) {
                NewServiceSheet { viewModel.serviceWasCreated($0) }
            }
            .belloSheet(isPresented: $addsAddOn) {
                NewAddOnSheet { viewModel.addOnWasCreated($0) }
            }
        }
        .task { await viewModel.loadAsync() }
        .onChange(of: viewModel.didSave) { _, saved in if saved { dismiss() } }
    }

    @ViewBuilder
    private var phaseContent: some View {
        switch viewModel.phase {
        case .loading: loading
        case .notFound: message(viewModel.errorMessage.map { Text(verbatim: $0) }
            ?? Text("appointmentEdit.notFound"), identifier: "appointmentEdit.notFound")
        case .closed: message(Text("appointmentEdit.closed"), identifier: "appointmentEdit.closed")
        case .editing:
            form
                .editorToolbar(
                    hasChanges: viewModel.hasChanges, canSave: viewModel.canSave, idPrefix: "appointmentEdit",
                    onSave: viewModel.save
                )
                .failureNotice(
                    viewModel.saveErrorMessage, identifier: "appointmentEdit.saveError", retry: viewModel.save
                )
        }
    }

    /// While there is nothing to edit (loading, gone, closed, moved) the sheet only closes; the editor brings its own
    /// pair.
    @ToolbarContentBuilder
    private var closeButton: some ToolbarContent {
        if viewModel.phase != .editing, viewModel.moved == nil {
            ToolbarItem(placement: .cancellationAction) {
                Button(role: .cancel) { dismiss() }
                    .accessibilityIdentifier("appointmentEdit.cancelButton")
                    .keyboardShortcut(.cancelAction)
            }
        }
    }

    /// CV-NA9: the form's shape while it loads, never a spinner (CV-R5).
    private var loading: some View {
        VStack(spacing: Spacing.row) {
            Skeleton(height: 112, cornerRadius: Radius.card)
            Skeleton(height: 56, cornerRadius: Radius.card)
            Skeleton(height: 96, cornerRadius: Radius.card)
        }
        .padding(Spacing.gutter)
        .frame(maxHeight: .infinity, alignment: .top)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(Text("scheduling.loading"))
        .accessibilityIdentifier("appointmentEdit.loading")
    }

    // MARK: - Form

    private var form: some View {
        ScrollViewReader { proxy in
            Form {
                clientSection
                serviceSection
                addOnsSection
                guestsSection
                EditAppointmentPlanSection(viewModel: viewModel)
                if let time = viewModel.time {
                    EditAppointmentTimeSection(time: time, formatters: formatters) { scrollToTime(proxy) }
                }
                noteSection
            }
            .scrollContentBackground(.hidden)
            // The rows are a surface of their own; only the titles and the notes between them stand on the mist.
            .environment(\.isOnMist, false)
            .accessibilityIdentifier("appointmentEdit.form")
            // Reschedule (D338): once the times are there, Date and time comes up.
            .task(id: viewModel.time?.phase == .choosing) {
                if focusesTime, viewModel.time?.phase == .choosing { scrollToTime(proxy) }
            }
        }
    }

    private func scrollToTime(_ proxy: ScrollViewProxy) {
        withAnimation(MotionChange.animation(.settle, policy: policy)) {
            proxy.scrollTo(EditAppointmentTimeSection.anchor, anchor: .top)
        }
    }

    /// Who the visit is for, as at the top of New appointment (CV-NA8); a booked visit keeps its client.
    @ViewBuilder
    private var clientSection: some View {
        if let client = viewModel.time?.client {
            Section {
                LabeledContent {
                    HStack(spacing: Spacing.sm) {
                        PhotoAvatar(name: client.name, ownerID: client.id, size: 36)
                        Text(verbatim: client.name).foregroundStyle(Palette.ink)
                    }
                } label: {
                    Text("newAppointment.section.client")
                }
                .accessibilityElement(children: .combine)
                .accessibilityIdentifier("appointmentEdit.client")
            }
            .listRowBackground(Palette.surface)
        }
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

    /// Decision 6 (D318): the note for this visit, the field New appointment uses, with where she reads it again.
    private var noteSection: some View {
        Section {
            BelloNoteField(
                title: Text("newAppointment.note.title"), text: $viewModel.note, prompt: "newAppointment.note.prompt",
                showsTitle: false, isSensitive: true, identifier: "appointmentEdit.noteField",
                appearsIn: Text(verbatim: NoteShowsInLine.text(
                    day: viewModel.appointment.map { formatters.weekdayDayMonth($0.startsAt) },
                    byClient: viewModel.noteIsByClient, locale: locale
                ))
            )
            .listRowBackground(Color.clear)
            .listRowInsets(EdgeInsets())
        } header: {
            // The form's own section header, like Guests above: the field's title drawn in the row lost its first
            // letter to the row's rounded corner (W5 capture AD-14).
            Text("newAppointment.note.title").foregroundStyle(Palette.ink2)
        }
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
}

// MARK: - Choice lists (D108)

extension EditAppointmentContent {
    private var chosenServiceName: String? {
        if let summary = viewModel.serviceSummary { return summary }
        return viewModel.keepsUnlistedService ? viewModel.appointment?.serviceName : nil
    }

    private var chosenAddOnsSummary: String? {
        let names = viewModel.availableAddOns.filter { viewModel.addOnIDs.contains($0.addOnID) }.map(\.name)
        return ChoiceSummary.make(names).text(locale: locale) { count in
            LocalizedStringResource("newAppointment.addOns.count", defaultValue: "\(count) add-ons")
        }
    }

    /// The shared chooser (D182, D183): her blocks, and a service's options right after it is chosen.
    private var serviceList: some View {
        ServiceChooserList(
            services: viewModel.services, order: profile.profile?.categoryOrder, chosenID: viewModel.serviceID,
            chosenOptions: viewModel.optionIDs, formatters: formatters, idPrefix: "appointmentEdit.service",
            // The service the visit was booked with, no longer on her list, stays a choice (keeps the visit as is).
            noneTitle: viewModel.keepsUnlistedService ? viewModel.appointment?.serviceName : nil,
            onNone: { viewModel.chooseService(nil, options: []) },
            onAdd: { addsService = true },
            onEdit: { serviceRequest = .edit($0) }, onDelete: { serviceRequest = .delete($0) },
            onChoose: { id, options in viewModel.chooseService(id, options: options) }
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
