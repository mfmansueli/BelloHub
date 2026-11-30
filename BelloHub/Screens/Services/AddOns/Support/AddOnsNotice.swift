//
//  AddOnsNotice.swift
//  BelloHub
//

import Foundation

/// One notice at the top of her add-ons (D125).
enum AddOnsNotice: Hashable, Identifiable, Sendable {
    /// A change did not save.
    case saveError
    /// The list could not be read.
    case loadError
    /// More add-ons than her booking page offers.
    case pageLimit

    var id: Self { self }
}
