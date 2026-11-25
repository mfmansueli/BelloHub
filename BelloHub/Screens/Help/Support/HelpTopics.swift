//
//  HelpTopics.swift
//  BelloHub
//

import Foundation

/// The static help of 7.10: common questions (catalog keys for the question and the answer). Pure data, so the list is
/// tested for completeness against the catalog. The way to reach a person is `SupportContact` (Locked uses it too).
enum HelpTopics {
    struct Topic: Equatable, Identifiable, Sendable {
        let id: String
        var questionKey: String { "help.topic.\(id).question" }
        var answerKey: String { "help.topic.\(id).answer" }
    }

    static let topics: [Topic] = [
        Topic(id: "whereData"), Topic(id: "recoveryKey"), Topic(id: "freeRegistrations"), Topic(id: "bookingLink"),
        Topic(id: "export"), Topic(id: "deleteClient")
    ]
}
