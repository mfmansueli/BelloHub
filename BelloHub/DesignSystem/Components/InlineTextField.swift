//
//  InlineTextField.swift
//  BelloHub
//

import SwiftUI

/// A text field with no title over it, for a list of fields that the card around them already names (the answers of
/// a question, the name of a range): the input surface, the focus border and the error border of BelloTextField.
/// The label is what VoiceOver reads; the prompt shows while it is empty. With a vertical axis it grows with the text.
/// `.plain` is the same field without its box, for words edited where they are read (a row of a list, a card). It
/// always grows with them; on the horizontal axis they stay one paragraph, and Return ends the edit.
struct InlineTextField: View {
    enum Style: Sendable {
        case boxed
        case plain
    }

    @Binding var text: String
    let label: Text
    var prompt: Text?
    var axis = Axis.horizontal
    var style = Style.boxed
    var font = Typography.body
    var hasError = false
    var identifier: String?
    /// For a surface around the field that draws the focus border itself.
    var onFocus: (Bool) -> Void = { _ in }
    @FocusState private var isFocused: Bool

    var body: some View {
        switch style {
        case .boxed: boxed
        case .plain: plain
        }
    }

    private var plain: some View {
        TextField(
            text: axis == .vertical ? $text : oneParagraph,
            prompt: prompt?.foregroundStyle(Color.clear) ?? Text(verbatim: ""), axis: .vertical
        ) { label }
            .wrappingPrompt(prompt, isShown: text.isEmpty)
            .font(font)
            .foregroundStyle(Palette.ink)
            .multilineTextAlignment(.leading)
            .submitLabel(axis == .vertical ? .return : .done)
            .focused($isFocused)
            .onChange(of: isFocused) { _, focused in onFocus(focused) }
            .frame(maxWidth: .infinity, minHeight: Spacing.touchTarget, alignment: .leading)
            .accessibilityIdentifier(identifier ?? "")
    }

    private var oneParagraph: Binding<String> {
        Binding {
            text
        } set: { typed in
            guard typed.contains(where: \.isNewline) else {
                text = typed
                return
            }
            // Return adds one line break to what was there; the lines of a pasted text stay apart.
            let isReturn = typed.count == text.count + 1
            text = typed.components(separatedBy: .newlines).joined(separator: isReturn ? "" : " ")
            isFocused = false
        }
    }

    private var boxed: some View {
        TextField(text: $text, prompt: prompt?.foregroundStyle(Color.clear) ?? Text(verbatim: ""), axis: axis) { label }
            .lineLimit(axis == .vertical ? 2...6 : 1...1)
            .wrappingPrompt(prompt, isShown: text.isEmpty)
            .font(font)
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
