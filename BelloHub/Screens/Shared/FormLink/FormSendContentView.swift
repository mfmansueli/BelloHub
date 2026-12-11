//
//  FormSendContentView.swift
//  BelloHub
//

import SwiftUI

/// The send sheet (D163, F4): who it is for and the form, each with Change (or the list of forms, the new one first),
/// the message as the client gets it, and the send button, which makes the link and opens the client's chat with it
/// in one touch (D179; the share sheet when she has no number). What stops a link is said where she is, with the way
/// out; the client and the form stay chosen.
struct FormSendContentView<NewForm: View>: View {
    @State private var viewModel: FormSendViewModel
    @State private var fix: FormSendFix?
    @Environment(\.dismiss) private var dismiss
    @Environment(\.locale) private var locale
    @Environment(ToastService.self) private var toasts: ToastService?
    @Environment(SubscriptionService.self) private var subscription: SubscriptionService?

    private let offersNewForm: Bool
    /// Opens her chat with the link once it is ready ("Remind" in Documents, CV-DO1), one time.
    private let remindsAtOnce: Bool
    @State private var reminded = false
    private let newForm: (
        _ clientName: String?, _ start: FormSendCreateStart, _ onSaved: @escaping (CustomForm) -> Void
    ) -> NewForm

    init(
        viewModel: FormSendViewModel, offersNewForm: Bool, remindsAtOnce: Bool = false,
        newForm: @escaping (
            _ clientName: String?, _ start: FormSendCreateStart, _ onSaved: @escaping (CustomForm) -> Void
        ) -> NewForm
    ) {
        _viewModel = State(initialValue: viewModel)
        self.offersNewForm = offersNewForm
        self.remindsAtOnce = remindsAtOnce
        self.newForm = newForm
    }

    var body: some View {
        NavigationStack {
            content
                .onClientMist(viewModel.clientID)
                .navigationTitle(titleText)
                .navigationBarTitleDisplayMode(.inline)
                .toolbar { toolbar }
                .navigationDestination(item: $viewModel.answer) { answer in
                    if answer.isConsent {
                        ConsentCopyScreen(clientID: answer.clientID, consentID: answer.answerID)
                    } else if answer.isHealth {
                        HealthFormAnswerView(clientID: answer.clientID, formID: answer.answerID)
                    } else {
                        FormResponseReviewView(
                            clientID: answer.clientID, responseID: answer.answerID, offersAbout: false
                        )
                    }
                }
                .navigationDestination(item: $fix) { fix in
                    switch fix {
                    case .bookingPage: BookingSettingsView()
                    case .healthForm: FormTemplatesView()
                    }
                }
        }
        .task { await viewModel.loadAsync() }
        .task(id: viewModel.message?.text) { await remindOnce() }
        .presentationDetents([.large])
        .presentationDragIndicator(.visible)
        .belloSheet(isPresented: $viewModel.showsPro) { FormsProSheet() }
        .belloSheet(item: $viewModel.creating) { start in
            newForm(viewModel.client?.name, start) { saved in
                viewModel.creating = nil
                viewModel.formCreated(saved)
            }
        }
        .onChange(of: viewModel.copiedAt) { _, copied in
            guard copied != nil else { return }
            toasts?.show(words("formLink.toast.copied"))
        }
        .onChange(of: fix) { old, new in
            if old != nil, new == nil { viewModel.problemMayBeFixed() }
        }
        .onChange(of: subscription?.hasActivePlan) { viewModel.accessChanged() }
        .onChange(of: viewModel.hasSent) { _, sent in if sent { dismiss() } }
        .onChange(of: viewModel.visitID) { if viewModel.isBatch { viewModel.visitChanged() } }
        .systemSheet(isPresented: batchSharing) {
            if let shareText = viewModel.sender.shareText {
                MessageShareSheet(text: shareText) { viewModel.sender.shareFinished($0) }
                    .presentationDetents([.medium, .large])
            }
        }
    }

    /// The record's Send of several shares from here; one link shares from its status (`ClientSendControls`).
    private var batchSharing: Binding<Bool> {
        Binding(
            get: { viewModel.isBatch && viewModel.sender.shareText != nil },
            set: { if !$0 { viewModel.sender.shareFinished(nil) } }
        )
    }

    @ToolbarContentBuilder
    private var toolbar: some ToolbarContent {
        ToolbarItem(placement: .cancellationAction) {
            if viewModel.phase == .choosingClient, viewModel.client != nil {
                Button { viewModel.keepClient() } label: {
                    Label { Text("formSend.client.back") } icon: { Image(icon: .back) }
                }
                .accessibilityIdentifier("formSend.client.backButton")
            } else {
                Button(role: .close) { dismiss() }
                    .accessibilityIdentifier("formSend.closeButton")
                    .keyboardShortcut(.cancelAction)
            }
        }
        if case .link = viewModel.phase, viewModel.linkState?.isOpen == true {
            ToolbarItem(placement: .primaryAction) { FormLinkMenu(viewModel: viewModel) }
        }
    }

    private var titleText: Text {
        if viewModel.phase == .choosingClient { return Text("formSend.who.title") }
        if viewModel.isBatch, viewModel.phase == .choosing, let client = viewModel.client {
            // F8a: "Send to Ana".
            let name = client.name.split(separator: " ").first.map(String.init) ?? client.name
            return Text(LocalizedStringResource("formSend.batch.title", defaultValue: "Send to \(name)"))
        }
        return Text(viewModel.purpose == .signature ? "consentSend.title" : "formSend.title")
    }

    // MARK: - States

    @ViewBuilder
    private var content: some View {
        switch viewModel.phase {
        case .loading:
            ListLoadingView(rows: 3)
                .padding(Spacing.gutter)
                .frame(maxHeight: .infinity, alignment: .top)
                .accessibilityIdentifier("formSend.loading")
        case .missing:
            EmptyState(icon: .user, title: "clientMessage.missing.title", message: "clientMessage.missing.message")
                .accessibilityIdentifier("formSend.missing")
                .centeredOnScreen()
        case .failed:
            EmptyState(
                icon: .alert, title: Text("clientProfile.error.title"), message: Text("clientProfile.error.message"),
                actions: [
                    .primary(Text("formSend.tryAgain"), id: "formSend.retryButton", action: viewModel.load)
                ]
            )
            .accessibilityIdentifier("formSend.failed")
            .centeredOnScreen()
        case .choosingClient:
            FormSendClientStep(viewModel: viewModel)
        case .choosing:
            choosing
        case .link:
            FormLinkStatusView(viewModel: viewModel)
        }
    }

    // MARK: - Choosing

    private var choosing: some View {
        ScrollView {
            if viewModel.isBatch { batch } else { single }
        }
        .accessibilityIdentifier("formSend.choose")
        .belloSearch(text: $viewModel.query, isOn: viewModel.showsSearch && !viewModel.showsTickedFirst)
        .safeAreaInset(edge: .bottom) { createButton }
    }

    /// F8a (D250): "What" only, several at once, one message.
    private var batch: some View {
        StaggeredStack(spacing: 0) {
            if !viewModel.visits.isEmpty {
                FormSendVisitRow(viewModel: viewModel)
                    .padding(.top, Spacing.sm)
            }
            FormSendFormsNotice(viewModel: viewModel)
                .padding(.top, Spacing.sm)
            FormSendFormList(
                viewModel: viewModel, offersNewForm: offersNewForm && viewModel.canCreateForms, ticks: true
            )
            .disabled(viewModel.isWorking)
            if let problem = viewModel.problem {
                FormSendProblemNotice(problem: problem) { fix = $0 }
                    .padding(.top, Spacing.row)
            }
            // F8a (#21): no message bubble between the list and Send; the text opens ready in her chat, where she can
            // still change it, and one line says so.
            StatusLine(text: Text("formSend.batch.messageNote"), icon: .chat)
                .padding(.top, Spacing.lg)
                .accessibilityIdentifier("formSend.batch.messageNote")
            StatusLine(text: Text("formSend.notice.message"), icon: .lock)
                .padding(.top, Spacing.sm)
                .accessibilityIdentifier("formSend.notice")
        }
        .padding(.horizontal, Spacing.gutter)
        .padding(.bottom, Spacing.md)
    }

    private var single: some View {
        StaggeredStack(spacing: 0) {
            FormSendTargetCard(viewModel: viewModel)
                .padding(.top, Spacing.sm)
            if !viewModel.visits.isEmpty {
                FormSendVisitRow(viewModel: viewModel)
                    .padding(.top, Spacing.sm)
            }
            if viewModel.purpose == .signature, viewModel.isMinorClient {
                // 12.3: for someone under 18 the guardian reads, signs and takes the selfie on the page.
                StatusLine(text: Text("consentSend.minor"), icon: .info)
                    .padding(.top, Spacing.sm)
                    .accessibilityIdentifier("formSend.minor")
            }
            if (!viewModel.showsOnlySelected || viewModel.selected == nil) && viewModel.recentChoices.isEmpty {
                SectionHeader(title: viewModel.purpose == .signature ? "consentSend.list" : "formSend.form")
            }
            FormSendFormsNotice(viewModel: viewModel)
            FormSendFormList(viewModel: viewModel, offersNewForm: offersNewForm && viewModel.canCreateForms)
                .disabled(viewModel.isWorking)
            if let problem = viewModel.problem {
                FormSendProblemNotice(problem: problem) { fix = $0 }
                    .padding(.top, Spacing.row)
            }
            if let sentence = viewModel.messageSentence { FormSendMessagePreview(sentence: sentence) }
            VStack(alignment: .leading, spacing: Spacing.sm) {
                if !viewModel.showsOnlySelected, viewModel.canCreateForms {
                    Text("formSend.notListed")
                        .font(Typography.footnote)
                        .foregroundStyle(Palette.ink2)
                        .fixedSize(horizontal: false, vertical: true)
                        .accessibilityIdentifier("formSend.notListed")
                }
                // Level 1 (D125): it only informs, so a line with no box.
                StatusLine(text: Text("formSend.notice.message"), icon: .lock)
                    .accessibilityIdentifier("formSend.notice")
            }
            .padding(.top, Spacing.lg)
        }
        .padding(.horizontal, Spacing.gutter)
        .padding(.bottom, Spacing.md)
    }

    private var createButton: some View {
        FloatingDock {
            VStack(spacing: Spacing.sm) {
                if viewModel.isBatch, viewModel.sender.chatsFailed {
                    StatusLine(text: Text("appointment.share.title"), icon: .alert, tone: .attention)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .accessibilityIdentifier("formSend.chatsFailed")
                }
                Button { if viewModel.isBatch { viewModel.sendBatch() } else { viewModel.createLink() } } label: {
                    if viewModel.problem == .offline {
                        Label { Text("formSend.tryAgain") } icon: { Image(icon: .refresh) }
                    } else {
                        ClientSendLabel(
                            main: viewModel.sender.main(for: viewModel.recipient), shareTitle: "formLink.share"
                        )
                    }
                }
                .buttonStyle(.belloPrimary)
                .buttonLoading(viewModel.isWorking)
                .disabled(!viewModel.canPressSend && !viewModel.isWorking)
                .accessibilityValue(viewModel.isWorking ? Text("formSend.creating") : Text(verbatim: ""))
                .accessibilityIdentifier("formSend.createLinkButton")
            }
        }
    }

    // MARK: - Words

    private func words(_ resource: LocalizedStringResource) -> String {
        String(localized: resource.localized(in: locale))
    }

    /// "Remind" (CV-DO1): the same send as the link's main button, once its message is ready and only while it opens.
    private func remindOnce() async {
        guard remindsAtOnce, !reminded, viewModel.linkState?.isOpen == true, let text = viewModel.message?.text else {
            return
        }
        reminded = true
        await viewModel.sender.sendAsync(text, to: viewModel.recipient)
    }

}

#if DEBUG
#Preview {
    let vault = VaultService(repository: InMemoryClientRecordRepository())
    FormSendSheet(clientID: UUID())
        .environment(vault)
        .environment(FormLinkService(vault: vault, inbox: OfflineInboxRepository(), queue: nil))
}
#endif
