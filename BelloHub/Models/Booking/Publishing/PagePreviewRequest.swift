//
//  PagePreviewRequest.swift
//  BelloHub
//

import Foundation

/// The request of `createPagePreview` (firebase/functions/API.md section 6.2, D280): her page and hours exactly as
/// `publishProfile` and `publishAvailability` would take them, so the full-page preview (BB11, BB12) shows what going
/// online would publish. Nothing is published by it.
struct PagePreviewRequest: Encodable, Equatable, Sendable {
    var profile: PublishProfileRequest.Profile
    var availability: PublishAvailabilityRequest?
}
