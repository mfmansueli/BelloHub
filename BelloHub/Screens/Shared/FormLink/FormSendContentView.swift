//
//  FormSendContentView.swift
//  BelloHub
//

import SwiftUI

/// The send sheet, as the approved prototype: who it is for (filled in, and changeable), the form (chosen, or the list
/// with the new form first), the one line that says nothing is sent yet, and "Create link". What stops a link is said
/// where she is, with the way out; the client and the form stay chosen.
struct FormSendContentView<NewForm: View>: View {
    /// Where she goes to fix what stops a link, over the sheet's own stack, so she comes back to the same point.
    private enum Fix: Hashable {
        case bookingPage
        case healthForm
    }

    @State private var viewModel: FormSendViewModel
    @State private var fix: Fix?
    @Environment(\.dismiss) private var dismiss
    @Environment(\.locale) private var locale
    @Environment(ToastService.self) private var toasts: ToastService?
    @Environment(AgendaDigestService.self) private var digest: AgendaDigestService?
    @Environment(ProfileService.self) private var profile: ProfileService?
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
                        FormResponseReviewView(clientID: answer.clientID, responseID: answer.answerID)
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
        .belloSheet(isPresented: $viewModel.showsPro) { FormsProSheet(reason: .send) }
        .belloSheet(isPresented: $viewModel.showsCreate) {
            newForm(viewModel.client?.name) { saved in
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
        case .choosingClient:
            ClientPickerList(recentIDs: recents.map(\.clientID), detail: detail, onPick: viewModel.pick)
        case .choosing:
            choosing
        case .link:
            FormLinkStatusView(viewModel: viewModel)
        }
    }

    // MARK: - Choosing

    private var choosing: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                if let client = viewModel.client {
                    SectionHeader(title: "formSend.to")
                    recipient(client)
                }
                SectionHeader(title: "formSend.form")
                choiceList
                VStack(alignment: .leading, spacing: Spacing.sm) {
                    if !viewModel.showsOnlySelected {
                        StatusLine(text: Text("formSend.notListed"), icon: .info)
                            .accessibilityIdentifier("formSend.notListed")
                    }
                    // Level 1 (D125): it only informs, so a line with no box.
                    StatusLine(text: Text("formSend.notice.message"), icon: .lock)
                        .accessibilityIdentifier("formSend.notice")
                }
                .padding(.top, Spacing.lg)
                problem
            }
            .padding(.horizontal, Spacing.gutter)
            .padding(.bottom, Spacing.md)
        }
        .accessibilityIdentifier("formSend.choose")
        .safeAreaInset(edge: .bottom) { createButton }
    }

    private func recipient(_ client: Client) -> some View {
        ListCard {
            Button { viewModel.changeClient() } label: {
                ListRowContent(title: Text(verbatim: client.name), accessories: [.chevron]) {
                    PhotoAvatar(name: client.name, ownerID: client.id, size: 44)
                } details: {
                    Text("formSend.client.change").foregroundStyle(Palette.roseText)
                } badges: {
                    EmptyView()
                }
                .padding(Spacing.md)
                .frame(minHeight: Spacing.touchTarget)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityElement(children: .combine)
            .accessibilityHint(Text("formSend.client.change"))
            .accessibilityIdentifier("formSend.client")
        }
    }

    @ViewBuilder
    private var choiceList: some View {
        if viewModel.choices.isEmpty {
            InlineNotice(style: .info, title: "formSend.empty.title", message: "formSend.empty.message")
                .accessibilityIdentifier("formSend.empty")
        }
        if viewModel.showsOnlySelected, let choice = viewModel.selected {
            chosenForm(choice)
        } else {
            VStack(spacing: Spacing.sm) {
                ForEach(viewModel.visibleChoices) { choice in
                    ChoiceCard(
                        title: title(of: choice), subtitle: Text(details(of: choice)), detail: mark(of: choice),
                        isSelected: viewModel.selectedID == choice.id,
                        identifier: "formSend.choice.\(choice.target.isHealth ? "health" : choice.id)"
                    ) { viewModel.select(choice) }
                }
                if offersNewForm { createRow }
            }
        }
    }

    /// The form she came with, one row that opens the others.
    private func chosenForm(_ choice: FormSendChoice) -> some View {
        ListCard {
            Button { viewModel.showAllForms() } label: {
                ListRowContent(title: title(of: choice), accessories: [.chevron]) {
                    IconTile(icon: .document, tint: .peach)
                } details: {
                    Text(details(of: choice))
                } badges: {
                    if choice.needsPro { StatusChip(label: "formSend.pro", style: StatusPalette.pending) }
                }
                .padding(Spacing.md)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityElement(children: .combine)
            .accessibilityHint(Text("formSend.form.change"))
            .accessibilityIdentifier("formSend.chosenForm")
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

    // MARK: - What stops a link

    @ViewBuilder
    private var problem: some View {
        if let problem = viewModel.problem {
            VStack(alignment: .leading, spacing: Spacing.row) {
                switch problem {
                case .offline:
                    InlineNotice(style: .warning, title: "formSend.offline.title", message: "formSend.offline.message")
                case .pageNotOnline:
                    InlineNotice(style: .warning, title: "formSend.noPage.title", message: "formSend.noPage.message")
                    fixButton("formSend.noPage.open", .bookingPage)
                case .noHealthForm:
                    InlineNotice(
                        style: .warning, title: "formSend.noHealth.title", message: "formSend.noHealth.message"
                    )
                    fixButton("formSend.noHealth.open", .healthForm)
                case .other(let message):
                    StatusLine(text: Text(verbatim: message), icon: .alert, tone: .attention)
                }
            }
            .padding(.top, Spacing.row)
            .accessibilityElement(children: .contain)
            .accessibilityIdentifier("formSend.error")
        }
    }

    private func fixButton(_ title: LocalizedStringKey, _ target: Fix) -> some View {
        Button { fix = target } label: { Text(title) }
            .buttonStyle(.belloSecondary)
            .accessibilityIdentifier("formSend.fixButton")
    }

    private var createButton: some View {
        Button { viewModel.createLink() } label: {
            Text(viewModel.problem == .offline ? "formSend.tryAgain" : "formSend.createLink")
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

    private func title(of choice: FormSendChoice) -> Text {
        guard let title = choice.title else { return Text("formSend.choice.health") }
        return Text(verbatim: title)
    }

    /// "Free · version 1" for the health form, "6 questions · version 3" for hers: two strings, so the count's plural
    /// never depends on the version.
    private func details(of choice: FormSendChoice) -> String {
        let first = choice.target.isHealth
            ? words("formSend.choice.free") : FormLinkWords.questions(choice.questionCount, locale: locale)
        return first + " · " + FormLinkWords.version(choice.target.version, locale: locale)
    }

    private func mark(of choice: FormSendChoice) -> Text? {
        if choice.needsPro { return Text("formSend.pro") }
        return choice.isNew ? Text("formSend.new") : nil
    }

    private var recents: [FormSendRecents.Entry] {
        FormSendRecents.entries(digest?.appointments ?? [], now: viewModel.currentDate)
    }

    private func detail(_ client: Client) -> ClientPickerList.Detail? {
        if viewModel.hasOpenLink(client.id) {
            return ClientPickerList.Detail(text: words("formSend.client.hasLink"), isAttention: true)
        }
        guard let last = recents.first(where: { $0.clientID == client.id })?.lastVisit else { return nil }
        let day = formatters.shortDate(last)
        return ClientPickerList.Detail(text: String(localized: LocalizedStringResource(
            "formSend.client.lastVisit", defaultValue: "Last visit: \(day)"
        ).localized(in: locale)))
    }

    private func words(_ resource: LocalizedStringResource) -> String {
        String(localized: resource.localized(in: locale))
    }

    private var formatters: Formatters {
        let timeZone = profile?.profile.flatMap { TimeZone(identifier: $0.timeZoneID) } ?? .current
        return Formatters(locale: locale, timeZone: timeZone, currencyCode: "USD")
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
