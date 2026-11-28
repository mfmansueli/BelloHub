//
//  AppointmentContentView.swift
//  BelloHub
//

import SwiftUI

/// The body of 3.2 Appointment: who, what, when and the state of the visit, what to know before starting, and the
/// actions the visit allows (`AppointmentActionRules`). The other screens of the flow open as sheets or pushes through
/// `AgendaSheet` and `AgendaRoute`.
struct AppointmentContentView: View {
    @State private var viewModel: AppointmentViewModel
    @State private var sheet: AgendaSheet?
    @State private var visitFlow: TreatmentFlowRequest?
    @State private var recordRoute: RecordRoute?
    @State private var healthStart: ClientHealthStart?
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
            .confirmationDialog(
                Text("appointment.register.title"), isPresented: $viewModel.offersToRegister, titleVisibility: .visible
            ) {
                Button { visitFlow = viewModel.visitFlowRequest } label: { Text("appointment.register.now") }
                    .accessibilityIdentifier("appointment.registerNowButton")
                Button(role: .cancel) {} label: { Text("appointment.register.later") }
                    .accessibilityIdentifier("appointment.registerLaterButton")
            } message: {
                Text("appointment.register.message")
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
                header(visit, formatters: formatters, now: now)
                statusRow(visit, formatters: formatters, now: now)
                if let issue = visit.appointment.manualBookingSyncIssue, visit.appointment.status.holdsTime {
                    manualBookingNotice(issue, appointmentID: visit.appointment.id)
                }
                if let refusal = visit.appointment.moveRefusal, visit.appointment.status.holdsTime {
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
                if let checklist = viewModel.checklist {
                    checks(checklist, visit: visit, formatters: formatters, now: now)
                    reminderRow(visit, formatters: formatters, now: now)
                    if let previous = viewModel.previousVisit {
                        AppointmentPreviousVisitCard(
                            visit: previous, formatters: formatters, now: now,
                            loadThumbnail: viewModel.thumbnail(for:),
                            onOpen: { recordRoute = .visit(recordID: previous.id) }
                        )
                    }
                    links(checklist, visit: visit)
                } else {
                    reminderRow(visit, formatters: formatters, now: now)
                }
                AppointmentExtrasCard(appointment: visit.appointment, formatters: formatters)
                if let layout = viewModel.layout {
                    AppointmentActionsSection(layout: layout, isWorking: viewModel.isWorking) {
                        perform($0, visit: visit)
                    }
                }
            }
            .padding(.horizontal, Spacing.gutter)
            .padding(.top, Spacing.sm)
            .padding(.bottom, Spacing.xl)
        }
        .refreshable { await viewModel.refreshAsync() }
        .accessibilityIdentifier("appointment.detail")
    }

    /// Her name opens her record: the history, photos and everything she knows about the client.
    private func header(_ visit: VisitContext, formatters: Formatters, now: Date) -> some View {
        NavigationLink(value: AgendaRoute.clientRecord(clientID: visit.client.id)) {
            headerContent(visit, formatters: formatters)
        }
        .buttonStyle(.plain)
        .accessibilityHint(Text("appointment.clientRecord.hint"))
        .accessibilityIdentifier("appointment.clientRecordLink")
    }

    private func headerContent(_ visit: VisitContext, formatters: Formatters) -> some View {
        HStack(spacing: Spacing.md) {
            PhotoAvatar(name: visit.client.name, ownerID: visit.client.id, size: 64)
            VStack(alignment: .leading, spacing: Spacing.xxs) {
                Text(verbatim: visit.client.name)
                    .font(Typography.title)
                    .foregroundStyle(Palette.ink)
                    .accessibilityAddTraits(.isHeader)
                    .accessibilityIdentifier("appointment.clientName")
                Text(
                    verbatim: serviceLine(visit.appointment, formatters: formatters),
                    spokenAs: [
                        visit.appointment.serviceName,
                        formatters.spokenDuration(minutes: visit.appointment.totalMinutes)
                    ],
                    locale: locale
                )
                    .font(Typography.meta)
                    .foregroundStyle(Palette.ink2)
                    .accessibilityIdentifier("appointment.service")
            }
            Spacer(minLength: 0)
            Image(icon: .forward)
                .iconFont(13, weight: .semibold)
                .foregroundStyle(Palette.ink2)
                .flipsForRightToLeftLayoutDirection(true)
                .accessibilityHidden(true)
        }
        .contentShape(Rectangle())
    }

    /// The time on its own line under the chips: beside them it sat off-centre and moved by language (HOME-1).
    private func statusRow(_ visit: VisitContext, formatters: Formatters, now: Date) -> some View {
        let appointment = visit.appointment
        return VStack(alignment: .leading, spacing: Spacing.sm) {
            FlowLayout(spacing: Spacing.row, lineSpacing: Spacing.sm, wrapsLongChildren: true) {
                AppointmentStatusChip(status: appointment.status)
                if appointment.isHomeVisit { HomeVisitChip() }
                if let late = appointment.lateByMinutes, late > 0, appointment.status.holdsTime {
                    HStack(spacing: Spacing.sm) {
                        StatusChip(label: "appointment.late.chip", style: StatusPalette.pending)
                        Text(verbatim: formatters.minutes(late)).font(Typography.meta).foregroundStyle(Palette.ink2)
                    }
                    .accessibilityElement(children: .combine)
                    .accessibilityIdentifier("appointment.lateChip")
                }
            }
            Text(spoken: formatters.visitWhen(
                appointment, now: now, today: LocalizedStringResource("appointment.today").resolved(in: locale),
                tomorrow: LocalizedStringResource("appointment.tomorrow").resolved(in: locale)
            ), locale: locale)
            .font(Typography.meta).foregroundStyle(Palette.ink2)
            .accessibilityIdentifier("appointment.when")
        }
    }

    @ViewBuilder
    private func manualBookingNotice(_ issue: ManualBookingSyncIssue, appointmentID: UUID) -> some View {
        switch issue {
        case .conflict:
            InlineNotice(
                style: .warning, title: "appointment.manualSync.conflict.title",
                message: "appointment.manualSync.conflict.message"
            )
        case .failed:
            VStack(alignment: .leading, spacing: Spacing.sm) {
                InlineNotice(
                    style: .warning, title: "appointment.manualSync.failed.title",
                    message: "appointment.manualSync.failed.message"
                )
                Button("appointment.error.retry") { retryManualBooking(appointmentID) }
                .buttonStyle(.belloSecondary)
                .accessibilityIdentifier("appointment.retryManualBookingButton")
            }
        }
    }

    private func allergyNotice(_ checklist: PreVisitChecklist) -> some View {
        let list = viewModel.business.formatters(displayLocale: locale).list(checklist.allergies)
        let title = LocalizedStringResource("appointment.allergy", defaultValue: "Allergy: \(list)")
        return InlineNotice(style: .safety, title: Text(spoken: title, locale: locale))
            .accessibilityIdentifier("appointment.allergyNotice")
    }

    /// The allergies, the pre-visit checks and, when there is no health form or it is time to ask again,
    /// "Send health form".
    @ViewBuilder
    private func checks(
        _ checklist: PreVisitChecklist, visit: VisitContext, formatters: Formatters, now: Date
    ) -> some View {
        if !checklist.allergies.isEmpty { allergyNotice(checklist) }
        PreVisitChecksCard(
            checklist: checklist, serviceName: visit.appointment.serviceName, formatters: formatters, now: now,
            onRecord: { healthStart = $0 }
        )
        if HealthFormRequestRule.offers(checklist: checklist, appointment: visit.appointment, now: now) {
            sendHealthFormButton(visit)
        }
    }

    /// D62-6: the client's own link on the health form, from the message sheet (which says so when no link can be
    /// made).
    private func sendHealthFormButton(_ visit: VisitContext) -> some View {
        Button {
            sheet = .clientMessage(ClientMessageRequest(
                clientID: visit.client.id, kind: .healthForm(appointmentID: visit.appointment.id)
            ))
        } label: {
            Label { Text("appointment.sendHealthForm") } icon: { Image(icon: .document) }
        }
        .buttonStyle(.belloSecondary)
        .accessibilityIdentifier("appointment.sendHealthFormButton")
    }

    private func reminderRow(_ visit: VisitContext, formatters: Formatters, now: Date) -> some View {
        AppointmentReminderRow(
            reminder: viewModel.reminder, formatters: formatters, onConfirmed: viewModel.markClientConfirmed,
            onMarkSent: viewModel.markReminderSent, onRemind: { sheet = .message(appointmentID: visit.appointment.id) }
        )
    }
}

// MARK: - Links

extension AppointmentContentView {
    @ViewBuilder
    private func links(_ checklist: PreVisitChecklist, visit: VisitContext) -> some View {
        if let plan = checklist.plan {
            linkRow(
                icon: .repeatArrows, route: .sessionPlan(clientID: visit.client.id, planID: plan.planID),
                title: planTitle(plan), identifier: "appointment.sessionPlanRow"
            )
        }
        if viewModel.showsNoShowHistory {
            linkRow(
                icon: .clock, route: .noShowHistory(clientID: visit.client.id),
                title: Text("appointment.noShowHistory.title"), identifier: "appointment.noShowHistoryRow"
            )
        }
    }

    private func linkRow(icon: Icon, route: AgendaRoute, title: Text, identifier: String) -> some View {
        NavigationLink(value: route) {
            HStack(spacing: Spacing.row) {
                Image(icon: icon)
                    .iconFont(17, weight: .medium)
                    .foregroundStyle(Palette.sageText)
                    .accessibilityHidden(true)
                title
                    .font(Typography.meta)
                    .foregroundStyle(Palette.ink)
                    .multilineTextAlignment(.leading)
                Spacer(minLength: Spacing.sm)
                Image(icon: .forward)
                    .iconFont(13, weight: .semibold)
                    .foregroundStyle(Palette.ink2)
                    .flipsForRightToLeftLayoutDirection(true)
                    .accessibilityHidden(true)
            }
            .padding(Spacing.md)
            .frame(minHeight: Spacing.touchTarget)
            .belloCard(cornerRadius: Radius.tile, elevation: .e1)
        }
        .buttonStyle(.plain)
        .accessibilityIdentifier(identifier)
    }

    /// "Legs, session 3 of 6" for a visit booked into the plan; "Legs: next is session 3 of 6" for the plan she is in
    /// when this visit is not one of its sessions.
    private func planTitle(_ plan: PreVisitChecklist.Plan) -> Text {
        let name = plan.name
        let total = plan.progress.totalSessions
        if plan.isThisVisitsPlan, let session = plan.thisVisitsSession ?? plan.progress.currentSessionNumber {
            return Text(spoken: LocalizedStringResource(
                "appointment.plan.progress", defaultValue: "\(name), session \(session) of \(total)"
            ), locale: locale)
        }
        guard let next = plan.progress.currentSessionNumber else {
            return Text(spoken: LocalizedStringResource(
                "appointment.plan.finished", defaultValue: "\(name): all sessions done"
            ), locale: locale)
        }
        return Text(spoken: LocalizedStringResource(
            "appointment.plan.next", defaultValue: "\(name): next is session \(next) of \(total)"
        ), locale: locale)
    }

    private func perform(_ action: AppointmentAction, visit: VisitContext) {
        let id = visit.appointment.id
        switch action {
        case .beforeYouStart: sheet = .beforeYouStart(appointmentID: id)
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

    private func serviceLine(_ appointment: Appointment, formatters: Formatters) -> String {
        "\(appointment.serviceName) · \(formatters.duration(minutes: appointment.totalMinutes))"
    }

    private var actionFailed: Binding<Bool> {
        Binding(get: { viewModel.actionErrorMessage != nil }, set: { if !$0 { viewModel.dismissActionError() } })
    }
}
