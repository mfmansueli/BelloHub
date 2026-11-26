//
//  HelpTopics.swift
//  BelloHub
//

import Foundation

/// The static help of 7.10: common questions (catalog keys for the question and the answer) and the screen each answer
/// talks about, so the answer opens it instead of only naming it (SET-20). Pure data, so the list is tested for
/// completeness against the catalog. The way to reach a person is `SupportContact` (Locked uses it too).
enum HelpTopics {
    /// Where an answer's link goes: a screen of the More tab, or the Clients tab (a client's own screens start there).
    enum Destination: Equatable, Sendable {
        case more(MoreRoute)
        case clients
    }

    struct Topic: Equatable, Identifiable, Sendable {
        let id: String
        let destination: Destination?
        var questionKey: String { "help.topic.\(id).question" }
        var answerKey: String { "help.topic.\(id).answer" }
        /// "Open Privacy and security": the button under the answer, when it has a destination.
        var linkKey: String { "help.topic.\(id).link" }
    }

    static let topics: [Topic] = [
        Topic(id: "whereData", destination: .more(.privacy)),
        Topic(id: "recoveryKey", destination: .more(.recoveryKey)),
        Topic(id: "freeRegistrations", destination: .more(.plan)),
        Topic(id: "bookingLink", destination: .more(.bookingPage)),
        Topic(id: "export", destination: .more(.exportAll)),
        Topic(id: "deleteClient", destination: .clients)
    ]
}
