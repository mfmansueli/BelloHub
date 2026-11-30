//
//  AvailabilityNotice.swift
//  BelloHub
//

import Foundation

/// One notice at the top of her hours (D125).
enum AvailabilityNotice: Hashable, Identifiable, Sendable {
    /// A change to her hours did not save.
    case saveError
    /// Her hours could not be read.
    case loadError
    /// The hours shown are the suggested starter week.
    case starter

    var id: Self { self }
}
