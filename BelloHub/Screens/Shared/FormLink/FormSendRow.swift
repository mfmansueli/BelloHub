//
//  FormSendRow.swift
//  BelloHub
//

import SwiftUI

/// One row of the form to send: its mark (a circle, or the plus of "Create new form"), the words and, at the end, its
/// one short word ("Pro"). Under the others when it is a tag ("New", 2E), and at the accessibility sizes, so they keep
/// the row's width.
struct FormSendRow<Mark: View, Word: View>: View {
    let title: Text
    var titleColor = Palette.ink
    let details: Text
    /// Her form's name as words, so it gets smaller before a word of it breaks (#10).
    var titleWords: String?
    /// The word is a tag of the form, under its lines, not what the tap asks for.
    var wordIsTag = false
    @ViewBuilder let mark: Mark
    @ViewBuilder let word: Word

    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        HStack(spacing: Spacing.row) {
            ListRowContent(title: title, titleColor: titleColor, titleWords: titleWords, leadingIsGlyph: true) {
                mark
            } details: {
                details
            } badges: {
                if wordIsUnder { word }
            }
            if !wordIsUnder { word }
        }
        .padding(Spacing.md)
        .contentShape(Rectangle())
    }

    private var wordIsUnder: Bool { wordIsTag || typeSize.isAccessibilitySize }
}
