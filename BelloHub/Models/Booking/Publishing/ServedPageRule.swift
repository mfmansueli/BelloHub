//
//  ServedPageRule.swift
//  BelloHub
//

import Foundation

/// D205: her booking page is one per account, and the server holds it. Every device shows the address and the state the
/// server serves; a device claims an address only when she saved it on that device, and never sends its copy of the
/// page over one another device published after it. Pure.
enum ServedPageRule {
    /// What happens to the address on this device.
    enum Address: Equatable {
        /// The server and this device agree, or there is nothing to do yet.
        case keep
        /// Her new address, saved on this device: it goes to the server with the next publish.
        case claim(String)
        /// The address the server holds replaces this device's (another device changed it, or this one never had it).
        case adopt(String)
    }

    /// What this device shows of her page after reading it from the server.
    enum Follow: Equatable {
        /// This device published last, or no page exists: what it knows stands.
        case keepLocal
        case online
        case paused(until: Date?)
        /// Not taking bookings, with no pause of hers behind it: another device took the page offline.
        case stopped
    }

    /// `account` is the server's address, `local` this device's, `chosenHere` the one she saved on this device and
    /// the server has not taken yet.
    static func address(account: String?, local: String?, chosenHere: String?) -> Address {
        let account = account.flatMap { $0.isEmpty ? nil : $0 }
        guard let local, !local.isEmpty else { return account.map { .adopt($0) } ?? .keep }
        guard let account else { return .claim(local) }
        if account == local { return .keep }
        return chosenHere == local ? .claim(local) : .adopt(account)
    }

    /// Another device published the page after this one did (or this one never did).
    static func isNewerElsewhere(servedAt: Date?, publishedHere: Date?) -> Bool {
        guard let servedAt else { return false }
        guard let publishedHere else { return true }
        return servedAt > publishedHere
    }

    /// `localAccepting`: whether this device's own copy of the page takes bookings (her pause travels with her data).
    static func follow(_ page: ServedPage?, newerElsewhere: Bool, localAccepting: Bool) -> Follow {
        guard let page, newerElsewhere else { return .keepLocal }
        if page.acceptingBookings { return .online }
        if let until = page.pausedUntil { return .paused(until: until) }
        return localAccepting ? .stopped : .paused(until: nil)
    }
}
