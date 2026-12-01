//
//  ClientFormLinkStatus.swift
//  BelloHub
//

import Foundation

/// One of her forms sent to this client by link and not answered yet (D128): what the hero's link chip, History and
/// Documents say ("<form> · link created / shared"). FORMS-B owns the links and fills these; the record only shows
/// them.
struct ClientFormLinkStatus: Identifiable, Hashable, Sendable {
    let id: String
    /// The form's title, as she wrote it.
    let formTitle: String
    /// She shared the link (through the share sheet); otherwise it was only created.
    let isShared: Bool
    /// When it was created, or shared once it was.
    let at: Date
}
