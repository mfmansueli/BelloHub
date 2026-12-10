//
//  FollowUpPhotoPlan.swift
//  BelloHub
//

import Foundation

/// "Ask for follow-up photos" planned after a visit (forms plan P8, canvas F14, D248): on `dueDay` the request shows
/// in "To send", and its row opens the client's chat with the link of her photo form (`formID`). Ids and dates only,
/// kept with the queue's decisions in her vault (`SendQueueService`, sealed, never on the server). One per visit.
struct FollowUpPhotoPlan: Codable, Equatable, Sendable {
    /// The visit's record: one plan per visit, so planning again moves the day.
    let recordID: UUID
    let clientID: UUID
    /// Her form with the photo request (`FollowUpPhotoRules.form`).
    let formID: UUID
    var serviceName: String?
    let plannedAt: Date
    /// The start of the day it goes to "To send", in her calendar.
    let dueDay: Date
}
