//
//  PublishingService+PagePreview.swift
//  BelloHub
//

import Foundation

extension PublishingService {
    /// "See the whole page" (BB11, BB12, D280): her page and hours exactly as the next publish would send them, behind
    /// a short-lived token, so the web page opens in preview mode. Nothing is published and the publish state does not
    /// change. Her address must be claimed first (the server keeps the preview under it); the caller opens "Your link"
    /// when she has none. Throws `PublishSourceError` or `BookingRepositoryError`.
    func createPagePreview() async throws -> URL {
        let inputs = try await source.inputs(now: now())
        let profile = PublishPayloads.profile(inputs, now: now(), previousServices: lastProfile?.profile.services ?? [])
        let availability = PublishPayloads.availability(inputs, now: now())
        try await ensureAccountAndAddress(inputs)
        let preview = try await repository.createPagePreview(
            PagePreviewRequest(profile: profile.profile, availability: availability)
        )
        return preview.url
    }
}
