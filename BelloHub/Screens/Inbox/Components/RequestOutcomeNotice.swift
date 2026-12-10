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
    /// S5: the outcome came from her other device (`RefusedAnswer`): the line says so under it.
    var answeredElsewhere = false

    var body: some View {
        Group {
            switch phase {
            case .sending:
                StatusLine(text: Text(isWaitingForNetwork ? "inbox.sending.offline" : "inbox.sending"), isBusy: true)
            case .accepted:
                outcome(acceptedText, icon: .check)
            case .declined:
                outcome(declinedText, icon: .info)
            case .withdrawn:
                StatusLine(text: Text("inbox.withdrawn"), icon: .info)
            default:
                EmptyView()
            }
        }
        .accessibilityIdentifier(answeredElsewhere ? identifier + ".answeredElsewhere" : identifier)
    }

    @ViewBuilder
    private func outcome(_ text: LocalizedStringKey, icon: Icon) -> some View {
        if answeredElsewhere {
            StatusLine(title: Text(text), text: Text("inbox.answeredElsewhere"), icon: icon)
        } else {
            StatusLine(text: Text(text), icon: icon)
        }
    }
}
