//
//  MailboxService+Store.swift
//  BelloHub
//

import Foundation

/// What `MailboxService` keeps per user between launches: ids, times and the data-request steps, never an opened
/// item's content.
extension MailboxService {
    struct Stored: Codable {
        var undecryptable: [UndecryptableItem] = []
        var imports: [HealthFormImport] = []
        /// Optional: stores written before check-ins were announced have none.
        var announced: [String]?
        /// Optional: stores written before D67 have none.
        var serverAlerts: Bool?
        /// Optional: stores written before JOURNEY-01 have none.
        var dataRequests: [String: DataRequestProgress]?
        var answeredRequests: [AnsweredDataRequest]?
        /// Optional: stores written before D177 have none.
        var photoItems: [String]?
        /// Optional: stores written before D201 have none.
        var setAside: [String]?
    }

    static func load(_ defaults: UserDefaults, key: String) -> Stored? {
        guard let data = defaults.data(forKey: key) else { return nil }
        return try? JSONDecoder().decode(Stored.self, from: data)
    }

    static func key(_ userID: String) -> String { DefaultsKey.mailboxUndecryptable + "." + userID }
}
