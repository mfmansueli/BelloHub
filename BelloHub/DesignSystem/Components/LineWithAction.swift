//
//  LineWithAction.swift
//  BelloHub
//

import SwiftUI

/// A line (a status, a hint, a name) and the one action it offers at its end ("Retry", "Cancel", "Restore", "Change",
/// "View"): side by side only while both fit whole, the action under the line otherwise (`LabelValueLayout`, ROW-1), so
/// a long German line never squeezes the action into syllables. The action is a `.belloLink` button, or, when the whole
/// row is already the button (a notice line, a row that opens a sheet), the same word drawn in `roseText`
/// (`Action.word`). One shared piece for every "words + action" line (D139a; rule 10).
struct LineWithAction<Content: View>: View {
    enum Action {
        /// A link button of its own, with its identifier.
        case button(Text, identifier: String, perform: () -> Void)
        /// The action's word in a row that is itself the button.
        case word(Text)
    }

    let action: Action?
    var spacing = Spacing.sm
    @ViewBuilder var content: Content

    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    /// At the accessibility sizes the action always goes under the line, like every label · value row there (D139l):
    /// side by side an Arabic line and its action reached past a narrow screen's edge.
    var body: some View {
        if dynamicTypeSize.isAccessibilitySize {
            VStack(alignment: .leading, spacing: Spacing.xxs) {
                content
                if let action { end(action) }
            }
        } else {
            LabelValueLayout(spacing: spacing, lineSpacing: Spacing.xxs) {
                content
                if let action { end(action) }
            }
        }
    }

    @ViewBuilder
    private func end(_ action: Action) -> some View {
        switch action {
        case let .button(title, identifier, perform):
            Button(action: perform) { title }
                .buttonStyle(.belloLink)
                .accessibilityIdentifier(identifier)
        case let .word(title):
            // In the line's own font (the notice line's footnote, a row's link size): set on this view by the row.
            title
                .foregroundStyle(Palette.roseText)
                .fixedSize(horizontal: false, vertical: true)
        }
    }
}
