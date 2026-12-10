//
//  VisitConflictCard.swift
//  BelloHub
//

import SwiftUI

/// "Changed on two devices" (D209): her other device saved a different version of this visit at the same time. The
/// card shows what that version says, field by field, and lets her keep one of the two; nothing is lost until she
/// chooses. A visit that can no longer be edited directly keeps this version and says how to take the other's words.
struct VisitConflictCard: View {
    let differences: [RecordConflictRules.Difference]
    let canUseOther: Bool
    let onUseOther: () -> Void
    let onKeepThis: () -> Void

    @Environment(\.locale) private var locale

    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.md) {
            InlineNotice(
                style: .warning, title: "visitDetail.conflict.title",
                message: canUseOther ? "visitDetail.conflict.message" : "visitDetail.conflict.locked"
            )
            ListCard {
                ForEach(differences, id: \.field.fieldKey) { difference in
                    VStack(alignment: .leading, spacing: Spacing.xs) {
                        Text(verbatim: difference.field.title(in: locale))
                            .font(Typography.meta)
                            .foregroundStyle(Palette.ink2)
                        if let other = difference.other {
                            Text(verbatim: other).font(Typography.body).foregroundStyle(Palette.ink)
                        } else {
                            Text("visitDetail.conflict.empty").font(Typography.body).foregroundStyle(Palette.ink2)
                        }
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(Spacing.md)
                    .accessibilityElement(children: .combine)
                }
            }
            if canUseOther {
                Button(action: onUseOther) { Text("visitDetail.conflict.useOther") }
                    .buttonStyle(.belloSecondary)
                    .accessibilityIdentifier("visitDetail.conflict.useOtherButton")
            }
            Button(action: onKeepThis) { Text("visitDetail.conflict.keepThis") }
                .buttonStyle(canUseOther ? .belloTertiary : .belloSecondary)
                .accessibilityIdentifier("visitDetail.conflict.keepThisButton")
        }
        .accessibilityIdentifier("visitDetail.conflict")
    }
}
