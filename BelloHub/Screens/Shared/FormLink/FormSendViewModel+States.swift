//
//  FormSendViewModel+States.swift
//  BelloHub
//

import Foundation

/// Where the send sheet is, and why a link was not made.
extension FormSendViewModel {
    enum Phase: Equatable {
        case loading
        /// Choosing who it is for.
        case choosingClient
        /// Choosing the form.
        case choosing
        /// The link's status: created, copied, shared, answered, expired, ending or ended.
        case link(UUID)
        /// The client is gone (their data was deleted).
        case missing
        /// The client could not be read: an error with Try again, never "gone".
        case failed
    }

    /// Why the link was not made, as a notice with what to do next.
    enum Problem: Equatable {
        /// No connection: nothing was sent, and trying again asks for the same link.
        case offline
        /// The links open on her booking page, which is not online yet.
        case pageNotOnline
        /// She has no health form to send yet.
        case noHealthForm
        /// Anything else, in words.
        case other(String)
    }
}
