//
//  BelloTextField.swift
//  BelloHub
//

import SwiftUI

/// A labeled field: 52 pt high, radius 14, `sunken` fill, and the shared `fieldBorder` (its own border turns orange
/// while focused). An error shows its message under the field and is spoken as the hint.
/// `isSensitive` turns off autocorrection, autocapitalization and spellcheck, so the keyboard never
/// learns clinical text (docs/10-WEB-BOOKING.md section 5 has the same rule for the web).
struct BelloTextField: View {
    let title: Text
    @Binding var text: String
    var prompt: LocalizedStringKey?
    var errorMessage: LocalizedStringKey?
    var isSensitive = false
    /// False when the screen already shows the question above (the visit form's field labels); the title stays the
    /// field's accessibility label.
    var showsTitle = true
    /// Goes on the text field itself: an identifier on the surrounding stack would overwrite its children's.
    var identifier: String?
    @FocusState private var isFocused: Bool
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    @Environment(\.fieldFocusRequest) private var focusRequest

    init(
        title: LocalizedStringKey, text: Binding<String>, prompt: LocalizedStringKey? = nil,
        errorMessage: LocalizedStringKey? = nil, isSensitive: Bool = false, showsTitle: Bool = true,
        identifier: String? = nil
    ) {
        self.init(
            titleText: Text(title), text: text, prompt: prompt, errorMessage: errorMessage, isSensitive: isSensitive,
            showsTitle: showsTitle, identifier: identifier
        )
    }

    /// For a title that is already text, such as the name of a field she created (`Text(verbatim:)`).
    init(
        titleText: Text, text: Binding<String>, prompt: LocalizedStringKey? = nil,
        errorMessage: LocalizedStringKey? = nil, isSensitive: Bool = false, showsTitle: Bool = true,
        identifier: String? = nil
    ) {
        self.title = titleText
        self._text = text
        self.prompt = prompt
        self.errorMessage = errorMessage
        self.isSensitive = isSensitive
        self.showsTitle = showsTitle
        self.identifier = identifier
    }

    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.sm) {
            if showsTitle {
                title
                    .font(Typography.metaStrong)
                    .foregroundStyle(Palette.ink2)
            }
            field
                .wrappingPrompt(prompt.map { Text($0) }, isShown: text.isEmpty)
                .font(Typography.body)
                .foregroundStyle(Palette.ink)
                .focused($isFocused)
                .autocorrectionDisabled(isSensitive)
                .textInputAutocapitalization(isSensitive ? .never : nil)
                .padding(.horizontal, Spacing.md)
                .frame(minHeight: 52)
                .background(Palette.sunken, in: shape)
                .fieldBorder(focused: isFocused, error: errorMessage != nil, in: shape)
                .accessibilityHint(errorMessage.map { Text($0) } ?? Text(verbatim: ""))
                .accessibilityIdentifier(identifier ?? "")
                .onChange(of: focusRequest) { _, count in if count > 0 { isFocused = true } }
            if let errorMessage {
                Text(errorMessage)
                    .font(Typography.footnote)
                    .foregroundStyle(Palette.coralText)
                    .accessibilityAddTraits(.updatesFrequently)
            }
        }
    }

    /// One line, except at the accessibility sizes: there a title one line could not hold showed "…" (owner,
    /// 2026-11-30), so the field grows to four lines (D139i); the prompt wraps whole at every size (`wrappingPrompt`).
    /// A field there still holds one line of text: a return she types ends editing, as on a one-line field, and a
    /// return inside pasted text becomes a space.
    @ViewBuilder
    private var field: some View {
        if dynamicTypeSize.isAccessibilitySize {
            TextField(text: $text, prompt: Text.spokenPrompt(prompt), axis: .vertical) { title }
                .lineLimit(1...4)
                .padding(.vertical, Spacing.row)
                .onChange(of: text) { old, new in
                    guard new.contains("\n") else { return }
                    let typedReturn = new.count == old.count + 1
                    text = typedReturn
                        ? new.replacingOccurrences(of: "\n", with: "")
                        : new.replacingOccurrences(of: "\n", with: " ")
                    if typedReturn { isFocused = false }
                }
        } else {
            TextField(text: $text, prompt: Text.spokenPrompt(prompt)) { title }
        }
    }

    private var shape: RoundedRectangle {
        RoundedRectangle(cornerRadius: Radius.input, style: .continuous)
    }
}
