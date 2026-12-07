//
//  InlineTitleField.swift
//  BelloHub
//

import SwiftUI

/// A title she edits where she reads it: big serif words with no box, as the forms canvas draws the form's title and
/// a question (formularios-r2-2026-12, FO-06 and FO-07). A dashed line under it says the words can be changed and turns
/// rose while she types; an error colors the line and says what is missing under it. VoiceOver reads the label, the
/// words and that it is a text field; the prompt shows while it is empty. Return ends the edit.
struct InlineTitleField: View {
    @Binding var text: String
    let label: Text
    var prompt: Text?
    var font = Typography.title
    /// False where the place itself says it is editable (the builder's title under its bar).
    var showsRule = true
    var errorMessage: Text?
    var identifier: String?
    /// The keyboard opens in it as soon as it shows.
    var startsFocused = false
    @State private var isFocused = false

    private static let dash = StrokeStyle(lineWidth: 1, dash: [4, 3])

    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.xs) {
            InlineTextField(
                text: $text, label: label, prompt: prompt, style: .plain, font: font, hasError: errorMessage != nil,
                identifier: identifier, onFocus: { isFocused = $0 }, startsFocused: startsFocused
            )
            if showsRule || errorMessage != nil {
                Rule()
                    .stroke(ruleColor, style: Self.dash)
                    .frame(height: 1)
                    .accessibilityHidden(true)
            }
            if let errorMessage {
                errorMessage
                    .font(Typography.footnote)
                    .foregroundStyle(Palette.coralText)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
    }

    private var ruleColor: Color {
        if errorMessage != nil { return Palette.coralText }
        return isFocused ? Palette.roseText : Palette.fieldBorder
    }

    /// One straight line across the width, for the dash.
    private struct Rule: Shape {
        func path(in rect: CGRect) -> Path {
            Path { path in
                path.move(to: CGPoint(x: rect.minX, y: rect.midY))
                path.addLine(to: CGPoint(x: rect.maxX, y: rect.midY))
            }
        }
    }
}

#if DEBUG
#Preview {
    @Previewable @State var title = "Skin follow-up"
    VStack(alignment: .leading, spacing: Spacing.lg) {
        InlineTitleField(text: $title, label: Text(verbatim: "Title"), font: Typography.screenTitle, showsRule: false)
        InlineTitleField(
            text: .constant(""), label: Text(verbatim: "Question"), prompt: Text(verbatim: "What do you ask?"),
            errorMessage: Text(verbatim: "Write the question.")
        )
    }
    .padding()
    .background(Palette.bg)
}
#endif
