//
//  VisitFieldLabel.swift
//  BelloHub
//

import SwiftUI

/// The name above a field of the visit form, with "Required" beside it when her template needs the field to finalize,
/// the way the record's own fields are labeled (the approved prototype). The mark is a word in a capsule, never a
/// color or an asterisk alone; it wraps under the name when both do not fit whole (the shared `FieldHeader`, D139a).
struct VisitFieldLabel: View {
    let name: String
    var isRequired = false
    /// She tried to finalize and it is still empty: the mark turns to the warning color and says so to VoiceOver; the
    /// notice above names every such field.
    var isMissing = false
    var identifier: String?

    var body: some View {
        FieldHeader(title: Text(verbatim: name)) {
            if isRequired {
                Text("visitForm.required.badge")
                    .font(Typography.caption)
                    .foregroundStyle(isMissing ? Palette.coralText : Palette.roseDeepText)
                    .padding(.horizontal, Spacing.sm)
                    .frame(minHeight: 22)
                    .background(isMissing ? Palette.coralBg : Palette.roseWash, in: Capsule())
                    .fixedSize()
            }
        }
        .accessibilityElement(children: .combine)
        .accessibilityValue(isMissing ? Text("visitForm.required.missing") : Text(verbatim: ""))
        .accessibilityIdentifier(identifier ?? "")
    }
}

#Preview {
    VStack(alignment: .leading) {
        VisitFieldLabel(name: "Procedimento", isRequired: true)
        VisitFieldLabel(name: "Áreas")
    }
    .padding()
    .background(Palette.bg)
}
