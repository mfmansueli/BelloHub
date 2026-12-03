//
//  FormSendContentView.swift
//  BelloHub
//

import SwiftUI

/// The send sheet, as the approved prototype: who it is for (filled in, and changeable), the form (chosen, or the list
/// with the new form first), the one line that says nothing is sent yet, and "Create link". What stops a link is said
/// where she is, with the way out; the client and the form stay chosen.
struct FormSendContentView<NewForm: View>: View {
    @State private var viewModel: FormSendViewModel
    @State private var fix: FormSendFix?
    @Environment(\.dismiss) private var dismiss
    @Environment(\.locale) private var locale
    @Environment(ToastService.self) private var toasts: ToastService?
    @Environment(SubscriptionService.self) private var subscription: SubscriptionService?

    private let offersNewForm: Bool
    private let newForm: (_ clientName: String?, _ onSaved: @escaping (CustomForm) -> Void) -> NewForm

    init(
        viewModel: FormSendViewModel, offersNewForm: Bool,
        newForm: @escaping (_ clientName: String?, _ onSaved: @escaping (CustomForm) -> Void) -> NewForm
    ) {
        _viewModel = State(initialValue: viewModel)
        self.offersNewForm = offersNewForm
        self.newForm = newForm
    }

    var body: some View {
        NavigationStack {
            content
                .background(Palette.bg)
                .navigationTitle(Text(viewModel.phase == .choosingClient ? "formSend.client.title" : "formSend.title"))
                .navigationBarTitleDisplayMode(.inline)
                .toolbar { toolbar }
                .navigationDestination(item: $viewModel.answer) { answer in
                    if answer.isHealth {
                        ClientHealthView(clientID: answer.clientID, formID: answer.answerID)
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
        .presentationDetents([.large])
        .presentationDragIndicator(.visible)
        .belloSheet(isPresented: $viewModel.showsPro) { FormsProSheet(reason: .send) }
        .belloSheet(isPresented: $viewModel.showsCreate) {
            newForm(viewModel.client?.name) { saved in
                viewModel.showsCreate = false
                viewModel.formCreated(saved)
            }
        }
        .systemSheet(isPresented: sharing) {
            if let request = viewModel.sharing {
                FormLinkShareSheet(message: request.message) { channel in viewModel.didShare(via: channel) }
                    .presentationDetents([.medium, .large])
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
    }

    private var sharing: Binding<Bool> {
        Binding(get: { viewModel.sharing != nil }, set: { if !$0 { viewModel.didShare(via: nil) } })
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
            StaggeredStack(spacing: 0) {
                if let client = viewModel.client {
                    SectionHeader(title: "formSend.to")
                    recipient(client)
                }
                SectionHeader(title: "formSend.form")
                formsNotice
                FormSendFormList(viewModel: viewModel, offersNewForm: offersNewForm && viewModel.canCreateForms)
                    .disabled(viewModel.isWorking)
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
                if let problem = viewModel.problem {
                    FormSendProblemNotice(problem: problem) { fix = $0 }
                        .padding(.top, Spacing.row)
                }
            }
            .padding(.horizontal, Spacing.gutter)
            .padding(.bottom, Spacing.md)
        }
        .accessibilityIdentifier("formSend.choose")
        .belloSearch(text: $viewModel.query, isOn: viewModel.showsSearch)
        .safeAreaInset(edge: .bottom) { createButton.motionBar() }
    }

    /// Why the form she came with is not chosen: her forms could not be read, or it is not offered any more.
    @ViewBuilder
    private var formsNotice: some View {
        if viewModel.formsFailed {
            ErrorNotice(
                message: words("formSend.error.load"), actionTitle: "formSend.tryAgain", action: viewModel.load
            )
            .padding(.bottom, Spacing.sm)
            .accessibilityIdentifier("formSend.formsError")
        } else if viewModel.isFormNotOffered {
            InlineNotice(style: .warning, title: "formSend.notOffered.title", message: "formSend.notOffered.message")
                .padding(.bottom, Spacing.sm)
                .accessibilityIdentifier("formSend.notOffered")
        }
    }

    private func recipient(_ client: Client) -> some View {
        ListCard {
            Button { viewModel.changeClient() } label: {
                ListRowContent(title: Text(verbatim: client.name), accessories: [.chevron]) {
                    PhotoAvatar(name: client.name, ownerID: client.id, size: 44)
                } details: {
                    Text("formSend.client.change")
                } badges: {
                    EmptyView()
                }
                .padding(Spacing.md)
                .frame(minHeight: Spacing.touchTarget)
                .contentShape(Rectangle())
            }
            .buttonStyle(.belloRow)
            .disabled(viewModel.isWorking)
            .accessibilityElement(children: .combine)
            .accessibilityHint(Text("formSend.client.change"))
            .accessibilityIdentifier("formSend.client")
        }
    }

    private var createButton: some View {
        Button { viewModel.createLink() } label: {
            if viewModel.problem == .offline {
                Label { Text("formSend.tryAgain") } icon: { Image(icon: .refresh) }
            } else {
                Text("formSend.createLink")
            }
        }
        .buttonStyle(.belloPrimary)
        .buttonLoading(viewModel.isWorking)
        .disabled(!viewModel.canCreateLink && !viewModel.isWorking)
        .padding(.horizontal, Spacing.gutter)
        .padding(.vertical, Spacing.md)
        .background(Palette.bg)
        .accessibilityIdentifier("formSend.createLinkButton")
    }

    // MARK: - Words

    private func words(_ resource: LocalizedStringResource) -> String {
        String(localized: resource.localized(in: locale))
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
