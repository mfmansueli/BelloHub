//
//  ClientNoteSheet.swift
//  BelloHub
//

import SwiftUI

/// The note about a client, line by line (14E). Each dated line shows since when it is true.
struct ClientNoteSheet: View {
    @State private var viewModel: ClientNoteViewModel
    let firstName: String
    let formatters: Formatters
    /// The lines as they are now, when the sheet closes after a change.
    let onSaved: () -> Void
    @State private var asksDiscard = false
    @FocusState private var focused: String?
    @Environment(\.dismiss) private var dismiss
    @Environment(\.locale) private var locale

    private static let newLineID = "new"

    init(viewModel: ClientNoteViewModel, firstName: String, formatters: Formatters, onSaved: @escaping () -> Void) {
        _viewModel = State(initialValue: viewModel)
        self.firstName = firstName
        self.formatters = formatters
        self.onSaved = onSaved
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: Spacing.md) {
                    if viewModel.hasFailed { failure }
                    if !viewModel.items.isEmpty {
                        ListCard(dividerInset: Spacing.md) {
                            ForEach(viewModel.items) { item in line(item) }
                        }
                    }
                    newLine
                    if viewModel.items.isEmpty {
                        FooterNote(text: "clientRecord.remember.footnote", icon: .lock)
                    } else {
                        Text("clientNote.hint")
                            .font(Typography.footnote)
                            .foregroundStyle(Palette.ink2)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                }
                .padding(.horizontal, Spacing.gutter)
                .padding(.vertical, Spacing.md)
                .frame(maxWidth: .infinity, alignment: .leading)
            }
            .scrollDismissesKeyboard(.interactively)
            .background(Palette.bg)
            .accessibilityIdentifier("clientNote.sheet")
            .navigationTitle(Text("clientRecord.remember.note"))
            .navigationBarTitleDisplayMode(.inline)
            .navigationSubtitle(Text(LocalizedStringResource(
                "clientRecord.about.title", defaultValue: "About \(firstName)"
            ).localized(in: locale)))
            .toolbar { toolbar }
            .task { await start() }
        }
        .toastHost(inPresentation: true)
        .interactiveDismissDisabled(viewModel.isChanged || viewModel.isSaving)
        .onDisappear(perform: onSaved)
    }

    // MARK: - Parts

    private var failure: some View {
        InlineNotice(
            style: .warning, title: "clientRecord.fillField.error.title",
            message: "clientRecord.fillField.error.message"
        )
        .accessibilityIdentifier("clientNote.error")
    }

    /// Corrected where it is read; the trash takes the line out at once, with Undo.
    private func line(_ item: RememberedLines.Item) -> some View {
        HStack(spacing: Spacing.xs) {
            VStack(alignment: .leading, spacing: 0) {
                InlineTextField(
                    text: Binding(get: { viewModel.text(of: item) }, set: { viewModel.texts[item.id] = $0 }),
                    label: Text("clientNote.line"), axis: .vertical, style: .plain, font: Typography.bodyStrong,
                    identifier: "clientNote.line.\(item.id)"
                )
                // The keyboard never learns what she writes about a person.
                .autocorrectionDisabled()
                .textInputAutocapitalization(.never)
                .focused($focused, equals: item.id)
                if case .line(let line) = item {
                    Text(spoken: line.since(formatters: formatters, now: Date()), locale: locale)
                        .font(Typography.meta)
                        .foregroundStyle(Palette.ink2)
                        .fixedSize(horizontal: false, vertical: true)
                        .padding(.bottom, Spacing.row)
                        .accessibilityIdentifier("clientNote.since.\(item.id)")
                }
            }
            Button { viewModel.remove(item) } label: {
                Image(icon: .trash)
                    .font(Typography.body)
                    .foregroundStyle(Palette.coralText)
                    .frame(width: Spacing.touchTarget, height: Spacing.touchTarget)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.belloRow)
            .accessibilityLabel(Text(verbatim: SpokenLabel.clean(LocalizedStringResource(
                "clientNote.remove", defaultValue: "Remove: \(item.text)"
            ).resolved(in: locale))))
            .accessibilityIdentifier("clientNote.remove.\(item.id)")
        }
        .padding(.leading, Spacing.md)
        .padding(.trailing, Spacing.xs)
        .padding(.vertical, Spacing.xxs)
        .disabled(viewModel.isSaving)
    }

    @ViewBuilder
    private var newLine: some View {
        if viewModel.newLine != nil {
            BelloNoteField(
                title: Text("clientNote.new"),
                text: Binding(get: { viewModel.newLine ?? "" }, set: { viewModel.newLine = $0 }),
                prompt: "clientForm.note.prompt", isSensitive: true, identifier: "clientNote.newLine"
            )
            .focused($focused, equals: Self.newLineID)
            .disabled(viewModel.isSaving)
        } else if viewModel.isLoaded {
            Button {
                viewModel.newLine = ""
                focused = Self.newLineID
            } label: {
                Label { Text("clientNote.writeAnother") } icon: { Image(icon: .plus) }
            }
            .buttonStyle(.belloLink)
            .frame(maxWidth: .infinity)
            .accessibilityIdentifier("clientNote.writeAnother")
        }
    }

    @ToolbarContentBuilder
    private var toolbar: some ToolbarContent {
        ToolbarItem(placement: .cancellationAction) {
            Button(role: .cancel) { if viewModel.isChanged { asksDiscard = true } else { dismiss() } }
                .disabled(viewModel.isSaving)
                .accessibilityIdentifier("clientNote.cancel")
                .keyboardShortcut(.cancelAction)
                .discardChangesDialog(
                    isPresented: $asksDiscard, identifier: "clientNote.discard", onDiscard: { dismiss() }
                )
        }
        ToolbarItem(placement: .confirmationAction) {
            SheetConfirmButton(
                title: Text(viewModel.hasFailed ? "clientProfile.error.retry" : "clientRecord.fillField.save"),
                busyTitle: Text("clientRecord.fillField.saving"), isBusy: viewModel.isSaving,
                isEnabled: viewModel.isLoaded, identifier: "clientNote.save", action: save
            )
        }
    }

    // MARK: - Actions

    private func start() async {
        await viewModel.load()
        if viewModel.items.isEmpty { focused = Self.newLineID }
    }

    private func save() {
        Task {
            if await viewModel.save() { return dismiss() }
            ToastService.postAnnouncement(
                LocalizedStringResource("clientRecord.fillField.error.title").resolved(in: locale)
            )
        }
    }
}
