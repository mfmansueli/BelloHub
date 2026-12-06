//
//  ClientFile.swift
//  BelloHub
//

import Foundation

/// A file she keeps for a client that she did not make (D188, C5 and H2.5): an exam, a report or a prescription the
/// client brought or sent on WhatsApp, or one the client sent through a form link (`fromClient`). It shows in
/// Documents → Kept → Files. The bytes, the file name and her label are sealed, with the same limits as a consent's
/// paper (`ConsentDocument`, up to 10 MB). Deleted with the client.
struct ClientFile: Identifiable, Hashable, Codable, Sendable {
    let id: UUID
    var clientID: UUID
    /// The visit it belongs to, when there is one (a form link sent for a booking files into that visit).
    var recordID: UUID?
    var createdAt: Date
    /// It came from the client through a form link; false for a file she added herself.
    var fromClient: Bool
    /// The answer it came with (`FormResponse.id`), so the answer page shows it with the questions.
    var formResponseID: UUID?
    /// When she first opened a file the client sent (F4): until then it waits in Documents → To see. Nil for a file
    /// she added herself, which is kept at once.
    var seenAt: Date?

    // Encrypted at rest.
    /// What it is, in her words or the client's ("Blood test, November"). Empty shows the file's name.
    var label: String?
    /// The bytes, the file name and the type, as they were sent.
    var document: ConsentDocument

    /// The client sent it and she has not opened it yet: Documents shows it under To see.
    var isNew: Bool { fromClient && seenAt == nil }

    init(
        id: UUID = UUID(), clientID: UUID, recordID: UUID? = nil, createdAt: Date, fromClient: Bool = false,
        formResponseID: UUID? = nil, seenAt: Date? = nil, label: String? = nil, document: ConsentDocument
    ) {
        self.id = id
        self.clientID = clientID
        self.recordID = recordID
        self.createdAt = createdAt
        self.fromClient = fromClient
        self.formResponseID = formResponseID
        self.seenAt = seenAt
        self.label = label
        self.document = document
    }
}
