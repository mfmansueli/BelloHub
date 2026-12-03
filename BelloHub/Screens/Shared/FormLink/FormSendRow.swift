//
//  FormSendRow.swift
//  BelloHub
//

import SwiftUI

/// One row of the form to send: its mark (a circle, or the plus of "Create new form"), the words and, at the end, its
/// one short word ("Pro"). At the accessibility sizes that word goes under the others, so they keep the row's width.
struct FormSendRow<Mark: View, Word: View>: View {
    let title: Text
    var titleColor = Palette.ink
    let details: Text
    @ViewBuilder let mark: Mark
    @ViewBuilder let word: Word

    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        HStack(spacing: Spacing.row) {
            ListRowContent(title: title, titleColor: titleColor, leadingIsGlyph: true) {
                mark
            } details: {
                details
            } badges: {
                if typeSize.isAccessibilitySize { word }
            }
            if !typeSize.isAccessibilitySize { word }
        }
        .padding(Spacing.md)
        .contentShape(Rectangle())
    }
}
