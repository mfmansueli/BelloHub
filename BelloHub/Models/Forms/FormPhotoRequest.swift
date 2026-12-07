//
//  FormPhotoRequest.swift
//  BelloHub
//

import Foundation

/// What a photo request asks the client for (D188, canvas `formularios-fotos-2026-12`): the purpose the photos land
/// with in the visit (the app's three, Before, Progress and After; D189 adds no fourth), how many (1 to 4,
/// `FormRequestRules.photoCounts`) and whether the page shows photo tips. "What to photograph" is the question's
/// text. Published as it is inside `PublicForm`, so the coding keys are part of the wire: **never rename one**.
struct FormPhotoRequest: Hashable, Codable, Sendable {
    var purpose: PhotoKind
    var count: Int
    /// "Show photo tips": the page shows how to take a good photo (light, distance) before the camera.
    var showsTips: Bool
    /// How to take them, under the request's title on the page ("From the front and from each side, in daylight"):
    /// filled by a suggestion of her profession, and hers to change (D199). Nil when there is none; at most
    /// `FormRequestRules.maxPhotoDetailsCharacters`. Optional on the wire: a form published before it reads the same.
    var details: String?

    init(purpose: PhotoKind = .before, count: Int = 1, showsTips: Bool = true, details: String? = nil) {
        self.purpose = purpose
        self.count = count
        self.showsTips = showsTips
        self.details = details
    }
}
