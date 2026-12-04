//
//  FormLinkEntry.swift
//  BelloHub
//

import Foundation

/// One link of a form, with how it is and who it is for (D163, F3). No IO.
struct FormLinkEntry: Identifiable, Hashable, Sendable {
    let link: FormLink
    let state: FormLinkState
    /// Nil when the client is no longer on this iPhone.
    let clientName: String?

    var id: UUID { link.id }
}
