//
//  BookingSyncService+Cache.swift
//  BelloHub
//

import Foundation

/// The last snapshot read from the server, kept per user in her defaults so the inbox shows at once on the next start.
extension BookingSyncService {
    func persist() {
        guard let userID else { return }
        defaults.set(try? JSONEncoder().encode(snapshot), forKey: Self.key(userID))
    }

    static func load(_ defaults: UserDefaults, key: String) -> InboxSnapshot? {
        guard let data = defaults.data(forKey: key) else { return nil }
        return try? JSONDecoder().decode(InboxSnapshot.self, from: data)
    }

    static func key(_ userID: String) -> String { DefaultsKey.inboxSnapshot + "." + userID }
}
