//
//  ApprovalNumber.swift
//  BelloHub
//

import SwiftUI

/// The six digits both screens show (D348), in two groups ("482 913") so they never look like a code to type. Read
/// digit by digit by VoiceOver. Struck through when the request expired (K20).
struct ApprovalNumber: View {
    let number: String
    var isExpired = false

    var body: some View {
        Text(verbatim: KeyRequestCrypto.grouped(number))
            .font(Typography.moment.monospacedDigit())
            .tracking(2)
            .foregroundStyle(isExpired ? Palette.ink2 : Palette.ink)
            .strikethrough(isExpired)
            .accessibilityLabel(Text(verbatim: number.map(String.init).joined(separator: " ")))
            .accessibilityIdentifier("approval.number")
    }
}
