//
//  CredentialsNotice.swift
//  BelloHub
//

import Foundation

/// One notice at the top of her credentials (D125).
enum CredentialsNotice: Hashable, Identifiable, Sendable {
    /// A change did not save.
    case saveError
    /// The list could not be read.
    case loadError
    /// More credentials than her booking page shows.
    case pageLimit

    var id: Self { self }
}
