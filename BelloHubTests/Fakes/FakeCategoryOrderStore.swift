//
//  FakeCategoryOrderStore.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation

/// Keeps the category order in memory; `failsSaving` makes the next writes throw, as a vault that cannot write.
@MainActor
final class FakeCategoryOrderStore: CategoryOrderStore {
    private(set) var categoryOrder: [String]?
    private(set) var saveCount = 0
    var failsSaving = false

    init(order: [String]? = nil) {
        categoryOrder = order
    }

    func saveCategoryOrder(_ order: [String]) async throws {
        if failsSaving { throw CategoryOrderError.noProfile }
        saveCount += 1
        categoryOrder = order
    }
}
