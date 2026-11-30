//
//  RequestOutcomeNotice.swift
//  BelloHub
//

import SwiftUI

/// What became of a request once she answered (2.10, 2.11): on its way, accepted, declined or withdrawn. The texts of
/// "accepted" and "declined" are the screen's, because a booking and a reschedule end differently. D125: all of them
/// are status lines (a confirmation or a fact, nothing to do), the sending one with a spinner for its icon.
struct RequestOutcomeNotice: View {
    let phase: InboxRequestPhase
    let acceptedText: LocalizedStringKey
    let declinedText: LocalizedStringKey
    let isWaitingForNetwork: Bool
    let identifier: String

    var body: some View {
        Group {
            switch phase {
            case .sending:
                StatusLine(text: Text(isWaitingForNetwork ? "inbox.sending.offline" : "inbox.sending"), isBusy: true)
            case .accepted:
                StatusLine(text: Text(acceptedText), icon: .check)
            case .declined:
                StatusLine(text: Text(declinedText), icon: .info)
            case .withdrawn:
                StatusLine(text: Text("inbox.withdrawn"), icon: .info)
            default:
                EmptyView()
            }
        }
        .accessibilityIdentifier(identifier)
    }
}
