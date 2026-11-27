//
//  BeforeYouStartContentView.swift
//  BelloHub
//

import SwiftUI

/// The body of 3.3: what to know about the client before she starts, in one glance. It shows what the client told her
/// (allergies, her notes), the plan she is in, her last visit and the checks against the service. It informs and never
/// blocks (D16). Her health answers stay on the Health and consent screen, one tap away.
struct BeforeYouStartContentView: View {
    @State private var viewModel: BeforeYouStartViewModel
    @State private var recordRoute: RecordRoute?
    @State private var visitFlow: TreatmentFlowRequest?
    @State private var healthStart: ClientHealthStart?
    @State private var agendaSheet: AgendaSheet?
    @Environment(\.dismiss) private var dismiss
    @Environment(\.locale) private var locale

    init(
        appointmentID: UUID, appointments: AppointmentService, vault: VaultService, profile: ProfileService,
        toasts: ToastService
    ) {
        _viewModel = State(initialValue: BeforeYouStartViewModel(
            appointmentID: appointmentID, appointments: appointments, vault: vault, profile: profile, toasts: toasts
        ))
    }

    var body: some View {
        NavigationStack {
            content
                .background(Palette.bg)
                .recordDestination(item: $recordRoute)
                .navigationDestination(item: $healthStart) { start in
                    if let clientID = viewModel.visit?.client.id { ClientHealthView(clientID: clientID, start: start) }
                }
                .navigationTitle(Text("beforeYouStart.title"))
                .navigationBarTitleDisplayMode(.inline)
                .toolbar {
                    ToolbarItem(placement: .cancellationAction) {
                        Button { dismiss() } label: { Text("common.close") }
                            .accessibilityIdentifier("beforeYouStart.closeButton")
                            .keyboardShortcut(.cancelAction)
                    }
                }
        }
        .task { await viewModel.loadAsync() }
        .onChange(of: viewModel.didComplete) { _, completed in if completed { dismiss() } }
        .confirmationDialog(
            Text("appointment.register.title"), isPresented: $viewModel.offersToRegister, titleVisibility: .visible
        ) {
            Button { visitFlow = viewModel.visitFlowRequest } label: { Text("appointment.register.now") }
                .accessibilityIdentifier("beforeYouStart.registerNowButton")
            Button(role: .cancel) { viewModel.finishAfterCompleting() } label: {
                Text("appointment.register.later")
            }
            .accessibilityIdentifier("beforeYouStart.registerLaterButton")
        } message: {
            Text("appointment.register.message")
        }
        .treatmentFlow(item: $visitFlow)
        .agendaSheet(item: $agendaSheet)
        // Back from the visit form opened after completing: the sheet's job is done.
        .onChange(of: visitFlow) { old, new in if old != nil, new == nil { viewModel.finishAfterCompleting() } }
        .presentationDetents([.large])
        .presentationBackground(Palette.bg)
    }

    // MARK: - States

    @ViewBuilder
    private var content: some View {
        if let visit = viewModel.visit, let checklist = viewModel.checklist {
            overview(visit, checklist)
        } else {
            VisitStateView(
                prefix: "beforeYouStart", isMissing: viewModel.isMissing, errorMessage: viewModel.errorMessage,
                retry: viewModel.load
            )
        }
    }

    // MARK: - Overview

    private func overview(_ visit: VisitContext, _ checklist: PreVisitChecklist) -> some View {
        let formatters = viewModel.business.formatters(displayLocale: locale)
        let now = Date()
        return ScrollView {
            VStack(alignment: .leading, spacing: Spacing.lg) {
                VisitSummaryRow(visit: visit, formatters: formatters, now: now, identifier: "beforeYouStart.summary")
                if let message = viewModel.actionErrorMessage {
                    ErrorNotice(
                        message: message, actionTitle: "appointment.error.dismiss", action: viewModel.dismissActionError
                    )
                    .accessibilityIdentifier("beforeYouStart.saveError")
                }
                if hasImportant(checklist) { important(checklist, formatters: formatters) }
                if checklist.remindsPhotos { photoReminder(serviceName: visit.appointment.serviceName) }
                if let plan = checklist.plan { planRow(plan, clientID: visit.client.id) }
                if let previous = viewModel.records.previousVisit {
                    BeforeYouStartLastVisit(
                        visit: previous, rememberToday: viewModel.records.rememberToday, formatters: formatters,
                        now: now, loadThumbnail: viewModel.thumbnail(for:),
                        onOpen: { recordRoute = .visit(recordID: previous.id) }
                    )
                } else if let last = checklist.lastVisit {
                    // A past booking with nothing written: only its day and service are known.
                    lastVisit(last, formatters: formatters, now: now)
                }
                PreVisitChecksCard(
                    checklist: checklist, serviceName: visit.appointment.serviceName, formatters: formatters, now: now,
                    onRecord: { healthStart = $0 }
                )
                if HealthFormRequestRule.offers(checklist: checklist, appointment: visit.appointment, now: now) {
                    // The same step the appointment offers under its checks (D62-6), so the line is not a dead end.
                    Button {
                        agendaSheet = .clientMessage(ClientMessageRequest(
                            clientID: visit.client.id, kind: .healthForm(appointmentID: visit.appointment.id)
                        ))
                    } label: {
                        Label { Text("appointment.sendHealthForm") } icon: { Image(icon: .document) }
                    }
                    .buttonStyle(.belloSecondary)
                    .accessibilityIdentifier("beforeYouStart.sendHealthFormButton")
                }
                NavigationLink { ClientHealthView(clientID: visit.client.id) } label: {
                    Text("beforeYouStart.openHealth")
                        .font(Typography.metaStrong).foregroundStyle(Palette.roseText)
                        .frame(minHeight: Spacing.touchTarget, alignment: .leading)
                }
                .accessibilityIdentifier("beforeYouStart.healthLink")
            }
            .padding(.horizontal, Spacing.gutter)
            .padding(.vertical, Spacing.md)
        }
        // The identifier goes on the scroll view before the inset: after it, it would rename the bar's buttons too.
        .accessibilityIdentifier("beforeYouStart.overview")
        .safeAreaInset(edge: .bottom) { bottomBar }
    }

    private func hasImportant(_ checklist: PreVisitChecklist) -> Bool {
        !checklist.allergies.isEmpty || checklist.importantNote != nil || !checklist.sensitivities.isEmpty
            || !checklist.preferences.isEmpty
    }

    private func important(_ checklist: PreVisitChecklist, formatters: Formatters) -> some View {
        VStack(alignment: .leading, spacing: Spacing.sm) {
            Text("beforeYouStart.important").font(Typography.section).foregroundStyle(Palette.ink)
                .accessibilityAddTraits(.isHeader)
            VStack(alignment: .leading, spacing: Spacing.sm) {
                if !checklist.allergies.isEmpty {
                    Text(spoken: LocalizedStringResource(
                        "appointment.allergy", defaultValue: "Allergy: \(formatters.list(checklist.allergies))"
                    ), locale: locale)
                    .font(Typography.bodyStrong).foregroundStyle(Palette.coralText)
                    .accessibilityIdentifier("beforeYouStart.allergies")
                }
                if let note = checklist.importantNote {
                    Text(verbatim: note).font(Typography.body).foregroundStyle(Palette.ink)
                        .accessibilityIdentifier("beforeYouStart.note")
                }
                if !checklist.sensitivities.isEmpty {
                    Text(verbatim: formatters.list(checklist.sensitivities))
                        .font(Typography.meta).foregroundStyle(Palette.ink2)
                }
                if !checklist.preferences.isEmpty {
                    Text(verbatim: formatters.list(checklist.preferences))
                        .font(Typography.meta).foregroundStyle(Palette.ink2)
                }
                Label {
                    Text(spoken: LocalizedStringResource("beforeYouStart.noted"), locale: locale)
                } icon: { Image(icon: .lock) }
                    .font(Typography.footnote).foregroundStyle(Palette.ink2)
            }
            .padding(Spacing.md)
            .frame(maxWidth: .infinity, alignment: .leading)
            .belloCard(cornerRadius: Radius.tile)
            .accessibilityElement(children: .combine)
            .accessibilityIdentifier("beforeYouStart.important")
        }
    }

    /// The service's own reminder she switched on in Services (WORK-17): said here, where the photos are taken.
    private func photoReminder(serviceName: String) -> some View {
        InlineNotice(style: .info, title: Text(spoken: LocalizedStringResource(
            "beforeYouStart.photoReminder",
            defaultValue: "Take the before and after photos. You set this reminder for \(serviceName)."
        ), locale: locale))
        .accessibilityIdentifier("beforeYouStart.photoReminder")
    }

    private func planRow(_ plan: PreVisitChecklist.Plan, clientID: UUID) -> some View {
        let formatters = viewModel.business.formatters(displayLocale: locale)
        let session = plan.thisVisitsSession ?? plan.progress.currentSessionNumber ?? plan.progress.totalSessions
        let total = plan.progress.totalSessions
        let every = formatters.weeks(plan.intervalWeeks)
        return NavigationLink { SessionPlanView(clientID: clientID, planID: plan.planID) } label: {
            HStack(spacing: Spacing.row) {
                Image(icon: .repeatArrows).iconFont(17, weight: .medium)
                    .foregroundStyle(Palette.sageText).accessibilityHidden(true)
                VStack(alignment: .leading, spacing: Spacing.xxs) {
                    Text(verbatim: plan.name).font(Typography.bodyStrong).foregroundStyle(Palette.sageText)
                    Text(spoken: LocalizedStringResource(
                        "clientProfile.plan.progress", defaultValue: "Session \(session) of \(total) · every \(every)"
                    ), locale: locale)
                    .font(Typography.meta).foregroundStyle(Palette.sageText)
                }
                Spacer(minLength: Spacing.sm)
                Image(icon: .forward).iconFont(13, weight: .semibold)
                    .foregroundStyle(Palette.sageText).flipsForRightToLeftLayoutDirection(true)
                    .accessibilityHidden(true)
            }
            .padding(Spacing.md)
            .frame(maxWidth: .infinity, minHeight: Spacing.touchTarget)
            .background(Palette.sageWash, in: RoundedRectangle(cornerRadius: Radius.tile, style: .continuous))
        }
        .buttonStyle(.plain)
        .accessibilityIdentifier("beforeYouStart.planLink")
    }

    private func lastVisit(_ visit: Appointment, formatters: Formatters, now: Date) -> some View {
        VStack(alignment: .leading, spacing: Spacing.xxs) {
            Text("beforeYouStart.lastVisit").font(Typography.metaStrong).foregroundStyle(Palette.ink2)
            Text(spoken: "\(visit.serviceName) · \(formatters.recentDate(visit.startsAt, now: now))", locale: locale)
                .font(Typography.body).foregroundStyle(Palette.ink)
        }
        .padding(Spacing.md)
        .frame(maxWidth: .infinity, alignment: .leading)
        .belloCard(cornerRadius: Radius.tile)
        .accessibilityElement(children: .combine)
        .accessibilityIdentifier("beforeYouStart.lastVisit")
    }

    /// Start the record (primary until the visit can be completed), and Mark completed once it has started.
    @ViewBuilder
    private var bottomBar: some View {
        if viewModel.canStartVisit || viewModel.canComplete {
            VStack(spacing: Spacing.sm) {
                if viewModel.canStartVisit { startButton }
                if viewModel.canComplete { completeButton }
            }
            .padding(.horizontal, Spacing.gutter)
            .padding(.vertical, Spacing.md)
            .background(Palette.bg)
        }
    }

    private var startButton: some View {
        Button { visitFlow = viewModel.visitFlowRequest } label: {
            Text(viewModel.records.record == nil ? "clientRecord.register" : "visitDetail.draft.continue")
        }
        .buttonStyle(viewModel.canComplete ? .belloSecondary : .belloPrimary)
        .accessibilityIdentifier("beforeYouStart.startButton")
    }

    private var completeButton: some View {
        Button { viewModel.complete() } label: {
            if viewModel.isWorking { ProgressView() } else { Text("appointment.action.complete") }
        }
        .buttonStyle(.belloPrimary)
        .disabled(viewModel.isWorking)
        .accessibilityIdentifier("beforeYouStart.completeButton")
    }
}
