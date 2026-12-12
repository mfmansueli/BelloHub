//
//  CoverNoticeOrder.swift
//  BelloHub
//

import Foundation

/// The notices under a client's cover, two at most (D161, CV-R7, decision 10): her allergies first, then one more, and
/// the rest wait their turn. The health form's next step (A30) comes before what is new to see, which comes before a
/// photo the client sent (CV-TP2: right after she saved the client, the form is the one step). Pure.
enum CoverNoticeOrder {
    /// The one notice beside the allergies.
    enum Second: Equatable, Sendable {
        case healthForm
        case news
        case photo
    }

    static func second(showsHealthForm: Bool, hasNews: Bool, hasPhotoOffer: Bool) -> Second? {
        if showsHealthForm { return .healthForm }
        if hasNews { return .news }
        if hasPhotoOffer { return .photo }
        return nil
    }
}
