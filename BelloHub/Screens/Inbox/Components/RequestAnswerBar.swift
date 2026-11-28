//
//  RequestAnswerBar.swift
//  BelloHub
//

import SwiftUI

/// The bottom bar of a request: Decline (secondary) and the one primary answer. Side by side at the default sizes,
/// stacked at the accessibility sizes so neither label is cut. A screen that asks before declining hands its question
/// to the bar, which puts it on the Decline button: on iOS 26 the question opens from the view it is attached to
/// (`anchoredConfirmation`), and the bar is as wide as the screen.
struct RequestAnswerBar<DeclineActions: View, DeclineMessage: View>: View {
    let primaryTitle: Text
    let identifierPrefix: String
    var canAccept = true
    let onDecline: () -> Void
    let onAccept: () -> Void
    /// The question Decline asks first, shown while `confirmsDecline` is true; never shown when it declines at once.
    private let declineTitle: Text
    private let confirmsDecline: Binding<Bool>
    private let declineActions: () -> DeclineActions
    private let declineMessage: () -> DeclineMessage

    /// A bar whose Decline asks `declineTitle` first: `onDecline` sets `confirmsDecline`.
    init(
        primaryTitle: Text, identifierPrefix: String, canAccept: Bool = true,
        onDecline: @escaping () -> Void, onAccept: @escaping () -> Void,
        declineTitle: Text, confirmsDecline: Binding<Bool>,
        @ViewBuilder declineActions: @escaping () -> DeclineActions,
        @ViewBuilder declineMessage: @escaping () -> DeclineMessage
    ) {
        self.primaryTitle = primaryTitle
        self.identifierPrefix = identifierPrefix
        self.canAccept = canAccept
        self.onDecline = onDecline
        self.onAccept = onAccept
        self.declineTitle = declineTitle
        self.confirmsDecline = confirmsDecline
        self.declineActions = declineActions
        self.declineMessage = declineMessage
    }

    var body: some View {
        FittingRow(fillsWidth: true) {
            Button(action: onDecline) { Text("inbox.decline") }
                .buttonStyle(.belloSecondary)
                .accessibilityIdentifier("\(identifierPrefix).declineButton")
                .anchoredConfirmation(
                    declineTitle, isPresented: confirmsDecline, actions: declineActions, message: declineMessage
                )
            if canAccept {
                Button(action: onAccept) { primaryTitle }
                    .buttonStyle(.belloPrimary)
                    .accessibilityIdentifier("\(identifierPrefix).acceptButton")
            }
        }
        .padding(.horizontal, Spacing.gutter)
        .padding(.vertical, Spacing.md)
        .background(Palette.bg)
    }
}

extension RequestAnswerBar where DeclineActions == EmptyView, DeclineMessage == EmptyView {
    /// A bar whose Decline declines at once.
    init(
        primaryTitle: Text, identifierPrefix: String, canAccept: Bool = true,
        onDecline: @escaping () -> Void, onAccept: @escaping () -> Void
    ) {
        self.init(
            primaryTitle: primaryTitle, identifierPrefix: identifierPrefix, canAccept: canAccept,
            onDecline: onDecline, onAccept: onAccept,
            declineTitle: Text(verbatim: ""), confirmsDecline: .constant(false),
            declineActions: { EmptyView() }, declineMessage: { EmptyView() }
        )
    }
}
