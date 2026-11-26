//
//  RegistrationLimitNote.swift
//  BelloHub
//

import SwiftUI

/// The sentence every screen that can create clients shows before she does (D42): the first 10 registrations are free
/// and deleted clients still count, with an "x of 10 used" counter. Hidden with a plan, where there is no limit.
struct RegistrationLimitNote: View {
    let usage: RegistrationUsage
    @Environment(\.locale) private var locale

    var body: some View {
        if !usage.isUnlimited {
            VStack(alignment: .leading, spacing: Spacing.xs) {
                Text("registration.limit.explainer").font(Typography.footnote).foregroundStyle(Palette.ink2)
                Text(Self.counter(usage).localized(in: locale))
                    .font(Typography.footnoteStrong).foregroundStyle(Palette.ink)
                    .motionNumber(usage.used)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .accessibilityElement(children: .combine)
            .accessibilityIdentifier("registration.limitNote")
        }
    }

    /// "4 of 10 free registrations used": the one wording of the counter, here, on the Plan screen and under More's
    /// plan row (SET-07).
    static func counter(_ usage: RegistrationUsage) -> LocalizedStringResource {
        LocalizedStringResource(
            "registration.limit.counter", defaultValue: "\(usage.used) of \(usage.limit) free registrations used"
        )
    }
}

#Preview {
    RegistrationLimitNote(usage: RegistrationUsage(quota: RegistrationQuota(ledgerCount: 4, hasActivePlan: false)))
        .padding()
}
