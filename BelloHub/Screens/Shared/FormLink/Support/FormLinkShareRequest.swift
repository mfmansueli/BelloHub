//
//  FormLinkShareRequest.swift
//  BelloHub
//

import Foundation

/// The message with the link handed to the share sheet; `Identifiable` so the sheet opens from an optional of it.
struct FormLinkShareRequest: Identifiable, Equatable, Sendable {
    let id = UUID()
    let message: ClientLinkMessage
}
