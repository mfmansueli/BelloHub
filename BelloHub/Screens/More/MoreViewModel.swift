//
//  MoreViewModel.swift
//  BelloHub
//

import Foundation
import Observation

/// What More reads for its status lines beyond the shared services (More canvas R11, D323): her services, for "12
/// services · 2 with no price". A failed read leaves the row without a status line, as before it was read.
@MainActor
@Observable
final class MoreViewModel {
    private(set) var services: [Service]?
    private var isLoading = false

    // MARK: - Loading

    func load(_ repository: (any AgendaRepository)?) async {
        guard let repository, !isLoading else { return }
        isLoading = true
        defer { isLoading = false }
        if let read = try? await repository.services() { services = read }
    }
}
