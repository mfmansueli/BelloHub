//
//  RecordRoute.swift
//  BelloHub
//

import Foundation

/// A client's record screens, pushed from the client profile (and from anywhere that shows one). A stack adds
/// `.recordDestinations()` at its root.
enum RecordRoute: Hashable, Sendable {
    /// One visit's full details: everything its record says, its photos, incidents, documents and change history.
    case visit(recordID: UUID)
    /// The review of one answer to one of her forms (FORMS-C, D133).
    case formResponse(clientID: UUID, responseID: UUID)
}
