//
//  SessionPlanContentView.swift
//  BelloHub
//

import SwiftUI

/// The body of 4.8, a treatment plan (D62-9), pushed on her mist (CV-SO7). A new plan is its form, with the timeline the
/// numbers would give. A stored plan shows where the client is first (the timeline), then its details. Save is in the
/// corner (D271, `editorToolbar`); "Book session n" is the one action at the bottom while the plan runs and the form
/// is saved. Finishing, stopping and resuming are in the toolbar menu. No prices, no advice: only the rhythm she chose.
struct SessionPlanContentView: View {
    @State private var viewModel: SessionPlanViewModel
    @State private var agendaSheet: AgendaSheet?
    @State private var confirmsStop = false
    @Environment(\.locale) private var locale

    init(
        clientID: UUID, planID: UUID?, vault: VaultService, appointments: AppointmentService, profile: ProfileService,
        toasts: ToastService
    ) {
        _viewModel = State(initialValue: SessionPlanViewModel(
            clientID: clientID, planID: planID, vault: vault, appointments: appointments, profile: profile,
            toasts: toasts
        ))
    }

    private var formatters: Formatters { viewModel.business.formatters(displayLocale: locale) }

    var body: some View {
        content
            .onClientMist(viewModel.clientID)
            .navigationTitle(Text(viewModel.isNew ? "sessionPlan.newTitle" : "sessionPlan.title"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                if viewModel.existing != nil {
                    ToolbarItem(placement: .topBarTrailing) { actionsMenu }
                }
            }
            .task {
                await viewModel.loadAsync()
                viewModel.startListening()
            }
            .onDisappear { viewModel.stopListening() }
            .agendaSheet(item: $agendaSheet)
    }

    // MARK: - States

    @ViewBuilder
    private var content: some View {
        if viewModel.client != nil {
            form
        } else if viewModel.isMissing {
            EmptyState(
                icon: .layers, title: Text("sessionPlan.missing.title"),
                message: Text("sessionPlan.missing.message")
            )
            .accessibilityIdentifier("sessionPlan.missing")
            .centeredOnScreen()
        } else {
            VisitStateView(
                prefix: "sessionPlan", isMissing: false, errorMessage: viewModel.errorMessage, retry: viewModel.load
            )
        }
    }

    // MARK: - Form

    private var form: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Spacing.lg) {
                if viewModel.isNew {
                    ScreenIntro("sessionPlan.subtitle")
                }
                statusNotice
                if let message = viewModel.saveErrorMessage {
                    ErrorNotice(
                        message: message, actionTitle: "appointment.error.dismiss", action: viewModel.dismissSaveError
                    )
                    .accessibilityIdentifier("sessionPlan.saveError")
                }
                if viewModel.isNew {
                    SessionPlanFormFields(viewModel: viewModel)
                    SessionPlanTimelineCard(progress: viewModel.timeline, formatters: formatters)
                } else {
                    SessionPlanTimelineCard(progress: viewModel.timeline, formatters: formatters)
                    SectionHeader(title: "sessionPlan.details")
                    SessionPlanFormFields(viewModel: viewModel)
                }
            }
            .padding(.horizontal, Spacing.gutter)
            .padding(.vertical, Spacing.md)
        }
        .scrollDismissesKeyboard(.interactively)
        .accessibilityIdentifier("sessionPlan.form")
        .safeAreaInset(edge: .bottom) { bookBar }
        .editorToolbar(
            hasChanges: viewModel.isEdited, canSave: SessionPlanRules.canSave(viewModel.draft),
            needsChange: !viewModel.isNew, isSaving: viewModel.isSaving, presentation: .pushed,
            idPrefix: "sessionPlan", onSave: viewModel.save
        )
    }

    /// Why a stored plan has nothing to book: it ended (with Resume), or every session is done (with Mark as finished).
    @ViewBuilder
    private var statusNotice: some View {
        switch viewModel.status {
        // Level 2 (D125): a state with one step, not urgent; the explanation is the row's hint.
        case .finished, .stopped:
            ActionLine(
                text: endedTitle, actionTitle: Text("sessionPlan.resume"), identifier: "sessionPlan.resumeButton",
                hint: Text("sessionPlan.ended.message"), action: viewModel.resume
            )
        case .allDone:
            ActionLine(
                text: Text("sessionPlan.allDone.title"), actionTitle: Text("sessionPlan.finish"),
                identifier: "sessionPlan.finishButton", hint: Text("sessionPlan.allDone.message")
            ) { viewModel.end(.finished) }
        case .active, nil:
            EmptyView()
        }
    }

    /// "Finished on 12 May" / "Stopped on 12 May".
    private var endedTitle: Text {
        let day = viewModel.existing?.endedAt.map(formatters.shortDate) ?? ""
        let resource: LocalizedStringResource = viewModel.status == .finished
            ? LocalizedStringResource("sessionPlan.ended.finished", defaultValue: "Finished on \(day)")
            : LocalizedStringResource("sessionPlan.ended.stopped", defaultValue: "Stopped on \(day)")
        return Text(spoken: resource, locale: locale)
    }

    /// Finish, stop or resume: what she does to the plan as a whole, out of the way.
    private var actionsMenu: some View {
        Menu {
            switch viewModel.status {
            case .active:
                Button { viewModel.end(.finished) } label: {
                    Label { Text("sessionPlan.finish") } icon: { Image(icon: .checkCircle) }
                }
                .accessibilityIdentifier("sessionPlan.menu.finish")
                Button(role: .destructive) { confirmsStop = true } label: {
                    Label { Text("sessionPlan.stop") } icon: { Image(icon: .close) }
                }
                .accessibilityIdentifier("sessionPlan.menu.stop")
            case .allDone:
                Button { viewModel.end(.finished) } label: {
                    Label { Text("sessionPlan.finish") } icon: { Image(icon: .checkCircle) }
                }
                .accessibilityIdentifier("sessionPlan.menu.finish")
            case .finished, .stopped:
                Button { viewModel.resume() } label: {
                    Label { Text("sessionPlan.resume") } icon: { Image(icon: .repeatArrows) }
                }
                .accessibilityIdentifier("sessionPlan.menu.resume")
            case nil:
                EmptyView()
            }
        } label: {
            Image(icon: .ellipsis)
        }
        .accessibilityLabel(Text("sessionPlan.menu.label"))
        // Voice Control: the name as VoiceOver says it, then the short word she is likely to say (P4).
        .accessibilityInputLabels([Text("sessionPlan.menu.label"), Text("voiceControl.more")])
        .accessibilityIdentifier("sessionPlan.menu")
        // On the menu, not its Stop item: the item is gone once the menu closes, the ellipsis button stays.
        .anchoredConfirmation(Text("sessionPlan.stop.confirm.title"), isPresented: $confirmsStop) {
            Button(role: .destructive) { viewModel.end(.stopped) } label: { Text("sessionPlan.stop") }
                .accessibilityIdentifier("sessionPlan.stop.confirmButton")
            Button(role: .cancel) {} label: { Text("common.cancel") }
        } message: {
            Text("sessionPlan.stop.confirm.message")
        }
    }

    // MARK: - Bottom bar

    @ViewBuilder
    /// "Book session n" while the plan runs and the form is saved; nothing while she edits (Save is in the corner).
    @ViewBuilder
    private var bookBar: some View {
        if let session = viewModel.sessionToBook, let sheet = viewModel.bookingSheet {
            Button { agendaSheet = sheet } label: {
                Label {
                    Text(spoken: LocalizedStringResource(
                        "sessionPlan.book", defaultValue: "Book session \(session)"
                    ), locale: locale)
                } icon: { Image(icon: .calendar) }
            }
            .buttonStyle(.belloPrimary)
            .accessibilityIdentifier("sessionPlan.bookButton")
            .padding(.horizontal, Spacing.gutter)
            .padding(.vertical, Spacing.md)
            .motionBar()
        }
    }
}
