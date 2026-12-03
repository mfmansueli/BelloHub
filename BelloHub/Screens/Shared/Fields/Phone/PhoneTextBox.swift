//
//  PhoneTextBox.swift
//  BelloHub
//

import SwiftUI

/// The number part of a phone field: `BelloTextField`'s box (52 pt, `sunken`, the shared border) around the text that
/// formats itself as she types. Every rule is `PhoneFieldEditor`'s; this only passes the edits on.
struct PhoneTextBox: View {
    let title: LocalizedStringResource
    @Binding var value: PhoneFieldValue
    let prompt: LocalizedStringResource?
    let error: LocalizedStringResource?
    let identifier: String
    let composing: (PhoneFieldValue, String) -> PhoneFieldValue
    let edit: (PhoneFieldValue, TextInputEdit) -> PhoneFieldEdit

    @State private var isFocused = false
    @Environment(\.locale) private var locale
    @Environment(\.fieldFocusRequest) private var focusRequest
    @Environment(\.isStaticRendering) private var isStaticRendering

    /// `BelloTextField`'s height, and the country control's beside it.
    static let height: CGFloat = 52

    var body: some View {
        ZStack(alignment: .leading) {
            if value.text.isEmpty, let prompt {
                Text(prompt.localized(in: locale))
                    .font(Typography.body)
                    .foregroundStyle(Palette.ink2)
                    .multilineTextAlignment(.leading)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.horizontal, Spacing.md)
                    .padding(.vertical, Spacing.sm)
                    .allowsHitTesting(false)
                    .accessibilityHidden(true)
            }
            if isStaticRendering { picture } else { input }
        }
        .frame(maxWidth: .infinity, minHeight: Self.height, alignment: .leading)
        .background(Palette.sunken, in: shape)
        .fieldBorder(focused: isFocused, error: error != nil, in: shape)
        .onChange(of: focusRequest) { _, count in if count > 0 { isFocused = true } }
    }

    private var input: some View {
        EditedTextInput(
            value: $value, isFocused: $isFocused, label: resolved(title), prompt: prompt.map(resolved) ?? "",
            hint: error.map(resolved) ?? "", identifier: identifier, keyboard: .phonePad,
            contentType: .telephoneNumber, height: Self.height, text: \.text,
            edit: { value, change in
                let edit = edit(value, change)
                return (edit.value, edit.caret)
            },
            composing: composing
        )
    }

    /// A UIKit view is not drawn into a picture (`ImageRenderer`): the snapshots show the same text without it.
    private var picture: some View {
        Text(verbatim: BidiIsolate.wrapLeftToRight(value.text))
            .font(Typography.body)
            .foregroundStyle(Palette.ink)
            .padding(.horizontal, Spacing.md)
    }

    private var shape: RoundedRectangle {
        RoundedRectangle(cornerRadius: Radius.input, style: .continuous)
    }

    private func resolved(_ resource: LocalizedStringResource) -> String {
        resource.resolved(in: locale)
    }
}
