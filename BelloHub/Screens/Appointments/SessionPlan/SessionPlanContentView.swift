//
//  SessionPlanContentView.swift
//  BelloHub
//

import SwiftUI

/// The body of 4.8, a treatment plan (D62-9). A new plan is its form, with the timeline the numbers would give. A
/// stored plan shows where the client is first (the timeline), then its details; the one primary action is "Book
/// session n" while the plan runs and the form is saved, "Save" while she edits. Finishing, stopping and resuming are
/// in the toolbar menu. No prices, no advice: only the rhythm she chose.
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
            .background(Palette.bg)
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
            .confirmationDialog(Text("sessionPlan.stop.confirm.title"), isPresented: $confirmsStop,
                                titleVisibility: .visible) {
                Button(role: .destructive) { viewModel.end(.stopped) } label: { Text("sessionPlan.stop") }
                    .accessibilityIdentifier("sessionPlan.stop.confirmButton")
                Button(role: .cancel) {} label: { Text("common.cancel") }
            } message: {
                Text("sessionPlan.stop.confirm.message")
            }
    }

    // MARK: - States

    @ViewBuilder
    private var content: some View {
        if viewModel.client != nil {
            form
        } else if viewModel.isMissing {
            EmptyState(
                icon: .repeatArrows, title: Text("sessionPlan.missing.title"),
                message: Text("sessionPlan.missing.message")
            )
            .accessibilityIdentifier("sessionPlan.missing")
            .frame(maxHeight: .infinity)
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
                    Text("sessionPlan.subtitle").font(Typography.body).foregroundStyle(Palette.ink2)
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
        .safeAreaInset(edge: .bottom) { bottomBar }
    }

    /// Why a stored plan has nothing to book: it ended (with Resume), or every session is done (with Mark as finished).
    @ViewBuilder
    private var statusNotice: some View {
        switch viewModel.status {
        case .finished, .stopped:
            VStack(alignment: .leading, spacing: Spacing.sm) {
                InlineNotice(style: .info, title: endedTitle, message: Text("sessionPlan.ended.message"))
                Button { viewModel.resume() } label: { Text("sessionPlan.resume") }
                    .buttonStyle(.belloSecondary)
                    .accessibilityIdentifier("sessionPlan.resumeButton")
            }
            .accessibilityElement(children: .contain)
            .accessibilityIdentifier("sessionPlan.endedNotice")
        case .allDone:
            VStack(alignment: .leading, spacing: Spacing.sm) {
                InlineNotice(style: .info, title: "sessionPlan.allDone.title",
                             message: "sessionPlan.allDone.message")
                Button { viewModel.end(.finished) } label: { Text("sessionPlan.finish") }
                    .buttonStyle(.belloSecondary)
                    .accessibilityIdentifier("sessionPlan.finishButton")
            }
            .accessibilityElement(children: .contain)
            .accessibilityIdentifier("sessionPlan.allDoneNotice")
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
    }

    // MARK: - Bottom bar

    @ViewBuilder
    private var bottomBar: some View {
        Group {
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
            } else if viewModel.hasChanges || viewModel.isNew || viewModel.didSave {
                saveButton
            }
        }
        .padding(.horizontal, Spacing.gutter)
        .padding(.vertical, Spacing.md)
        .background(Palette.bg)
    }

    private var saveButton: some View {
        Button { viewModel.save() } label: {
            if viewModel.didSave, !viewModel.hasChanges {
                Text("sessionPlan.saved")
            } else {
                Text(viewModel.isNew ? "sessionPlan.save" : "sessionPlan.saveChanges")
            }
        }
        .buttonStyle(.belloPrimary)
        .buttonLoading(viewModel.isSaving)
        // canSave is false while saving; the loading button already ignores taps, so it is not greyed out too.
        .disabled(!viewModel.isSaving && !viewModel.canSave)
        .accessibilityIdentifier("sessionPlan.saveButton")
    }
}
