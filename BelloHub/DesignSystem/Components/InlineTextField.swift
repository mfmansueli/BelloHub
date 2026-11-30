//
//  InlineTextField.swift
//  BelloHub
//

import SwiftUI

/// A text field with no title over it, for a list of fields that the card around them already names (the answers of
/// a question, the name of a range): the input surface, the focus border and the error border of BelloTextField.
/// The label is what VoiceOver reads; the prompt shows while it is empty. With a vertical axis it grows with the text.
struct InlineTextField: View {
    @Binding var text: String
    let label: Text
    var prompt: Text?
    var axis = Axis.horizontal
    var hasError = false
    var identifier: String?
    @FocusState private var isFocused: Bool

    var body: some View {
        TextField(text: $text, prompt: prompt?.foregroundStyle(Color.clear) ?? Text(verbatim: ""), axis: axis) { label }
            .lineLimit(axis == .vertical ? 2...6 : 1...1)
            .wrappingPrompt(prompt, isShown: text.isEmpty)
            .font(Typography.body)
            .foregroundStyle(Palette.ink)
            .focused($isFocused)
            .padding(.horizontal, Spacing.md)
            .padding(.vertical, Spacing.row)
            .frame(minHeight: Spacing.touchTarget + Spacing.sm, alignment: .leading)
            .background(Palette.sunken, in: shape)
            .fieldBorder(focused: isFocused, error: hasError, in: shape)
            .accessibilityIdentifier(identifier ?? "")
    }

    private var shape: RoundedRectangle {
        RoundedRectangle(cornerRadius: Radius.input, style: .continuous)
    }
}

#if DEBUG
#Preview {
    @Previewable @State var text = "Comfortable"
    VStack {
        InlineTextField(text: $text, label: Text(verbatim: "Answer 1"))
        InlineTextField(
            text: .constant(""), label: Text(verbatim: "Note"), prompt: Text(verbatim: "Only you see this"),
            axis: .vertical
        )
    }
    .padding()
    .background(Palette.bg)
}
#endif
