//
//  RememberWriteSheet.swift
//  BelloHub
//

import SwiftUI

/// Her own words to remember always (10S). It stays open, with the words, until they are kept.
struct RememberWriteSheet: View {
    let firstName: String
    /// Keeps the words; true once the vault holds them.
    let onSave: (String) async -> Bool
    @State private var text = ""
    @State private var isSaving = false
    @State private var hasFailed = false
    @State private var asksDiscard = false
    @FocusState private var isFocused: Bool
    @Environment(\.dismiss) private var dismiss
    @Environment(\.locale) private var locale

    private var words: String { text.trimmingCharacters(in: .whitespacesAndNewlines) }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: Spacing.md) {
                    if hasFailed {
                        InlineNotice(
                            style: .warning, title: "clientRecord.fillField.error.title",
                            message: "clientRecord.fillField.error.message"
                        )
                        .accessibilityIdentifier("rememberWrite.error")
                    }
                    BelloNoteField(
                        title: Text("rememberAlways.write.label"), text: $text, showsTitle: false, isSensitive: true,
                        identifier: "rememberWrite.field"
                    )
                    .focused($isFocused)
                    .disabled(isSaving)
                    RememberAlwaysFootnote(firstName: firstName)
                }
                .padding(.horizontal, Spacing.gutter)
                .padding(.vertical, Spacing.md)
            }
            .fitsSheetToContent()
            .background(Palette.bg)
            .navigationTitle(Text("rememberAlways.sheet.title"))
            .navigationBarTitleDisplayMode(.inline)
            .navigationSubtitle(Text(LocalizedStringResource(
                "clientRecord.about.title", defaultValue: "About \(firstName)"
            ).localized(in: locale)))
            .toolbar { toolbar }
            .task { isFocused = true }
        }
        .interactiveDismissDisabled(!words.isEmpty || isSaving)
    }

    @ToolbarContentBuilder
    private var toolbar: some ToolbarContent {
        ToolbarItem(placement: .cancellationAction) {
            Button(role: .cancel) { if words.isEmpty { dismiss() } else { asksDiscard = true } }
                .disabled(isSaving)
                .accessibilityIdentifier("rememberWrite.cancel")
                .keyboardShortcut(.cancelAction)
                .discardChangesDialog(
                    isPresented: $asksDiscard, identifier: "rememberWrite.discard", onDiscard: { dismiss() }
                )
        }
        ToolbarItem(placement: .confirmationAction) {
            SheetConfirmButton(
                title: Text(hasFailed ? "clientProfile.error.retry" : "clientRecord.fillField.save"),
                busyTitle: Text("clientRecord.fillField.saving"), isBusy: isSaving, isEnabled: !words.isEmpty,
                identifier: "rememberWrite.save", action: save
            )
        }
    }

    private func save() {
        guard !isSaving, !words.isEmpty else { return }
        isSaving = true
        hasFailed = false
        Task {
            let saved = await onSave(words)
            isSaving = false
            if saved { return dismiss() }
            hasFailed = true
            ToastService.postAnnouncement(
                LocalizedStringResource("clientRecord.fillField.error.title").resolved(in: locale)
            )
        }
    }
}
