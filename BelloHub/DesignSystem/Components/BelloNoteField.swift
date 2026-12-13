//
//  BelloNoteField.swift
//  BelloHub
//

import SwiftUI

/// A field for a few lines of free text (a note, an answer in the client's own words): the look of `BelloTextField`
/// with a minimum of three lines (`lines`) that grows as she types. `BelloTextField` stays one line, which suits names
/// and phone numbers; this one exists because a note that scrolls sideways cannot be read back.
/// `title` is also the field's accessibility label; `showsTitle: false` hides it when the screen already shows the
/// question above. `isSensitive` turns off autocorrection and autocapitalization, so the keyboard never learns
/// clinical text. `appearsIn` is the live line under the field (D278, CV-R8) that says where the note is read again
/// ("Shows in: Before you start, only on 12 Dec"), worded by the caller from its `NotePlace`.
///
/// The prompt is drawn by the field itself, not by `TextField`: a vertical text field cuts its prompt to the lines it
/// has, so at the accessibility sizes "Allergies, what to check before…" lost its end (RECORD-3). Drawn behind the
/// text, the whole prompt wraps and the box grows to hold it; VoiceOver reads it as the field's hint while empty.
struct BelloNoteField: View {
    let title: Text
    @Binding var text: String
    var prompt: LocalizedStringKey?
    var showsTitle = true
    var isSensitive = false
    /// One line for a short text that may wrap (a form's question), which then looks like a one-line field.
    var lines = 3...8
    /// Goes on the text field itself: an identifier on the surrounding stack would overwrite its children's.
    var identifier: String?
    /// Where the note is read again, under the field; nil draws no line.
    var appearsIn: Text?
    @FocusState private var isFocused: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.sm) {
            if showsTitle {
                title
                    .font(Typography.metaStrong)
                    .foregroundStyle(Palette.ink2)
                    .accessibilityHidden(true)
            }
            TextField(text: $text, prompt: Text.spokenPrompt(prompt), axis: .vertical) { title }
                .lineLimit(lines)
                .wrappingPrompt(prompt.map { Text($0) }, isShown: text.isEmpty)
                .font(Typography.body)
                .foregroundStyle(Palette.ink)
                .focused($isFocused)
                .autocorrectionDisabled(isSensitive)
                .textInputAutocapitalization(isSensitive ? .never : nil)
                .padding(.horizontal, Spacing.md)
                .padding(.vertical, Spacing.row)
                .frame(minHeight: 52, alignment: .topLeading)
                .background(Palette.sunken, in: shape)
                .fieldBorder(focused: isFocused, in: shape)
                // A vertical text field does not read its label closure, so with the title hidden (the visit form draws
                // the name above) the field had no name for VoiceOver.
                .accessibilityLabel(title)
                .accessibilityIdentifier(identifier ?? "")
            if let appearsIn {
                appearsIn
                    .font(Typography.footnote)
                    .foregroundStyle(Palette.ink2)
                    .fixedSize(horizontal: false, vertical: true)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .accessibilityIdentifier(identifier.map { "\($0).appearsIn" } ?? "")
            }
        }
    }

    private var shape: RoundedRectangle {
        RoundedRectangle(cornerRadius: Radius.input, style: .continuous)
    }
}
