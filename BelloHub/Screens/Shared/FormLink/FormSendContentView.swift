//
//  FormSendContentView.swift
//  BelloHub
//

import SwiftUI

/// The body of "Send form" (D132, prototype `sendLink`, `sendCreate`, `sendFree`): who it is for, which form, the
/// individual-link note and "Create link"; then the link's status (`FormLinkStatusView`). Creating a link sends
/// nothing: she shares it.
struct FormSendContentView<NewForm: View>: View {
    @State private var viewModel: FormSendViewModel
    @Environment(\.dismiss) private var dismiss
    @Environment(\.locale) private var locale
    @Environment(ToastService.self) private var toasts: ToastService?

    private let offersNewForm: Bool
    private let newForm: (_ onSaved: @escaping (CustomForm) -> Void) -> NewForm

    init(
        clientID: UUID, linkID: UUID?, links: FormLinkService, vault: VaultService,
        forms: (any FormVersionProviding)?, professions: [ProfessionID], locale: Locale, offersNewForm: Bool,
        newForm: @escaping (_ onSaved: @escaping (CustomForm) -> Void) -> NewForm
    ) {
        _viewModel = State(initialValue: FormSendViewModel(
            clientID: clientID, linkID: linkID, links: links, vault: vault, forms: forms,
            professions: professions, locale: locale
        ))
        self.offersNewForm = offersNewForm
        self.newForm = newForm
    }

    var body: some View {
        NavigationStack {
            content
                .background(Palette.bg)
                .navigationTitle(Text("formSend.title"))
                .navigationBarTitleDisplayMode(.inline)
                .toolbar {
                    ToolbarItem(placement: .cancellationAction) {
                        Button(role: .close) { dismiss() }
                            .accessibilityIdentifier("formSend.closeButton")
                            .keyboardShortcut(.cancelAction)
                    }
                }
        }
        .task { await viewModel.loadAsync() }
        .presentationDetents([.large])
        .belloSheet(isPresented: $viewModel.showsPro) { PaywallSheet() }
        .belloSheet(isPresented: $viewModel.showsCreate) {
            newForm { saved in
                viewModel.showsCreate = false
                viewModel.formCreated(saved)
            }
        }
        .systemSheet(isPresented: sharing) {
            if let request = viewModel.sharing {
                FormLinkShareSheet(url: request.url) { channel in viewModel.didShare(via: channel) }
                    .presentationDetents([.medium, .large])
            }
        }
        .onChange(of: viewModel.copiedAt) { _, copied in
            guard copied != nil else { return }
            toasts?.show(String(localized: LocalizedStringResource("formLink.toast.copied").localized(in: locale)))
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
        case .choosing:
            choosing
        case .link:
            FormLinkStatusView(viewModel: viewModel, onCancelled: linkCancelled)
        }
    }

    // MARK: - Choosing

    private var choosing: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                ScreenIntro("formSend.intro")
                    .accessibilityIdentifier("formSend.intro")
                if let client = viewModel.client {
                    SectionHeader(title: "formSend.to")
                    recipient(client)
                }
                SectionHeader(title: "formSend.form")
                choiceList
                // Level 1 (D125): it only informs, so a line with no box.
                StatusLine(text: Text("formSend.notice.message"), icon: .lock)
                    .padding(.top, Spacing.lg)
                    .accessibilityIdentifier("formSend.notice")
                errorLine
            }
            .padding(.horizontal, Spacing.gutter)
            .padding(.vertical, Spacing.md)
        }
        .accessibilityIdentifier("formSend.choose")
        .safeAreaInset(edge: .bottom) { createButton }
    }

    private func recipient(_ client: Client) -> some View {
        ListCard {
            ListRowContent(title: Text(verbatim: client.name)) {
                PhotoAvatar(name: client.name, ownerID: client.id, size: 44)
            } details: {
                EmptyView()
            }
            .padding(Spacing.md)
            .accessibilityElement(children: .combine)
        }
        .accessibilityIdentifier("formSend.client")
    }

    @ViewBuilder
    private var choiceList: some View {
        if viewModel.choices.isEmpty {
            InlineNotice(style: .info, title: "formSend.empty.title", message: "formSend.empty.message")
                .accessibilityIdentifier("formSend.empty")
        }
        VStack(spacing: Spacing.sm) {
            ForEach(viewModel.choices) { choice in
                ChoiceCard(
                    title: title(of: choice), subtitle: Text(details(of: choice)),
                    detail: choice.needsPro ? Text("formSend.pro") : nil,
                    isSelected: viewModel.selectedID == choice.id,
                    identifier: "formSend.choice.\(choice.target.isHealth ? "health" : choice.id)"
                ) { viewModel.select(choice) }
            }
            if offersNewForm { createRow }
        }
    }

    /// "Create new form": the last row (Pro). It opens the builder, which comes back with the new form chosen.
    private var createRow: some View {
        Button {
            if viewModel.canCreateForms { viewModel.showsCreate = true } else { viewModel.showsPro = true }
        } label: {
            ListRowContent(
                title: Text("formSend.create.title"), titleColor: Palette.roseText,
                accessories: [.chevron]
            ) {
                IconTile(icon: .plus, tint: .neutral)
            } details: {
                Text("formSend.create.detail")
            } badges: {
                if !viewModel.canCreateForms { StatusChip(label: "formSend.pro", style: StatusPalette.pending) }
            }
            .padding(Spacing.md)
            .contentShape(Rectangle())
        }
        .buttonStyle(ChoicePressStyle())
        .belloCard()
        .accessibilityIdentifier("formSend.createForm")
    }

    @ViewBuilder
    private var errorLine: some View {
        if let message = viewModel.errorMessage {
            StatusLine(text: Text(verbatim: message), icon: .alert, tone: .attention)
                .padding(.top, Spacing.row)
                .accessibilityIdentifier("formSend.error")
        }
    }

    private var createButton: some View {
        Button { viewModel.createLink() } label: { Text("formSend.createLink") }
            .buttonStyle(.belloPrimary)
            .buttonLoading(viewModel.isWorking)
            .disabled(viewModel.selected == nil && !viewModel.isWorking)
            .padding(.horizontal, Spacing.gutter)
            .padding(.vertical, Spacing.md)
            .background(Palette.bg)
            .accessibilityIdentifier("formSend.createLinkButton")
    }

    // MARK: - Words

    private func title(of choice: FormSendChoice) -> Text {
        guard let title = choice.title else { return Text("formSend.choice.health") }
        return Text(verbatim: title)
    }

    /// "6 questions · version 3": two strings, so the count's plural never depends on the version.
    private func details(of choice: FormSendChoice) -> String {
        FormLinkWords.questions(choice.questionCount, locale: locale) + " · "
            + FormLinkWords.version(choice.target.version, locale: locale)
    }

    private func linkCancelled() {
        toasts?.show(String(localized: LocalizedStringResource("formLink.toast.cancelled").localized(in: locale)))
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
