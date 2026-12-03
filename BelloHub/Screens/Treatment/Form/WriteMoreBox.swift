//
//  WriteMoreBox.swift
//  BelloHub
//

import SwiftUI

/// "Write more" at the end of a written field's list (D163, R3): her own words, or what she can write, in a bordered
/// box that opens the writing page. A box and not a field, so the keyboard never covers the line or the bottom bar.
struct WriteMoreBox: View {
    let text: String
    let identifier: String
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Group {
                if text.isEmpty {
                    Text("visitForm.write.more").foregroundStyle(Palette.ink2)
                } else {
                    Text(verbatim: text).foregroundStyle(Palette.ink)
                }
            }
            .font(Typography.body)
            .multilineTextAlignment(.leading)
            .fixedSize(horizontal: false, vertical: true)
            .padding(Spacing.md)
            .frame(maxWidth: .infinity, minHeight: Spacing.gloveTarget, alignment: .leading)
            .overlay {
                RoundedRectangle(cornerRadius: Radius.option, style: .continuous).strokeBorder(Palette.fieldBorder)
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(.belloRow)
        .accessibilityLabel(Text("visitForm.write.more"))
        .accessibilityValue(Text(verbatim: text))
        .accessibilityIdentifier("\(identifier).write")
    }
}
