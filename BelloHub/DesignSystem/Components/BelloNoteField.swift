//
//  BelloNoteField.swift
//  BelloHub
//

import SwiftUI

/// A field for a few lines of free text (a note, an answer in the client's own words): the look of `BelloTextField`
/// with a minimum of three lines that grows as she types. `BelloTextField` stays one line, which suits names and phone
/// numbers; this one exists because a note that scrolls sideways cannot be read back.
/// `title` is also the field's accessibility label; `showsTitle: false` hides it when the screen already shows the
/// question above. `isSensitive` turns off autocorrection and autocapitalization, so the keyboard never learns
/// clinical text.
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
    /// Goes on the text field itself: an identifier on the surrounding stack would overwrite its children's.
    var identifier: String?
    @FocusState private var isFocused: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.sm) {
            if showsTitle {
                title
                    .font(Typography.metaStrong)
                    .foregroundStyle(Palette.ink2)
                    .accessibilityHidden(true)
            }
            ZStack(alignment: .topLeading) {
                if let prompt, text.isEmpty {
                    Text.prompt(prompt)
                        .fixedSize(horizontal: false, vertical: true)
                        .accessibilityHidden(true)
                }
                TextField(text: $text, axis: .vertical) { title }
                    .lineLimit(3...8)
                    .foregroundStyle(Palette.ink)
                    .focused($isFocused)
                    .autocorrectionDisabled(isSensitive)
                    .textInputAutocapitalization(isSensitive ? .never : nil)
                    .accessibilityHint(hint)
                    .accessibilityIdentifier(identifier ?? "")
            }
            .font(Typography.body)
            .padding(.horizontal, Spacing.md)
            .padding(.vertical, Spacing.row)
            .frame(maxWidth: .infinity, minHeight: 52, alignment: .topLeading)
            .background(Palette.sunken, in: shape)
            .fieldBorder(focused: isFocused, in: shape)
        }
    }

    /// The prompt, read after the field's name while she has written nothing.
    private var hint: Text {
        guard text.isEmpty, let prompt else { return Text(verbatim: "") }
        return Text(prompt)
    }

    private var shape: RoundedRectangle {
        RoundedRectangle(cornerRadius: Radius.input, style: .continuous)
    }
}
