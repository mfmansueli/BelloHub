//
//  MailboxItemUUID.swift
//  BelloHub
//

import CryptoKit
import Foundation

/// The vault id of what one mailbox item becomes (a photo or a file a client sent, D188 C5): the same item always gives
/// the same id, so filing it again after a lost acknowledgement finds what is already kept and adds nothing. The
/// server's item ids are not UUIDs, so the id is the first 16 bytes of the SHA-256 of the item id, marked version 5.
enum MailboxItemUUID {
    static func make(itemID: String) -> UUID {
        var bytes = Array(SHA256.hash(data: Data("bellohub.mailbox.\(itemID)".utf8)).prefix(16))
        bytes[6] = (bytes[6] & 0x0F) | 0x50
        bytes[8] = (bytes[8] & 0x3F) | 0x80
        return UUID(uuid: (
            bytes[0], bytes[1], bytes[2], bytes[3], bytes[4], bytes[5], bytes[6], bytes[7],
            bytes[8], bytes[9], bytes[10], bytes[11], bytes[12], bytes[13], bytes[14], bytes[15]
        ))
    }
}
