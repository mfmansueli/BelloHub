//
//  PagePreviewViewModel.swift
//  BelloHub
//

import Foundation
import Observation

/// State of "See the whole page" (BB11, BB12, D280, D289): asks for a preview of her draft page and says what
/// happened. The address it gets carries a token, so it is never logged.
@MainActor
@Observable
final class PagePreviewViewModel {
    enum Phase: Equatable {
        case loading
        case ready(URL)
        /// No connection: the thumbnail still shows her page (BB16).
        case offline
        case failed
    }

    private(set) var phase: Phase = .loading
    @ObservationIgnored private let create: @MainActor () async throws -> URL

    /// `create` is `PublishingService.createPagePreview` in the app, a fake in tests.
    init(create: @escaping @MainActor () async throws -> URL) {
        self.create = create
    }

    // MARK: - Loading

    func load() {
        Task { await loadAsync() }
    }

    func loadAsync() async {
        guard !isLoading else { return }
        isLoading = true
        defer { isLoading = false }
        phase = .loading
        do {
            phase = .ready(try await create())
        } catch BookingRepositoryError.unreachable {
            phase = .offline
        } catch {
            phase = .failed
        }
    }

    // MARK: - Private

    @ObservationIgnored private var isLoading = false
}
