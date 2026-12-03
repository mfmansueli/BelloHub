//
//  RememberedLine.swift
//  BelloHub
//

import Foundation

/// One thing she chose to remember always about a person ("Lembrar sempre", boards 10R, 14E): her words and since when.
/// Kept next to `Client.importantNote`, which is never rewritten: the text saved before lines existed reads as one
/// more line, with no date. Encrypted at rest like the note (docs/05-DATA-MODEL.md).
struct RememberedLine: Identifiable, Hashable, Codable, Sendable {
    let id: UUID
    var text: String
    /// The day it has been true since: the visit's day for a line from a visit, the day she wrote it otherwise.
    var since: Date
    /// The visit it came from; nil when she wrote it on the record.
    var recordID: UUID?
    /// The form answer it came from.
    var responseID: UUID?

    init(id: UUID = UUID(), text: String, since: Date, recordID: UUID? = nil, responseID: UUID? = nil) {
        self.id = id
        self.text = text
        self.since = since
        self.recordID = recordID
        self.responseID = responseID
    }
}
