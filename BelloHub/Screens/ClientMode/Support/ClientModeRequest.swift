//
//  ClientModeRequest.swift
//  BelloHub
//

import Foundation

/// What client mode opens on (P4, F9b to F9h): one of her forms or consents, for one client, filled in on her own
/// iPhone, which she hands to the client. The form is the version she has now; the answers or the signature are kept
/// against that version, like an answer or a signature by link. The health form (D252) comes as `health`: its
/// questions are `form`, its answers are kept as a new health form.
struct ClientModeRequest: Identifiable, Hashable, Sendable {
    let clientID: UUID
    /// The client's name, for the header ("For Ana · Hand back at the end") and the end ("All set, Ana").
    let clientName: String
    let form: CustomForm
    let id: UUID
    /// The health form's update in person (D252); nil for one of her forms or consents.
    let health: ClientModeHealth?

    init(clientID: UUID, clientName: String, form: CustomForm, id: UUID = UUID()) {
        self.clientID = clientID
        self.clientName = clientName
        self.form = form
        self.id = id
        health = nil
    }

    init(clientID: UUID, clientName: String, health: ClientModeHealth, id: UUID = UUID()) {
        self.clientID = clientID
        self.clientName = clientName
        form = health.form
        self.id = id
        self.health = health
    }

    var isConsent: Bool { form.kind == .consent }
}
