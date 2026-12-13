//
//  KeepOnRecordSheet.swift
//  BelloHub
//

import SwiftUI

/// "Keep on record" (CV-RE3, D307): the one sheet that puts something from an answer or a visit on the client's
/// record, the same from the health form, from one of her forms and from a visit. In the client's mist (D270): where it
/// goes, how it will look (before → after, live), where it came from and where it shows; Save in the corner (D271).
/// A failed save keeps everything and says so in one notice (D275). The caller owns what is chosen and the write;
/// `content` holds the choice of what and where when there is one.
struct KeepOnRecordSheet<Content: View>: View {
    let clientID: UUID?
    let firstName: String
    /// What the place on the record says now; nil while it is empty.
    let before: String?
    /// What it will say once saved.
    let after: String
    /// "From: Health form, yesterday, 18:20."
    let source: String?
    var footer: LocalizedStringKey? = "keepOnRecord.footer"
    let canSave: Bool
    let isSaving: Bool
    let failure: String?
    let onSave: () -> Void
    @ViewBuilder let content: Content

    @Environment(\.locale) private var locale

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: Spacing.md) {
                    content
                    SectionHeader("keepOnRecord.preview", placement: .inline)
                    BeforeAfterView(before: before, after: after)
                        .accessibilityIdentifier("keepOnRecord.preview")
                    if let source {
                        Text(verbatim: source)
                            .font(Typography.footnote)
                            .foregroundStyle(Palette.ink2)
                            .accessibilityIdentifier("keepOnRecord.source")
                    }
                    if let footer { FooterNote(text: footer, icon: .note) }
                }
                .padding(.horizontal, Spacing.gutter)
                .padding(.vertical, Spacing.md)
            }
            .scrollDismissesKeyboard(.interactively)
            .onClientMist(clientID)
            .navigationTitle(Text("keepOnRecord.title"))
            .navigationBarTitleDisplayMode(.inline)
            // A bar subtitle is read as written: no isolate marks around her name (W8 audit, "معلومات ⁨Ana⁩").
            .navigationSubtitle(Text(verbatim: BidiIsolate.strip(LocalizedStringResource(
                "clientRecord.about.title", defaultValue: "About \(firstName)"
            ).resolved(in: locale))))
            .editorToolbar(
                hasChanges: true, canSave: canSave && !isSaving, idPrefix: "keepOnRecord", onSave: onSave
            )
            .failureNotice(failure, identifier: "keepOnRecord.failure", retry: onSave)
        }
        .presentationDetents([.large])
        .presentationDragIndicator(.visible)
        .accessibilityIdentifier("keepOnRecord.sheet")
    }
}
