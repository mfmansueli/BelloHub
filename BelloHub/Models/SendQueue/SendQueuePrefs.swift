//
//  SendQueuePrefs.swift
//  BelloHub
//

import Foundation

/// Her choices for the send queue (More, Messages, "Messages to send"): which kinds it suggests, at what time, and
/// whether the iPhone tells her when messages are waiting. Kept inside `NotificationPrefs` (one copy, in her vault,
/// D216). The reminder's switch and hour are not here: they are `clientRemindersEnabled` and
/// `reminderTimeMinutes`, which the e-mail reminder and "Reminders ready" already follow (one owner).
struct SendQueuePrefs: Hashable, Codable, Sendable {
    /// Kinds she turned off. Never holds `.reminder`.
    var off: Set<SendQueueKind> = []
    /// Minutes she chose for a kind (`SendQueueKind.timing`), by its raw value; a missing kind keeps its default.
    var minutes: [String: Int] = [:]
    /// "Tell me when messages are waiting": the local notification (`SendQueueNotices`).
    var notifies = true

    static let standard = SendQueuePrefs()

    func isOn(_ kind: SendQueueKind) -> Bool {
        !off.contains(kind)
    }

    /// The minutes the kind's time is set with.
    func minutes(for kind: SendQueueKind) -> Int {
        minutes[kind.rawValue] ?? kind.defaultMinutes
    }
}

extension SendQueuePrefs {
    private enum CodingKeys: String, CodingKey {
        case off, minutes, notifies
    }

    /// A kind this build does not know (a newer build wrote it) is dropped instead of failing the whole prefs.
    init(from decoder: any Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        let names = try container.decodeIfPresent([String].self, forKey: .off) ?? []
        off = Set(names.compactMap(SendQueueKind.init(rawValue:)))
        minutes = try container.decodeIfPresent([String: Int].self, forKey: .minutes) ?? [:]
        notifies = try container.decodeIfPresent(Bool.self, forKey: .notifies) ?? true
    }

    func encode(to encoder: any Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(off.map(\.rawValue).sorted(), forKey: .off)
        try container.encode(minutes, forKey: .minutes)
        try container.encode(notifies, forKey: .notifies)
    }
}
