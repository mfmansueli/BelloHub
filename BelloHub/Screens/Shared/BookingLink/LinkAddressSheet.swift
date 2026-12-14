//
//  LinkAddressSheet.swift
//  BelloHub
//

import SwiftUI

/// "Your link" (MR-B7, MR-O5): one sheet for choosing her address, opened from Share your link's "Your link" row and
/// from Ready's link row in setup. The same field everywhere (`LinkAddressField`, checked as she types, with her
/// names' suggestions), the line that says what clients open, Cancel and Save in the corner (D271). A published
/// address asks before it changes (`AddressChangeDialog`, SET-05). Nothing changes until she saves.
struct LinkAddressSheet: View {
    let checker: LinkAddressChecker
    let host: String
    let suggestions: [String]
    /// The address saved now; Save waits for a different one.
    let savedSlug: String?
    /// `<prefix>.addressField`, `.suggestion.<slug>`, `.live` and the toolbar's `.cancelButton`, `.saveButton`.
    let identifierPrefix: String
    /// A sentence under the title, where the sheet needs one (setup).
    var intro: ScreenIntro?
    /// Whether this address change asks first (a published page).
    var asksBeforeSaving: (String) -> Bool = { _ in false }
    /// Why the last save failed, read as the sheet draws.
    var failure: () -> String? = { nil }
    /// Saves the address; true closes the sheet.
    let onSave: (String) async -> Bool

    @State private var isSaving = false
    @State private var confirmsChange = false
    @Environment(\.dismiss) private var dismiss
    @Environment(\.locale) private var locale

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: Spacing.md) {
                    if let intro { intro }
                    LinkAddressField(
                        checker: checker, host: host, suggestions: suggestions, identifierPrefix: identifierPrefix
                    )
                    // The question is about the address, so it opens from the field: the corner Save is drawn by
                    // editorToolbar, which has no place for it (rule 8, check-ui-patterns).
                    .modifier(AddressChangeDialog(isPresented: $confirmsChange) { save() })
                    if !checker.draft.isEmpty {
                        LiveResultLine(text: liveLine, identifier: "\(identifierPrefix).live")
                    }
                }
                .padding(.horizontal, Spacing.gutter)
                .padding(.vertical, Spacing.md)
            }
            .scrollDismissesKeyboard(.interactively)
            .background(Palette.bg)
            .navigationTitle(Text("onb.ready.linkSheet.title"))
            .navigationBarTitleDisplayMode(.inline)
            .editorToolbar(
                hasChanges: checker.draft != (savedSlug ?? ""), canSave: checker.isUsable, isSaving: isSaving,
                hasFailed: failure() != nil, idPrefix: identifierPrefix, onSave: askThenSave
            )
            .failureNotice(failure(), identifier: "\(identifierPrefix).error")
        }
        .task { if !checker.draft.isEmpty { await checker.checkShown() } }
        .presentationDetents([.large])
        .presentationDragIndicator(.visible)
    }

    /// "Clients open: bellohub.app/maria-silva", the link as it will be.
    private var liveLine: Text {
        let link = BidiIsolate.wrap(BookingLink(slug: checker.draft).display)
        return Text(spoken: LocalizedStringResource(
            "onb.ready.linkSheet.live", defaultValue: "Clients open: \(link)"
        ), locale: locale)
    }

    private func askThenSave() {
        if asksBeforeSaving(checker.draft) { confirmsChange = true } else { save() }
    }

    private func save() {
        guard !isSaving else { return }
        let slug = checker.draft
        isSaving = true
        Task {
            let saved = await onSave(slug)
            isSaving = false
            if saved { dismiss() }
        }
    }
}
