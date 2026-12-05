//
//  ClientCoverActions.swift
//  BelloHub
//

import SwiftUI

/// The record's round actions: Book, Register, Message and Call (C4), on the shared row.
struct ClientCoverActions: View {
    let step: ClientRecordNextStep
    /// Her number, which VoiceOver reads with Message and Call (D138); nil when there is none to call.
    let phone: String?
    let perform: (ClientCoverAction) -> Void

    var body: some View {
        let made = ClientCoverAction.make(step: step, hasPhone: phone != nil)
        RoundActionRow(actions: made.actions.map { round($0, isMain: $0 == made.main) })
            .accessibilityElement(children: .contain)
            .accessibilityIdentifier("clientRecord.nextStep")
    }

    private func round(_ action: ClientCoverAction, isMain: Bool) -> RoundAction {
        RoundAction(
            id: identifier(action), icon: icon(action), title: Text(title(action)), isMain: isMain, hint: hint(action)
        ) { perform(action) }
    }

    private var phoneHint: Text? {
        phone.map { Text(verbatim: $0) }
    }

    private func identifier(_ action: ClientCoverAction) -> String {
        switch action {
        case .book: "clientRecord.next.bookButton"
        case .register: "clientRecord.registerButton"
        case .message(let appointmentID):
            appointmentID == nil ? "clientProfile.messageButton" : "clientRecord.next.messageButton"
        case .call: "clientProfile.callButton"
        }
    }

    private func icon(_ action: ClientCoverAction) -> Icon {
        switch action {
        case .book: .calendar
        case .register: .register
        case .message: .chat
        case .call: .phone
        }
    }

    private func title(_ action: ClientCoverAction) -> LocalizedStringKey {
        switch action {
        case .book: "clientRecord.action.book"
        case .register: "clientRecord.action.register"
        case .message: "clientProfile.message"
        case .call: "clientProfile.call"
        }
    }

    private func hint(_ action: ClientCoverAction) -> Text? {
        switch action {
        case .book: nil
        // The word on the button is short; the hint says the whole thing.
        case .register: Text("clientRecord.register")
        case .message(let appointmentID):
            if appointmentID == nil { phoneHint } else { Text("clientRecord.next.message") }
        case .call: phoneHint
        }
    }
}
