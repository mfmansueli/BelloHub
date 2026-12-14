//
//  LockedValueRow.swift
//  BelloHub
//

import SwiftUI

/// A setting she sees but cannot change here, as a row of a card (MR-C4, C5, C8): its name in `bodyStrong` `ink` and,
/// at the end, a small lock and the value in `ink2` ("Name  🔒 Allergies", "How it's answered  🔒 Pick one"). It is a
/// `LabeledValueRow` in the setting look, so it lines up with the toggles and menus beside it and stacks the same way;
/// the lock says "fixed" where a bordered empty field read as something to fill in. One element for VoiceOver, the
/// hint saying why it does not change.
struct LockedValueRow: View {
    let label: Text
    let value: Text
    var hint: Text?
    var identifier: String?

    var body: some View {
        LabeledValueRow(label: label, style: .setting) {
            HStack(alignment: .firstTextBaseline, spacing: Spacing.xs) {
                Image(icon: .lock)
                    .iconFont(13, weight: .semibold)
                    .accessibilityHidden(true)
                value
            }
            .foregroundStyle(Palette.ink2)
        }
        .accessibilityHint(hint ?? Text(verbatim: ""))
        .accessibilityIdentifier(identifier ?? "")
    }
}

#if DEBUG
#Preview {
    ListCard(dividerInset: Spacing.md) {
        LockedValueRow(label: Text(verbatim: "Name"), value: Text(verbatim: "Allergies"))
        LockedValueRow(label: Text(verbatim: "In Important to know"), value: Text(verbatim: "Always"))
    }
    .padding()
    .background(Palette.bg)
}
#endif
