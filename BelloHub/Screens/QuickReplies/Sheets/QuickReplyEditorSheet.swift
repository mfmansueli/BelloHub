//
//  QuickReplyEditorSheet.swift
//  BelloHub
//

import SwiftUI

/// One quick reply: its name, its message, buttons that add the words in curly braces, a preview filled in for an
/// example client and the actions that fit it (save, back to the original for a built-in message, delete for one of
/// her own). A new reply becomes an edited one after its first save, so the same sheet carries on. She reads and types
/// the words in her language; `storedText` is the message as it is kept, which is what every rule and Save get.
struct QuickReplyEditorSheet: View {
    let viewModel: QuickRepliesViewModel

    @State private var current: QuickReply?
    @State private var title: String
    /// What she reads and types, with the words in her language (`QuickReplyWords`).
    @State private var text: String
    @State private var justSaved = false
    @State private var isWorking = false
    @State private var pendingDeletion: QuickReply?
    @State private var asksDiscard = false
    @Environment(\.dismiss) private var dismiss
    private let locale: Locale

    /// `locale` is her interface language, from the screen that opens the sheet: the field's first text needs it.
    init(mode: QuickReplyEditorMode, viewModel: QuickRepliesViewModel, locale: Locale) {
        self.viewModel = viewModel
        self.locale = locale
        _current = State(initialValue: mode.reply)
        _title = State(initialValue: mode.reply?.title ?? "")
        _text = State(initialValue: QuickReplyWords.shown(mode.reply?.text ?? "", in: locale))
    }

    /// The message as it is kept, its words as tokens.
    private var storedText: String { QuickReplyWords.stored(text, in: locale) }

    private var issue: QuickReplyIssue? { viewModel.issue(title: title, text: storedText) }

    /// Words she typed since the sheet opened or since the last save, so Close asks before dropping them (SET-14).
    private var hasChanges: Bool {
        title != (current?.title ?? "") || text != QuickReplyWords.shown(current?.text ?? "", in: locale)
    }

    private var unknownWords: [String] { viewModel.unknownWords(in: storedText) }

    /// The unfilled words as she wrote them: `{foo} {bar}`.
    private var unknownList: String { unknownWords.map { "{\($0)}" }.joined(separator: " ") }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: Spacing.lg) {
                    if let message = viewModel.saveErrorMessage { ErrorNotice(message: message) }
                    BelloTextField(
                        title: "quickReplies.editor.name", text: $title, prompt: "quickReplies.editor.namePrompt",
                        errorMessage: nil, identifier: "quickReplyEditor.nameField"
                    )
                    messageField
                    words
                    previewCard
                    actions
                }
                .padding(.horizontal, Spacing.gutter)
                .padding(.vertical, Spacing.md)
            }
            .scrollDismissesKeyboard(.interactively)
            .background(Palette.bg)
            .navigationTitle(Text(current == nil ? "quickReplies.editor.addTitle" : "quickReplies.editor.editTitle"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(role: .close) { if hasChanges { asksDiscard = true } else { dismiss() } }
                        .accessibilityIdentifier("quickReplyEditor.closeButton")
                        .keyboardShortcut(.cancelAction)
                        .discardChangesDialog(
                            isPresented: $asksDiscard, identifier: "quickReplyEditor.discardButton",
                            onDiscard: { dismiss() }
                        )
                }
            }
            .safeAreaInset(edge: .bottom) { saveButton.motionBar() }
            // Saving writes the cleaned reply back in the fields: that is not a change of hers.
            .onChange(of: text) { _, _ in if hasChanges { justSaved = false } }
            .onChange(of: title) { _, _ in if hasChanges { justSaved = false } }
            .onDisappear { viewModel.dismissSaveError() }
        }
        .presentationDetents([.large])
        .interactiveDismissDisabled(hasChanges)
    }

    // MARK: - Parts

    private var messageField: some View {
        VStack(alignment: .leading, spacing: Spacing.sm) {
            BelloNoteField(
                title: Text("quickReplies.editor.message"), text: $text, identifier: "quickReplyEditor.messageField"
            )
            if let issue, !text.isEmpty || issue == .textTooLong {
                Text(issueText(issue)).font(Typography.footnote).foregroundStyle(Palette.coralText)
                    .accessibilityIdentifier("quickReplyEditor.issue")
            }
        }
    }

    private var words: some View {
        VStack(alignment: .leading, spacing: Spacing.sm) {
            Text("quickReplies.editor.insert").font(Typography.metaStrong).foregroundStyle(Palette.ink2)
                .accessibilityAddTraits(.isHeader)
            QuickReplyWordChips(onAdd: add)
            if !unknownWords.isEmpty {
                Text(LocalizedStringResource(
                    "quickReplies.editor.unknown",
                    defaultValue: "Not filled in: \(unknownList). They are sent as written."
                ))
                .font(Typography.footnote).foregroundStyle(Palette.amberText)
                .accessibilityIdentifier("quickReplyEditor.unknownWords")
            }
        }
    }

    private var previewCard: some View {
        VStack(alignment: .leading, spacing: Spacing.sm) {
            Text("quickReplies.editor.preview").font(Typography.metaStrong).foregroundStyle(Palette.ink2)
                .accessibilityAddTraits(.isHeader)
            Text(verbatim: viewModel.preview(of: storedText))
                .font(Typography.body).foregroundStyle(Palette.sageText)
                .padding(Spacing.md)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(Palette.sageWash, in: RoundedRectangle(cornerRadius: Radius.tile, style: .continuous))
                .accessibilityIdentifier("quickReplyEditor.preview")
            Text("quickReplies.editor.previewNote").font(Typography.footnote).foregroundStyle(Palette.ink2)
            if viewModel.dropsLink(in: storedText) {
                // SET-08: never a made-up link in the preview; the messages go without it until her page is online.
                Text("messageClient.link.none").font(Typography.footnote).foregroundStyle(Palette.ink2)
                    .accessibilityIdentifier("quickReplyEditor.noLinkNote")
            }
        }
    }

    @ViewBuilder
    private var actions: some View {
        if let current, viewModel.isEdited(current) {
            Button { reset(current) } label: { Text("quickReplies.editor.reset") }
                .buttonStyle(.belloSecondary)
                .accessibilityIdentifier("quickReplyEditor.resetButton")
        }
        if let current, current.builtIn == nil {
            Button { pendingDeletion = current } label: { Text("quickReplies.editor.delete") }
                .buttonStyle(.belloDestructive)
                .accessibilityIdentifier("quickReplyEditor.deleteButton")
                .quickReplyDeletionDialog($pendingDeletion) { _ in delete() }
        }
    }

    private var saveButton: some View {
        Button(action: save) {
            Text(justSaved ? "quickReplies.editor.saved" : "quickReplies.editor.save")
        }
        .buttonStyle(.belloPrimary)
        .buttonLoading(isWorking)
        .disabled(issue != nil || justSaved)
        .padding(.horizontal, Spacing.gutter)
        .padding(.vertical, Spacing.md)
        .background(Palette.bg)
        .accessibilityIdentifier("quickReplyEditor.saveButton")
    }

    private func issueText(_ issue: QuickReplyIssue) -> LocalizedStringKey {
        switch issue {
        case .nameEmpty: "quickReplies.editor.error.name"
        case .textEmpty: "quickReplies.editor.error.empty"
        case .textTooLong: "quickReplies.editor.error.tooLong"
        }
    }

    // MARK: - Actions

    private func add(_ variable: QuickReplyVariable) {
        text = QuickReplyWords.shown(QuickReplyRules.appending(variable, to: storedText), in: locale)
    }

    /// The reply as it was just saved or put back.
    private func show(_ reply: QuickReply) {
        current = reply
        title = reply.title
        text = QuickReplyWords.shown(reply.text, in: locale)
        justSaved = true
    }

    private func save() {
        guard issue == nil, !isWorking else { return }
        isWorking = true
        Task {
            let saved: QuickReply?
            if let current {
                saved = await viewModel.save(current, title: title, text: storedText)
            } else {
                saved = await viewModel.add(title: title, text: storedText)
            }
            isWorking = false
            if let saved { show(saved) }
        }
    }

    private func reset(_ reply: QuickReply) {
        guard !isWorking else { return }
        isWorking = true
        Task {
            if let original = await viewModel.resetToOriginal(reply) { show(original) }
            isWorking = false
        }
    }

    private func delete() {
        guard let current, !isWorking else { return }
        isWorking = true
        Task {
            let deleted = await viewModel.delete(current)
            isWorking = false
            if deleted { dismiss() }
        }
    }
}
