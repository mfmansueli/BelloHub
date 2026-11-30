//
//  AppointmentContentView.swift
//  BelloHub
//

import SwiftUI

/// The body of 3.2 Appointment, the one screen about a booking (D127): the client header with Important to know (a tap
/// opens her record), the visit (day, service, chips, plan), the booking's notices one at a time (D125), the reminder,
/// "Before you start" while the visit holds its time, her last visit, the visit's extras and the actions, the main one
/// pinned to the bottom (`AppointmentActionRules`). The other screens of the flow open as sheets or pushes through
/// `AgendaSheet` and `AgendaRoute`.
struct AppointmentContentView: View {
    @State private var viewModel: AppointmentViewModel
    @State private var sheet: AgendaSheet?
    @State private var visitFlow: TreatmentFlowRequest?
    @State private var recordRoute: RecordRoute?
    @State private var healthStart: ClientHealthStart?
    @State private var opensHealth = false
    @State private var opensClientRecord = false
    @Environment(\.locale) private var locale
    @Environment(ProfileService.self) private var profile
    @Environment(ClientLinkService.self) private var clientLinks
    @Environment(ToastService.self) private var toasts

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
            .background(Palette.bg)
            .navigationTitle(Text("appointment.title"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar { editButton }
            .task { viewModel.startListening() }
            .agendaSheet(item: $sheet)
            .treatmentFlow(item: $visitFlow)
            // Back from the visit form: the record state (draft, finalized) changed.
            .onChange(of: visitFlow) { _, new in if new == nil { viewModel.refresh() } }
            .recordDestination(item: $recordRoute)
            .navigationDestination(item: $healthStart) { start in
                if let clientID = viewModel.visit?.client.id { ClientHealthView(clientID: clientID, start: start) }
            }
            .navigationDestination(isPresented: $opensHealth) {
                if let clientID = viewModel.visit?.client.id { ClientHealthView(clientID: clientID) }
            }
            .navigationDestination(isPresented: $opensClientRecord) {
                if let clientID = viewModel.visit?.client.id { ClientRecordScreen(clientID: clientID) }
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
            VStack(alignment: .leading, spacing: Spacing.lg) {
                ClientSummaryHeader(
                    name: visit.client.name, clientID: visit.client.id, important: ImportantToKnow(visit.client),
                    onOpen: { opensClientRecord = true }, identifier: "appointment.clientRecordLink",
                    showsImportantCard: true
                )
                AppointmentTitleBlock(
                    appointment: visit.appointment, clientID: visit.client.id, plan: viewModel.checklist?.plan,
                    formatters: formatters, now: now
                )
                notices(visit, formatters: formatters)
                AppointmentReminderRow(
                    reminder: viewModel.reminder, formatters: formatters, onConfirmed: viewModel.markClientConfirmed,
                    onMarkSent: viewModel.markReminderSent,
                    onRemind: { sheet = .message(appointmentID: visit.appointment.id) }
                )
                if let checklist = viewModel.checklist, AppointmentDetailRules.showsBeforeYouStart(visit.appointment) {
                    beforeYouStart(checklist, visit: visit, formatters: formatters, now: now)
                }
                AppointmentLastVisitSection(
                    visit: viewModel.previousVisit, lastBooking: viewModel.checklist?.lastVisit,
                    formatters: formatters, now: now, loadThumbnail: viewModel.thumbnail(for:),
                    onOpen: { recordRoute = .visit(recordID: $0.id) }
                )
                AppointmentExtrasCard(appointment: visit.appointment, formatters: formatters)
                if viewModel.showsNoShowHistory { noShowHistoryRow(visit) }
                if let layout = viewModel.layout {
                    AppointmentActionsSection(
                        layout: layout, isWorking: viewModel.isWorking, onAction: { perform($0, visit: visit) }
                    )
                }
            }
            .padding(.horizontal, Spacing.gutter)
            .padding(.top, Spacing.sm)
            .padding(.bottom, Spacing.xl)
        }
        .refreshable { await viewModel.refreshAsync() }
        // The identifier goes on the scroll view before the inset: after it, it would rename the bar's button too.
        .accessibilityIdentifier("appointment.detail")
        .safeAreaInset(edge: .bottom) { primaryBar(visit) }
    }

    @ViewBuilder
    private func primaryBar(_ visit: VisitContext) -> some View {
        if let primary = viewModel.layout?.primary {
            AppointmentPrimaryBar(
                action: primary, isWorking: viewModel.isWorking, offersToRegister: $viewModel.offersToRegister,
                onRegisterNow: { visitFlow = viewModel.visitFlowRequest }, onAction: { perform($0, visit: visit) }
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
    }

    private func beforeYouStart(
        _ checklist: PreVisitChecklist, visit: VisitContext, formatters: Formatters, now: Date
    ) -> some View {
        let offersForm = HealthFormRequestRule.offers(checklist: checklist, appointment: visit.appointment, now: now)
        return AppointmentBeforeYouStartSection(
            checklist: checklist, serviceName: visit.appointment.serviceName,
            rememberToday: viewModel.rememberToday,
            showsPhotoReminder: AppointmentDetailRules.showsPhotoReminder(
                checklist: checklist, appointment: visit.appointment, record: viewModel.record
            ),
            formatters: formatters, now: now, onRecord: { healthStart = $0 },
            // D62-6: the client's own link on the health form, from the message sheet (which says so when no link can
            // be made).
            onSendHealthForm: offersForm ? {
                sheet = .clientMessage(ClientMessageRequest(
                    clientID: visit.client.id, kind: .healthForm(appointmentID: visit.appointment.id)
                ))
            } : nil,
            onOpenHealth: { opensHealth = true }
        )
    }

    private func noShowHistoryRow(_ visit: VisitContext) -> some View {
        NavigationLink(value: AgendaRoute.noShowHistory(clientID: visit.client.id)) {
            ListRowContent(title: Text("appointment.noShowHistory.title"), accessories: [.chevron]) {
                IconTile(icon: .clock, tint: .sage)
            }
            .padding(Spacing.md)
            .frame(maxWidth: .infinity, minHeight: Spacing.touchTarget, alignment: .leading)
            .belloCard(cornerRadius: Radius.tile, elevation: .e1)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityIdentifier("appointment.noShowHistoryRow")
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
