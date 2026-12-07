//
//  StableUUID.swift
//  BelloHub
//

import CryptoKit
import Foundation

/// The same UUID for the same name, on every sync and every device: the first 16 bytes of the SHA-256 of the name,
/// marked version 5. What two devices make from one server item (a booking, a mailbox item) gets one id, so iCloud
/// holds two copies of one record, which the vault reads as one (D205, D208), instead of two records. Pure.
enum StableUUID {
    static func make(_ name: String) -> UUID {
        var bytes = Array(SHA256.hash(data: Data(name.utf8)).prefix(16))
        bytes[6] = (bytes[6] & 0x0F) | 0x50
        bytes[8] = (bytes[8] & 0x3F) | 0x80
        return UUID(uuid: (
            bytes[0], bytes[1], bytes[2], bytes[3], bytes[4], bytes[5], bytes[6], bytes[7],
            bytes[8], bytes[9], bytes[10], bytes[11], bytes[12], bytes[13], bytes[14], bytes[15]
        ))
    }
}
