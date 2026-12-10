//
//  FormLinkStatusChip.swift
//  BelloHub
//

import SwiftUI

/// The one chip of a sent form, consent or health form (P6, D230): Waiting, To review, Kept or Expired, in the app's
/// status tones (a link sent is `info`, what waits for her `pending`, kept `completed`, lost `attention`). Every
/// screen that shows a link's status uses this one, so the four words and colors never drift apart; where it shows at
/// all is `FormLinkStatusRules.showsChip`.
struct FormLinkStatusChip: View {
    let status: FormLinkStatus

    var body: some View {
        StatusChip(text: Text(status.title), style: Self.style(of: status))
            .accessibilityIdentifier("formLinkStatus.\(status.rawValue)")
    }

    static func style(of status: FormLinkStatus) -> StatusStyle {
        switch status {
        case .waiting: StatusPalette.info
        case .toReview: StatusPalette.pending
        case .kept: StatusPalette.completed
        case .expired: StatusPalette.attention
        }
    }
}

#if DEBUG
#Preview {
    VStack(alignment: .leading, spacing: Spacing.sm) {
        ForEach(FormLinkStatus.allCases) { FormLinkStatusChip(status: $0) }
    }
    .padding()
    .background(Palette.bg)
}
#endif
