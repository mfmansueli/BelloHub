//
//  AppointmentContentView.swift
//  BelloHub
//

import SwiftUI

/// The body of 3.2 Appointment, the one screen about a booking (D127, D166), on the client's mist: who, when and what
/// (a tap opens the client's record), the round actions (`AppointmentRoundActions`), the booking's notices
/// one at a time (D125), what to read before it, the line of getting ready while the visit holds its time, the visit's
/// extras and one card with the rest. The main step is pinned at the bottom (D127). Once the top is off the screen, the
/// bar holds the client (C8). The other screens of the flow open as sheets or pushes through `AgendaSheet` and
/// `AgendaRoute`.
struct AppointmentContentView: View {
    @State private var viewModel: AppointmentViewModel
    @State private var sheet: AgendaSheet?
    @State private var visitFlow: TreatmentFlowRequest?
    @State private var recordRoute: RecordRoute?
    @State private var healthStart: ClientHealthStart?
    @State private var opensClientRecord: ClientRecordSection?
    @State private var isTopVisible = true
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    @Environment(\.locale) private var locale
    @Environment(ProfileService.self) private var profile
    @Environment(ClientLinkService.self) private var clientLinks
    @Environment(ToastService.self) private var toasts
    /// Who has a photo, for "No photo yet"; nil in previews.
    @Environment(AvatarPhotoService.self) private var photos: AvatarPhotoService?

    init(
        appointmentID: UUID, appointments: AppointmentService, vault: VaultService, profile: ProfileService,
        setup: BookingSetupService, toasts: ToastService
    ) {
        _viewModel = State(initialValue: AppointmentViewModel(
            appointmentID: appointmentID, appointments: appointments, vault: vault, profile: profile, setup: setup,
            toasts: toasts
        ))
    }

    var body: some View {
        content
            .safeAreaInset(edge: .bottom, spacing: 0) { primaryBar }
            .onClientMist(viewModel.visit?.client.id)
            .navigationTitle(Text("appointment.title"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                editButton
                bar
            }
            .task { viewModel.startListening() }
            .agendaSheet(item: $sheet)
            .treatmentFlow(item: $visitFlow)
            // Back from the visit form: the record state (draft, finalized) changed.
            .onChange(of: visitFlow) { _, new in if new == nil { viewModel.refresh() } }
            .recordDestination(item: $recordRoute)
            // "No consent" and "No patch test" open their sheet right here (WORK-15, D173).
            .healthStartSheets(clientID: viewModel.visit?.client.id, start: $healthStart, onClose: viewModel.refresh)
            .navigationDestination(item: $opensClientRecord) { section in
                if let clientID = viewModel.visit?.client.id {
                    ClientRecordScreen(clientID: clientID, section: section)
                }
            }
            .alert(Text("appointment.error.actionTitle"), isPresented: actionFailed) {
                Button(role: .cancel) {} label: { Text("common.close") }
            } message: {
                Text(verbatim: viewModel.actionErrorMessage ?? "")
            }
    }

    /// Edit appointment (D62-7): the service and her private note, while the visit still holds its time.
    @ToolbarContentBuilder
    private var editButton: some ToolbarContent {
        if let visit = viewModel.visit, AppointmentEditRules.canEdit(visit.appointment) {
            ToolbarItem(placement: .primaryAction) {
                Button { sheet = .editAppointment(appointmentID: visit.appointment.id) } label: {
                    Text("appointment.editButton")
                }
                .accessibilityIdentifier("appointment.editButton")
            }
        }
    }

    /// The client, once the top has left the screen.
    @ToolbarContentBuilder
    private var bar: some ToolbarContent {
        if let visit = viewModel.visit, !isTopVisible {
            ToolbarItem(placement: .principal) {
                ClientBarName(client: visit.client, identifier: "appointment.bar.name")
            }
        }
    }

    @ViewBuilder
    private var primaryBar: some View {
        if let visit = viewModel.visit, let main = roundPlaces?.main {
            AppointmentPrimaryBar(
                action: main, isWorking: viewModel.isWorking, offersToRegister: $viewModel.offersToRegister,
                onRegisterNow: registerNow, onAction: { perform($0, visit: visit) }
            )
        }
    }

    // MARK: - States

    @ViewBuilder
    private var content: some View {
        if let visit = viewModel.visit {
            detail(visit)
        } else {
            VisitStateView(
                prefix: "appointment", isMissing: viewModel.isMissing, errorMessage: viewModel.errorMessage,
                retry: viewModel.refresh
            )
        }
    }

    // MARK: - Detail

    private func detail(_ visit: VisitContext) -> some View {
        let now = viewModel.now()
        let formatters = viewModel.business.formatters(displayLocale: locale)
        return ScrollView {
            StaggeredStack(spacing: Spacing.lg) {
                AppointmentHeader(
                    client: visit.client, appointment: visit.appointment, isFirstVisit: viewModel.visitsBefore.isEmpty,
                    plan: viewModel.checklist?.plan, formatters: formatters, now: now,
                    onOpenClient: { opensClientRecord = .history }
                )
                .onScrollVisibilityChange(threshold: 0.3) { isTopVisible = $0 }
                // 13J: at the accessibility sizes she reads first.
                if !dynamicTypeSize.isAccessibilitySize { roundActions(visit) }
                if !AppointmentNotice.ordered(for: visit.appointment).isEmpty { notices(visit, formatters: formatters) }
                if visit.appointment.isHomeVisit, let address = visit.appointment.visitAddress {
                    AppointmentVisitAddressCard(address: address, mapApps: viewModel.mapChoices) {
                        viewModel.openMap($0, address: address)
                    }
                }
                photoLine(visit)
                beforeVisit(visit, formatters: formatters, now: now)
                if dynamicTypeSize.isAccessibilitySize {
                    AppointmentHeaderDetails(
                        client: visit.client, appointment: visit.appointment,
                        isFirstVisit: viewModel.visitsBefore.isEmpty, plan: viewModel.checklist?.plan,
                        formatters: formatters, now: now
                    )
                    roundActions(visit)
                }
                readyLine(visit, formatters: formatters, now: now)
                AppointmentExtrasCard(appointment: visit.appointment, formatters: formatters)
                AppointmentMoreSection(
                    clientID: visit.client.id, actions: roundPlaces?.rest ?? [],
                    showsNoShowHistory: viewModel.showsNoShowHistory,
                    isConsentMissing: viewModel.checklist.map { $0.consentStatus == .none },
                    isWorking: viewModel.isWorking, onOpenHealth: { opensClientRecord = .documents },
                    onAction: { perform($0, visit: visit) }
                )
            }
            .padding(.horizontal, Spacing.gutter)
            .padding(.top, Spacing.sm)
            .padding(.bottom, Spacing.xl)
        }
        .refreshable { await viewModel.refreshAsync() }
        .accessibilityIdentifier("appointment.detail")
    }

    /// D177: the client has no photo yet, so the professional can take one when she arrives. Gone while one is being
    /// saved and once she has one.
    @ViewBuilder
    private func photoLine(_ visit: VisitContext) -> some View {
        if let photos, !photos.isSaving(visit.client.id),
           AppointmentDetailRules.showsPhotoLine(
               clientHasPhoto: photos.hasPhoto(visit.client.id), appointment: visit.appointment
           ) {
            AppointmentPhotoLine(clientID: visit.client.id)
        }
    }

    private var roundPlaces: AppointmentRoundActions? { viewModel.layout.map(AppointmentRoundActions.init) }

    @ViewBuilder
    private func roundActions(_ visit: VisitContext) -> some View {
        if let roundPlaces, !roundPlaces.round.isEmpty {
            AppointmentRoundRow(
                actions: roundPlaces.round, isWorking: viewModel.isWorking,
                onAction: { perform($0, visit: visit) }
            )
        }
    }

    /// The booking's notices, most serious first, one at a time (`AppointmentNotice`, `NoticeStack`).
    private func notices(_ visit: VisitContext, formatters: Formatters) -> some View {
        let ordered = AppointmentNotice.ordered(for: visit.appointment)
        return NoticeStack(notices: ordered, identifier: "appointment.notices") { notice in
            switch notice {
            case .bookingConflict:
                InlineNotice(
                    style: .warning, title: "appointment.manualSync.conflict.title",
                    message: "appointment.manualSync.conflict.message"
                )
                .accessibilityIdentifier("appointment.manualSyncConflict")
            case .moveRefused:
                if let refusal = visit.appointment.moveRefusal {
                    MoveRefusedNotice(
                        refusal: refusal, currentStart: visit.appointment.startsAt, formatters: formatters,
                        onChooseTime: { sheet = .reschedule(appointmentID: visit.appointment.id) },
                        onMessage: { sheet = .message(appointmentID: visit.appointment.id) },
                        onKeep: viewModel.keepCurrentTime
                    )
                    // A container, so its buttons keep their own identifiers.
                    .accessibilityElement(children: .contain)
                    .accessibilityIdentifier("appointment.moveRefused")
                }
            case .bookingFailed:
                // Level 2: it is saved on the iPhone; the page only needs another try.
                ActionLine(
                    text: Text("appointment.manualSync.failed.title"), tone: .attention,
                    actionTitle: Text("appointment.error.retry"), identifier: "appointment.retryManualBookingButton",
                    hint: Text("appointment.manualSync.failed.message")
                ) { retryManualBooking(visit.appointment.id) }
            }
        }
        .environment(\.isOnMist, false)
    }

    /// What to read before it, right under the visit itself (9C). A closed visit keeps it, without the note she left
    /// for that day.
    @ViewBuilder
    private func beforeVisit(_ visit: VisitContext, formatters: Formatters, now: Date) -> some View {
        let isAhead = AppointmentDetailRules.showsBeforeYouStart(visit.appointment)
        let summary = BeforeVisitSummary(
            client: visit.client,
            important: ImportantToKnow(
                visit.client, template: profile.template, professions: profile.profile?.professions ?? [],
                formatters: formatters, locale: locale
            ),
            visits: viewModel.visitsBefore, remembersToday: isAhead
        )
        if isAhead || !summary.isEmpty {
            AppointmentBeforeVisitSection(
                summary: summary, firstName: visit.client.firstName, formatters: formatters, now: now,
                onOpenAbout: { opensClientRecord = .info }, onOpenVisit: { recordRoute = .visit(recordID: $0.id) },
                onNoteVisit: { visitFlow = viewModel.recordRequest(for: $0) },
                onSendHealthForm: offersHealthForm(visit, now: now) ? { sendHealthForm(visit) } : nil
            )
        }
    }

    private func offersHealthForm(_ visit: VisitContext, now: Date) -> Bool {
        viewModel.checklist.map {
            HealthFormRequestRule.offers(checklist: $0, appointment: visit.appointment, now: now)
        } ?? false
    }

    /// D62-6: the client's own link on the health form, from the message sheet (which says so when no link can be
    /// made).
    private func sendHealthForm(_ visit: VisitContext) {
        sheet = .clientMessage(ClientMessageRequest(
            clientID: visit.client.id, kind: .healthForm(appointmentID: visit.appointment.id)
        ))
    }

    /// The reminder has something to say for as long as the visit holds its time, as the rest of the line.
    @ViewBuilder
    private func readyLine(_ visit: VisitContext, formatters: Formatters, now: Date) -> some View {
        if AppointmentDetailRules.showsBeforeYouStart(visit.appointment) {
            // On a first visit the summary above already offers it, once (9E).
            let offersForm = offersHealthForm(visit, now: now)
            let offeredAbove = offersForm && viewModel.visitsBefore.isEmpty
            AppointmentReadyLine(
                reminder: viewModel.reminder, checklist: viewModel.checklist,
                serviceName: visit.appointment.serviceName,
                showsPhotoReminder: viewModel.checklist.map {
                    AppointmentDetailRules.showsPhotoReminder(
                        checklist: $0, appointment: visit.appointment, record: viewModel.record
                    )
                } ?? false,
                formatters: formatters, now: now,
                actions: AppointmentReadyLine.Actions(
                    onConfirmed: viewModel.markClientConfirmed, onMarkSent: viewModel.markReminderSent,
                    onRemind: { sheet = .message(appointmentID: visit.appointment.id) },
                    onCall: viewModel.callClient,
                    onRecord: { healthStart = $0 },
                    onSendHealthForm: offersForm && !offeredAbove ? { sendHealthForm(visit) } : nil,
                    onOpenHealth: { opensClientRecord = .documents }
                ),
                showsHealthForm: !offeredAbove,
                client: visit.client,
                onSigned: viewModel.refresh
            )
        }
    }
}

// MARK: - Actions

extension AppointmentContentView {
    private func perform(_ action: AppointmentAction, visit: VisitContext) {
        let id = visit.appointment.id
        switch action {
        case .complete: viewModel.complete()
        case .message: sheet = .message(appointmentID: id)
        case .runningLate: sheet = .runningLate(appointmentID: id)
        case .reschedule: sheet = .reschedule(appointmentID: id)
        case .noShow: sheet = .noShowMark(appointmentID: id)
        case .cancel: sheet = .cancel(appointmentID: id)
        case .registerVisit, .continueRecord, .openRecord: openRecord(action)
        case .bookAgain, .undoComplete, .undoNoShow, .undoCancel: afterClose(action, visit: visit)
        }
    }

    private func openRecord(_ action: AppointmentAction) {
        if action == .openRecord {
            if let record = viewModel.record { recordRoute = .visit(recordID: record.id) }
        } else {
            visitFlow = viewModel.visitFlowRequest
        }
    }

    /// A closed visit: book her a new time, or undo the close she just made.
    private func afterClose(_ action: AppointmentAction, visit: VisitContext) {
        guard action == .bookAgain else { return viewModel.reopen() }
        sheet = .newAppointment(
            clientID: visit.client.id, startsAt: nil,
            prefill: NewAppointmentPrefill(serviceID: visit.appointment.serviceID)
        )
    }

    // MARK: - Helpers

    private func registerNow() {
        visitFlow = viewModel.visitFlowRequest
    }

    /// W19: the retry used to end in silence; the pill now works, then says what came of it.
    private func retryManualBooking(_ id: UUID) {
        let work = toasts.showWorking(AgendaToast.pageAdding)
        Task {
            let result = await clientLinks.retryManualBookingAndWait(
                id: id, timeZoneID: CalendarSettings(profile: profile.profile).timeZoneID,
                locale: profile.profile?.appLocaleID
            )
            switch result {
            case .added: toasts.finish(work, with: AgendaToast.pageAdded, kind: .sent)
            case .waiting: toasts.finish(work, with: AgendaToast.pageWaiting, kind: .waiting)
            case .failed:
                toasts.finish(work, with: AgendaToast.pageFailed, kind: .problem, action: ToastAction(.tryAgain) {
                    retryManualBooking(id)
                })
            }
        }
    }

    private var actionFailed: Binding<Bool> {
        Binding(get: { viewModel.actionErrorMessage != nil }, set: { if !$0 { viewModel.dismissActionError() } })
    }
}
