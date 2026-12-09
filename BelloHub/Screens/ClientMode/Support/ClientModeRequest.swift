//
//  ClientModeRequest.swift
//  BelloHub
//

import Foundation

/// What client mode opens on (P4, F9b to F9h): one of her forms or consents, for one client, filled in on her own
/// iPhone, which she hands to the client. The form is the version she has now; the answers or the signature are kept
/// against that version, like an answer or a signature by link.
struct ClientModeRequest: Identifiable, Hashable, Sendable {
    let clientID: UUID
    /// The client's name, for the header ("For Ana · Hand back at the end") and the end ("All set, Ana").
    let clientName: String
    let form: CustomForm
    let id: UUID

    init(clientID: UUID, clientName: String, form: CustomForm, id: UUID = UUID()) {
        self.clientID = clientID
        self.clientName = clientName
        self.form = form
        self.id = id
    }

    var isConsent: Bool { form.kind == .consent }
}
