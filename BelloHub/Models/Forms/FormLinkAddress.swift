//
//  FormLinkAddress.swift
//  BelloHub
//

import Foundation

/// The address of an individual form link as the server answers it (`createFormLink`, D132): the URL the client
/// opens and when it stops working. Never stored: the same link id always gives the same URL again.
struct FormLinkAddress: Hashable, Sendable {
    let url: URL
    let expiresAt: Date
}
