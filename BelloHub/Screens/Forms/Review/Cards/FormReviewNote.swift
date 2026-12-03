//
//  FormReviewNote.swift
//  BelloHub
//

import SwiftUI

/// Her own note on an answer: a field while she reviews, a card with Edit once it is kept (D163, F1). Only she sees it.
struct FormReviewNote: View {
    @Binding var note: String
    /// Once reviewed and kept, the card shows until she taps Edit.
    let isReviewed: Bool
    let hasUnsavedNote: Bool
    let isSaved: Bool

    @State private var isEditing = false

    private var showsField: Bool { !isReviewed || isEditing || hasUnsavedNote || note.isEmpty }

    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.sm) {
            if showsField {
                BelloNoteField(
                    title: Text("formReview.note.title"), text: $note, prompt: "formReview.note.prompt",
                    isSensitive: true, identifier: "formReview.note"
                )
            } else {
                card
            }
            if isSaved {
                StatusLine(text: Text("formReview.toast.noteSaved"), icon: .check, tone: .info)
                    .accessibilityIdentifier("formReview.noteSaved")
            }
        }
        .padding(.top, Spacing.lg)
        .onChange(of: isSaved) { _, saved in if saved { isEditing = false } }
        .accessibilityElement(children: .contain)
    }

    private var card: some View {
        VStack(alignment: .leading, spacing: Spacing.xs) {
            Text("formReview.note.title").font(Typography.footnote).foregroundStyle(Palette.ink2)
            Text(verbatim: note)
                .font(Typography.bodyStrong)
                .foregroundStyle(Palette.ink)
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity, alignment: .leading)
                .accessibilityIdentifier("formReview.noteText")
            Button("clientProfile.edit") { isEditing = true }
                .buttonStyle(.belloLink)
                .accessibilityIdentifier("formReview.noteEdit")
        }
        .padding(Spacing.md)
        .belloCard(cornerRadius: Radius.card)
        .environment(\.isOnMist, false)
    }
}
