//
//  NewAppointmentContent.swift
//  BelloHub
//

import SwiftUI

/// The body of the New appointment sheet on the client's mist (D170), one long page in the order she thinks (CV-NA1,
/// CV-R9): the Client (with what is important to know about her), one card of what is booked (the plan when she has
/// one, Service, Add-ons, Visit type, Duration, guests), Date and time with its lines, then the note for this visit
/// (decision 6). "Book" sits in the corner (decision 2) and never dims: a tap with something missing scrolls to it and
/// says what (CV-NA3). No line blocks the booking (decision 9).
struct NewAppointmentContent: View {
    @State private var viewModel: NewAppointmentViewModel
    private let settings: CalendarSettings

    @State private var showsNewClient = false
    @State private var agendaSheet: AgendaSheet?
    /// "New service" and "New add-on" on the pushed lists and the empty state: the editors of Services, in place
    /// (D108).
    @State private var addsService = false
    @State private var addsAddOn = false
    @State private var asksDiscard = false
    @Environment(\.dismiss) private var dismiss
    @Environment(\.locale) private var locale
    @Environment(\.motionPolicy) private var policy
    @Environment(VaultService.self) private var vault
    @Environment(ProfileService.self) private var profile
    @Environment(ClientRegistrationService.self) private var registration

    private enum Anchor: Hashable {
        case client, service, time
    }

    init(viewModel: NewAppointmentViewModel, settings: CalendarSettings) {
        _viewModel = State(initialValue: viewModel)
        self.settings = settings
    }

    private var formatters: Formatters { settings.formatters(locale: locale) }

    var body: some View {
        NavigationStack {
            Group {
                if viewModel.didBook,
                   let client = viewModel.selectedClient,
                   let service = viewModel.selectedService,
                   let start = viewModel.start,
                   let endsAt = viewModel.endsAt {
                    BookingConfirmationView(
                        client: client, serviceName: service.name, startsAt: start, endsAt: endsAt,
                        messageText: viewModel.confirmationMessageText(formatters: formatters),
                        formatters: formatters,
                        onSend: { text in Task { await viewModel.sendConfirmationWhatsApp(messageText: text) } },
                        onDone: { dismiss() },
                        outcome: viewModel.confirmationOutcome,
                        pageRegistration: viewModel.pageRegistration
                    )
                } else {
                    formContent
                }
            }
            .onClientMist(viewModel.clientID)
            // Over Booked the bar shows only ✕: the screen's own title says what happened (CV-NA5, FD-74).
            .navigationTitle(viewModel.didBook ? Text(verbatim: "") : Text("newAppointment.title"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    let cancelID = viewModel.didBook ? "newAppointment.closeButton" : "newAppointment.cancelButton"
                    Button(role: viewModel.didBook ? .close : .cancel, action: cancel)
                        .accessibilityIdentifier(cancelID)
                        .keyboardShortcut(.cancelAction)
                        // W10: a half-filled form asks before it is dropped. Not `editorToolbar`: that dims its button
                        // until something changes, and a door that fills everything in (a tap on a free time) must
                        // open with Book ready.
                        .discardChangesDialog(
                            isPresented: $asksDiscard, identifier: "newAppointment.discardButton",
                            onDiscard: { dismiss() }
                        )
                }
            }
            .task { await viewModel.loadAsync() }
            .belloSheet(isPresented: $showsNewClient) { newClientSheet }
            .agendaSheet(item: $agendaSheet)
            .belloSheet(isPresented: $addsService) {
                NewServiceSheet { _ in Task { await viewModel.servicesDidChange() } }
            }
            .belloSheet(isPresented: $addsAddOn) {
                NewAddOnSheet { _ in Task { await viewModel.addOnsDidChange() } }
            }
        }
        .presentationDetents([.large])
        .interactiveDismissDisabled(viewModel.hasUnsavedChoices)
    }

    private func cancel() {
        if viewModel.hasUnsavedChoices { asksDiscard = true } else { dismiss() }
    }

    private var formContent: some View {
        ScrollViewReader { proxy in
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    failure
                    if viewModel.hasLoaded {
                        NewAppointmentClientSection(
                            viewModel: viewModel, tags: profile.tags, onNewClient: { showsNewClient = true }
                        )
                        .id(Anchor.client)
                        serviceSection.id(Anchor.service)
                        timeSection.id(Anchor.time)
                        warningsSection(scrollTo: { scroll(proxy, to: .time) })
                        noteSection
                    } else {
                        loading
                    }
                }
                .padding(.horizontal, Spacing.gutter)
                .padding(.bottom, Spacing.lg)
            }
            .scrollDismissesKeyboard(.interactively)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    ToolbarConfirmButton(title: Text("clientRecord.action.book")) {
                        if let missing = viewModel.book() { scroll(proxy, to: anchor(of: missing)) }
                    }
                    .disabled(viewModel.isSaving)
                    .accessibilityIdentifier("newAppointment.confirmButton")
                }
            }
        }
    }

    private func scroll(_ proxy: ScrollViewProxy, to anchor: Anchor) {
        withAnimation(MotionChange.animation(.settle, policy: policy)) { proxy.scrollTo(anchor, anchor: .top) }
    }

    private func anchor(of missing: NewAppointmentMissing) -> Anchor {
        switch missing {
        case .client: .client
        case .service: .service
        case .time: .time
        }
    }
}

// MARK: - Sections

extension NewAppointmentContent {
    /// CV-NA6: what failed to open, or to save, in the screen's one notice slot, with "Try again".
    @ViewBuilder
    private var failure: some View {
        if let message = viewModel.errorMessage {
            FailureNotice(message: message, retry: viewModel.load)
                .padding(.top, Spacing.md)
                .accessibilityIdentifier("newAppointment.error")
        } else if let message = viewModel.saveErrorMessage {
            FailureNotice(message: message) { _ = viewModel.book() }
                .padding(.top, Spacing.md)
                .accessibilityIdentifier("newAppointment.saveError")
        }
    }

    /// CV-NA9: the shape of what comes, never a spinner (CV-R5).
    private var loading: some View {
        VStack(spacing: Spacing.row) {
            Skeleton(height: 56, cornerRadius: Radius.tile)
            Skeleton(height: 168, cornerRadius: Radius.card)
            Skeleton(height: 44)
            Skeleton(height: 44)
        }
        .padding(.top, Spacing.md)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(Text("scheduling.loading"))
        .accessibilityIdentifier("newAppointment.loading")
    }

    /// CV-NA6: with no service yet, the brand's empty state adds the first one in place; otherwise one card of rows.
    @ViewBuilder
    private var serviceSection: some View {
        if viewModel.services.isEmpty && viewModel.errorMessage == nil {
            EmptyState(
                icon: .sparkle, title: "newAppointment.serviceList.empty.title",
                message: "newAppointment.empty.addFirst",
                actions: [.primary(Text("onb.service.add"), icon: .plus, id: "newAppointment.service.addButton") {
                    addsService = true
                }]
            )
            .padding(.top, Spacing.md)
            .accessibilityIdentifier("newAppointment.service.none")
        } else {
            NewAppointmentServiceCard(
                viewModel: viewModel, formatters: formatters,
                onNewService: { addsService = true }, onNewAddOn: { addsAddOn = true }
            )
            .padding(.top, Spacing.md)
        }
    }

    private var timeSection: some View {
        VStack(alignment: .leading, spacing: 0) {
            SectionHeader(title: "newAppointment.section.time")
            SchedulingTimeSection(
                idPrefix: "newAppointment", formatters: formatters, day: viewModel.day, start: viewModel.start,
                slots: viewModel.slots, moreSlots: viewModel.moreSlots, onSelectDay: viewModel.selectDay,
                onSelectStart: viewModel.selectStart, onSelectMinutes: viewModel.selectTime
            )
            .fieldError(
                viewModel.showsTimeHint ? "newAppointment.hint.pickTime" : nil, identifier: "newAppointment.timeHint",
                inset: 0
            )
        }
    }

    @ViewBuilder
    private func warningsSection(scrollTo: @escaping () -> Void) -> some View {
        let entries = warningText.entries(for: viewModel.warnings)
        if !entries.isEmpty || viewModel.contextIsIncomplete {
            // D125: "Some checks are missing" is one more status line in the warnings' stack.
            SchedulingWarningsView(
                entries: entries, idPrefix: "newAppointment", isIncomplete: viewModel.contextIsIncomplete,
                onPickAnother: scrollTo,
                onBookAnyway: { _ = viewModel.book() },
                onBlock: { agendaSheet = .blockTime(day: viewModel.day) }
            )
            .padding(.top, Spacing.md)
        }
    }

    /// Decision 6 (D318): her note for this visit, with the live line that says where she reads it again.
    private var noteSection: some View {
        BelloNoteField(
            title: Text("newAppointment.note.title"), text: $viewModel.note, prompt: "newAppointment.note.prompt",
            isSensitive: true, identifier: "newAppointment.noteField",
            appearsIn: Text(verbatim: NoteShowsInLine.text(
                day: viewModel.start.map(formatters.weekdayDayMonth), byClient: false, locale: locale
            ))
        )
        .padding(.top, Spacing.lg)
    }

    private var newClientSheet: some View {
        NewClientView(
            vault: vault, profile: profile, registrar: registration,
            onFinish: { finish in
                showsNewClient = false
                if case .registered(let id) = finish { Task { await viewModel.clientWasAdded(id) } }
            },
            onOpenExisting: { id in
                showsNewClient = false
                viewModel.selectClient(id)
            },
            onViewClients: { showsNewClient = false }
        )
    }

    private var warningText: SchedulingWarningText {
        SchedulingWarningText(
            clientName: viewModel.selectedClient?.name ?? "", serviceName: viewModel.selectedService?.name ?? "",
            neighbour: { viewModel.neighbour(for: $0) }, catalog: viewModel.context.catalog,
            formatters: formatters
        )
    }
}
