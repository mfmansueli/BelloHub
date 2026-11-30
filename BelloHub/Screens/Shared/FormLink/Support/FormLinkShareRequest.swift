//
//  FormLinkShareRequest.swift
//  BelloHub
//

import Foundation

/// The link handed to the share sheet; `Identifiable` so the sheet is presented from an optional of it.
struct FormLinkShareRequest: Identifiable, Equatable, Sendable {
    let id = UUID()
    let url: URL
}
