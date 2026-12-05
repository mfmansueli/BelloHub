//
//  CategoryOrderStore.swift
//  BelloHub
//

import Foundation

/// Where the order of her service categories is kept (D182): her business profile, which the booking page also
/// reads. The Services screens depend on this slice only, so a test passes a small fake.
@MainActor
protocol CategoryOrderStore: AnyObject {
    /// Nil until she orders or makes a category: then the blocks follow first-seen order.
    var categoryOrder: [String]? { get }
    /// Stores the order; throws when the vault cannot write it, and nothing changes then.
    func saveCategoryOrder(_ order: [String]) async throws
}
