//
//  BookingAttempt.swift
//  BelloHub
//

import Foundation

/// A client she paused tried to book on her page (JOURNEY-07, `bookingAttempts/{id}`, written by the server only;
/// one per client, a second try updates it). Operational data: who, what and when they wanted, never why beyond the
/// pause's own cause. The server deletes it when she starts the count again, turns online booking back on for the
/// client, deletes the client, or 30 days after the last try.
struct BookingAttempt: Identifiable, Hashable, Codable, Sendable {
    /// Why the page was paused for this client.
    enum Cause: String, PersistedEnum {
        /// Her no-show limit with "Pause online booking".
        case noShows
        /// "Stop online booking" on the client.
        case stopped

        static let fallback = Cause.stopped
    }

    struct ClientInfo: Hashable, Codable, Sendable {
        let name: String
        /// E.164, as the page normalized it.
        let phone: String
    }

    let id: String
    var client: ClientInfo
    var cause: Cause
    var serviceName: String
    /// The time the client wanted.
    var startsAt: Date
    /// Tries so far.
    var attempts: Int
    var firstAt: Date
    var lastAt: Date

    init(
        id: String, client: ClientInfo, cause: Cause, serviceName: String, startsAt: Date, attempts: Int = 1,
        firstAt: Date, lastAt: Date
    ) {
        self.id = id
        self.client = client
        self.cause = cause
        self.serviceName = serviceName
        self.startsAt = startsAt
        self.attempts = attempts
        self.firstAt = firstAt
        self.lastAt = lastAt
    }

    /// Fields the server may add later, or leave out, do not throw the document away.
    init(from decoder: any Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        id = try container.decode(String.self, forKey: .id)
        client = try container.decode(ClientInfo.self, forKey: .client)
        cause = Cause(persisted: try container.decodeIfPresent(String.self, forKey: .cause) ?? "")
        serviceName = try container.decodeIfPresent(String.self, forKey: .serviceName) ?? ""
        startsAt = try container.decode(Date.self, forKey: .startsAt)
        attempts = max(try container.decodeIfPresent(Int.self, forKey: .attempts) ?? 1, 1)
        lastAt = try container.decodeIfPresent(Date.self, forKey: .lastAt) ?? startsAt
        firstAt = try container.decodeIfPresent(Date.self, forKey: .firstAt) ?? lastAt
    }
}
