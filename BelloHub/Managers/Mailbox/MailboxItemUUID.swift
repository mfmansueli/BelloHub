//
//  MailboxItemUUID.swift
//  BelloHub
//

import Foundation

/// The vault id of what one mailbox item becomes (a photo or a file a client sent, D188 C5): the same item always gives
/// the same id, so filing it again after a lost acknowledgement finds what is already kept and adds nothing.
enum MailboxItemUUID {
    static func make(itemID: String) -> UUID {
        StableUUID.make("bellohub.mailbox.\(itemID)")
    }
}
