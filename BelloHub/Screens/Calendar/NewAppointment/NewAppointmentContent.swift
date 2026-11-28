//
//  NewAppointmentContent.swift
//  BelloHub
//

import SwiftUI

/// The body of the New appointment sheet, short and fixed (D110): the Client row (recent clients above it until one
/// is chosen), the plan when she has one, the card of Service, Add-ons, Visit type and Duration, guests, when. Each
/// choice among many pushes its own list on this sheet's stack. Warnings appear under the time; an occupied time asks
/// her to choose another.
struct NewAppointmentContent: View {
    @State private var viewModel: NewAppointmentViewModel
    private let settings: CalendarSettings

    @State private var showsNewClient = false
    /// Services opened from "No active services": the sheet is not a dead end for a new professional.
    @State private var showsServices = false
    @State private var agendaSheet: AgendaSheet?
    /// "New service" and "New add-on" on the pushed lists: the editors of Services, opened in place (D110).
    @State private var serviceCreator: ServicesViewModel?
    @State private var addOnCreator: AddOnsViewModel?
    @State private var asksDiscard = false
    @Environment(\.dismiss) private var dismiss
    @Environment(\.locale) private var locale
    @Environment(VaultService.self) private var vault
    @Environment(ProfileService.self) private var profile
    @Environment(ClientRegistrationService.self) private var registration

    private static let timeSectionID = "newAppointment.timeSection"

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
                        client: client,
                        service: service,
                        visitType: viewModel.visitType,
                        addOns: viewModel.chosenAddOns,
                        guestNames: viewModel.guestNames,
                        startsAt: start,
                        endsAt: endsAt,
                        totalMinutes: viewModel.totalMinutes,
                        location: viewModel.bookingSetup.setup.location,
                        messageText: viewModel.confirmationMessageText(formatters: formatters),
                        formatters: formatters,
                        onSendWhatsApp: {
                            let text = viewModel.confirmationMessageText(formatters: formatters)
                            Task { await viewModel.sendConfirmationWhatsApp(messageText: text) }
                        },
                        onSendSMS: {
                            let text = viewModel.confirmationMessageText(formatters: formatters)
                            Task { await viewModel.sendConfirmationSMS(messageText: text) }
                        },
                        onDone: { dismiss() },
                        outcome: viewModel.confirmationOutcome,
                        pageRegistration: viewModel.pageRegistration
                    )
                } else {
                    formContent
                }
            }
            .background(Palette.bg)
            .navigationTitle(Text("newAppointment.title"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    // A key, not a String: a String would show "common.cancel" itself.
                    let cancelTitle: LocalizedStringKey = viewModel.didBook ? "common.close" : "common.cancel"
                    let cancelID = viewModel.didBook ? "newAppointment.closeButton" : "newAppointment.cancelButton"
                    Button(action: cancel) { Text(cancelTitle) }
                        .accessibilityIdentifier(cancelID)
                        .keyboardShortcut(.cancelAction)
                }
            }
            .task { await viewModel.loadAsync() }
            .sheet(isPresented: $showsNewClient) { newClientSheet }
            // Back from Services: a service switched on or added is offered at once.
            .sheet(isPresented: $showsServices, onDismiss: viewModel.load) { servicesSheet }
            .agendaSheet(item: $agendaSheet)
            .sheet(
                isPresented: isPresenting($serviceCreator),
                onDismiss: { Task { await viewModel.servicesDidChange() } },
                content: {
                    if let serviceCreator {
                        ServiceEditorSheet(mode: .add, viewModel: serviceCreator, formatters: formatters)
                    }
                }
            )
            .sheet(
                isPresented: isPresenting($addOnCreator), onDismiss: { Task { await viewModel.addOnsDidChange() } },
                content: {
                    if let addOnCreator {
                        AddOnEditorSheet(mode: .add, viewModel: addOnCreator, formatters: formatters)
                    }
                }
            )
        }
        .presentationDetents([.large])
        .presentationBackground(Palette.bg)
        // W10: a half-filled form asks before it is dropped, as every editor does.
        .discardChangesDialog(
            isPresented: $asksDiscard, hasChanges: viewModel.hasUnsavedChoices,
            identifier: "newAppointment.discardButton", onDiscard: { dismiss() }
        )
    }

    private func cancel() {
        if viewModel.hasUnsavedChoices { asksDiscard = true } else { dismiss() }
    }

    private var formContent: some View {
        ScrollViewReader { proxy in
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    if let message = viewModel.errorMessage {
                        ErrorNotice(message: message, actionTitle: "scheduling.tryAgain") { viewModel.load() }
                            .padding(.top, Spacing.md)
                            .accessibilityIdentifier("newAppointment.error")
                    }
                    NewAppointmentClientSection(
                        viewModel: viewModel, tags: profile.tags, onNewClient: { showsNewClient = true }
                    )
                    if !viewModel.planChoices.isEmpty { NewAppointmentPlanSection(viewModel: viewModel) }
                    serviceSection
                    guestsSection
                    timeSection.id(Self.timeSectionID)
                    warningsSection
                }
                .padding(.horizontal, Spacing.gutter)
                .padding(.bottom, Spacing.lg)
            }
            .scrollDismissesKeyboard(.interactively)
            .safeAreaInset(edge: .bottom) {
                actionBar(scrollTo: { withAnimation { proxy.scrollTo(Self.timeSectionID) } })
            }
        }
    }
}

// MARK: - Sections

extension NewAppointmentContent {

    /// "No active services" leads to Services (a switched-off one is switched on there); otherwise one card of rows.
    private var serviceSection: some View {
        VStack(alignment: .leading, spacing: Spacing.sm) {
            if viewModel.services.isEmpty && viewModel.hasLoaded {
                Text("newAppointment.service.none")
                    .font(Typography.meta).foregroundStyle(Palette.ink2)
                    .accessibilityIdentifier("newAppointment.service.none")
                Button { showsServices = true } label: { Text("newAppointment.service.open") }
                    .buttonStyle(.belloSecondary)
                    .accessibilityIdentifier("newAppointment.service.openButton")
            }
            NewAppointmentServiceCard(
                viewModel: viewModel, formatters: formatters, onNewService: newService, onNewAddOn: newAddOn
            )
        }
        .padding(.top, Spacing.md)
    }

    private var guestsSection: some View {
        VStack(alignment: .leading, spacing: 0) {
            SectionHeader(title: "newAppointment.section.guests")
            NewAppointmentGuestsSection(
                names: viewModel.guestNames, canAdd: viewModel.canAddGuest, onAdd: viewModel.addGuest,
                onRename: viewModel.setGuestName, onRemove: viewModel.removeGuest
            )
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
        }
    }

    @ViewBuilder
    private var warningsSection: some View {
        let entries = warningText.entries(for: viewModel.warnings)
        if !entries.isEmpty || viewModel.contextIsIncomplete {
            VStack(alignment: .leading, spacing: Spacing.sm) {
                SchedulingWarningsView(entries: entries, idPrefix: "newAppointment")
                if viewModel.contextIsIncomplete {
                    InlineNotice(style: .info, title: "newAppointment.incomplete.title",
                                 message: "newAppointment.incomplete.message")
                        .accessibilityIdentifier("newAppointment.incompleteNotice")
                }
            }
            .padding(.top, Spacing.md)
        }
    }

    // MARK: - Actions

    private func actionBar(scrollTo: @escaping () -> Void) -> some View {
        VStack(spacing: Spacing.sm) {
            if let message = viewModel.saveErrorMessage {
                ErrorNotice(message: message).accessibilityIdentifier("newAppointment.saveError")
            }
            Button(action: viewModel.hasOccupiedTime ? scrollTo : book) {
                if viewModel.isSaving {
                    ProgressView()
                } else if viewModel.hasOccupiedTime {
                    Text("newAppointment.chooseAnother")
                } else {
                    Text(viewModel.hasScheduleConflict ? "newAppointment.bookAnyway" : "newAppointment.confirm")
                }
            }
            .buttonStyle(.belloPrimary)
            .disabled(viewModel.isSaving || (!viewModel.canBook && !viewModel.hasOccupiedTime))
            .accessibilityIdentifier("newAppointment.confirmButton")
            if viewModel.hasScheduleConflict && !viewModel.hasOccupiedTime {
                FittingRow {
                    Button(action: scrollTo) { Text("newAppointment.chooseAnother") }
                        .buttonStyle(.belloTertiary)
                        .accessibilityIdentifier("newAppointment.chooseAnotherButton")
                    Button { agendaSheet = .blockTime(day: viewModel.day) } label: {
                        Text("newAppointment.blockInstead")
                    }
                    .buttonStyle(.belloTertiary)
                    .accessibilityIdentifier("newAppointment.blockInsteadButton")
                }
            }
        }
        .padding(.horizontal, Spacing.gutter)
        .padding(.vertical, Spacing.md)
        .background(Palette.bg)
    }

    /// The Services editor, loaded first so a new service gets the category most of hers use.
    private func newService() {
        let model = ServicesViewModel(repository: vault.repository, locale: locale, toasts: viewModel.toasts)
        Task {
            await model.loadAsync()
            serviceCreator = model
        }
    }

    private func newAddOn() {
        let model = AddOnsViewModel(repository: vault.repository, locale: locale, toasts: viewModel.toasts)
        Task {
            await model.loadAsync()
            addOnCreator = model
        }
    }

    private func isPresenting<Model>(_ model: Binding<Model?>) -> Binding<Bool> {
        Binding(get: { model.wrappedValue != nil }, set: { if !$0 { model.wrappedValue = nil } })
    }

    private func book() {
        Task {
            _ = await viewModel.bookAsync()
        }
    }

    private var servicesSheet: some View {
        NavigationStack {
            ServicesView()
                .toolbar {
                    ToolbarItem(placement: .confirmationAction) {
                        Button { showsServices = false } label: { Text("common.done") }
                            .accessibilityIdentifier("newAppointment.services.doneButton")
                            .keyboardShortcut(.defaultAction)
                    }
                }
        }
    }

    private var newClientSheet: some View {
        NewClientView(
            vault: vault, profile: profile, registrar: registration,
            regions: (try? RegionCatalog.loadBundled()) ?? RegionCatalog(presets: []),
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
            neighbourName: { viewModel.clientName(for: $0) }, catalog: viewModel.context.catalog,
            formatters: formatters
        )
    }
}
