//
//  RecordRoute.swift
//  BelloHub
//

import Foundation

/// A client's record screens, pushed from the client profile (and from anywhere that shows one). A stack adds
/// `.recordDestinations()` at its root.
enum RecordRoute: Hashable, Sendable {
    /// 4.7 RecordHistory.
    case history(clientID: UUID)
    /// One visit's full details: everything its record says, its photos, incidents, documents and change history.
    case visit(recordID: UUID)
    /// The review of one answer to one of her forms (FORMS-C, D133).
    case formResponse(clientID: UUID, responseID: UUID)
}

/// The record's sheets.
enum RecordSheet: Hashable, Identifiable, Sendable {
    /// 4.9 Incident, optionally tied to the visit it happened in (by its record, or by the appointment's record), and
    /// started from a check-in when `prefill` is given (FT-10).
    case incident(clientID: UUID, appointmentID: UUID?, recordID: UUID? = nil, prefill: IncidentPrefill? = nil)
    /// A saved incident opened from the record (WORK-03): the note, its follow-up and the next steps.
    case incidentDetail(clientID: UUID, incidentID: UUID)
    /// 4.10 ExportRecord.
    case exportRecord(clientID: UUID)
    /// Photos that belong to no visit, to place each one in the visit it came from.
    case organizePhotos(clientID: UUID)
    /// "Send form" (D132): the health form or one of her own forms, by an individual link; with `linkID`, that
    /// link's status.
    case sendForm(clientID: UUID, linkID: UUID? = nil)
    /// "Ask for a signature" (D188 H2.3): the same sheet, listing her consents by link.
    case askSignature(clientID: UUID)
    /// The signed copy of a consent by link or in person (D188 12.4), as a PDF.
    case consentCopy(clientID: UUID, consentID: UUID)
    /// "Fill in a form" / "Sign a consent" on her iPhone (F7, P4): pick one, then client mode opens for this client.
    case fillHere(clientID: UUID, clientName: String, kind: CustomFormKind)

    var id: Self { self }
}
