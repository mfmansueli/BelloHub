//
//  MailboxClientFinding.swift
//  BelloHub
//

import Foundation

/// What `MailboxClientMatcher.find` worked out for one sealed item (D82): the client for sure (her own visit of the
/// item's booking), or only a likely client she has to confirm, or, for a data request whose typed phone is not the
/// client's or the booking's number, nobody at all (`numberMismatch`). Ids only, in memory with the item.
struct MailboxClientFinding: Hashable, Sendable {
    var match: MailboxClientMatch?
    var likely: MailboxClientMatch?
    /// SEC-04: the request's typed phone is neither the found client's number nor the booking's: no answer from here.
    var numberMismatch = false
}
