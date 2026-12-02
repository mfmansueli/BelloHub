//
//  PhotoConsentRules.swift
//  BelloHub
//

import Foundation

/// What the app reads from the photo consents she records (D55). It is information only: who sees a photo and whether
/// she shares it is her choice, never blocked by a missing consent (D143m).
enum PhotoConsentRules {
    /// The most recent photo consent record she marked signed (D55), or nil. An unsigned record counts for nothing.
    static func latestPhotoConsent(_ consents: [ConsentRecord]) -> ConsentRecord? {
        consents.filter { $0.kind == .photos && $0.isSigned }.max { $0.effectiveDate < $1.effectiveDate }
    }

    /// The photos the side-by-side preview shows: the latest "before" and the latest "after".
    static func pair(_ photos: [Photo]) -> (before: Photo?, after: Photo?) {
        func latest(_ kind: PhotoKind) -> Photo? {
            photos.filter { $0.kind == kind }.max { $0.takenAt < $1.takenAt }
        }
        return (latest(.before), latest(.after))
    }
}
