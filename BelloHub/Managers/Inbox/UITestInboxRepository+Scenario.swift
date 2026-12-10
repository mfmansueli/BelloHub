//
//  UITestInboxRepository+Scenario.swift
//  BelloHub
//

#if DEBUG
import Foundation

extension UITestInboxRepository {
    /// What the in-memory server serves (`-uiInbox <scenario>`).
    enum Scenario: String {
        case fixtures
        case newClientHeld
        case unverified
        case linkVisit
        case clientOnTheWeb
        case refusesMove
        /// Only Bianca's booking; the client moves it to tomorrow on the web while the app stays open: every read from
        /// eight seconds after the first serves the move (D202, the agenda shows it without a notification).
        case clientMovesOnTheWeb
        /// Only Bianca's booking, a home visit (D116).
        case homeVisit
        /// `homeVisit`, with the address Bianca sent sealed from the booking page (D236).
        case homeVisitAddress
        /// `fixtures` plus what clients sent (flow-mailbox): Helena's check-in reporting a reaction, Camila's request
        /// to delete her data and a health form no booking on the phone matches.
        case mailbox
        /// `mailbox`, with the first `deleteClientServerData` refused for good (D74).
        case mailboxRefusesDeletion
        /// `fixtures` plus two photos Helena sent after booking (D177): the first becomes her photo, the second waits
        /// as an offer on her record.
        case clientPhoto
        /// `fixtures`, with Ana's request declined on her other device just before this one's answer arrives: the
        /// answer is refused (BOOKING_NOT_ACTIVE) and the screen shows the other device's answer (S5).
        case answeredElsewhere

        /// Only Bianca's booking: Home's next visit is hers, nothing else arrives.
        var isLinkVisitOnly: Bool {
            [.linkVisit, .clientOnTheWeb, .refusesMove, .homeVisit, .homeVisitAddress, .clientMovesOnTheWeb]
                .contains(self)
        }
        /// What clients sent (flow-mailbox) is served.
        var servesMailbox: Bool { [.mailbox, .mailboxRefusesDeletion].contains(self) }
    }
}
#endif
