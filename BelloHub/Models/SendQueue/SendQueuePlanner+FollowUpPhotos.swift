//
//  SendQueuePlanner+FollowUpPhotos.swift
//  BelloHub
//

import Foundation

/// P8 (D248, canvas F14): the follow-up photos she planned after a visit are due on their day, at the kind's time, for
/// the kind's window. Any form link she sends the client from that day on counts as this one sent.
extension SendQueuePlanner {
    static func followUpPhotos(_ input: Input, clients: [UUID: Client]) -> [SendQueueItem] {
        input.photoPlans.compactMap { plan -> SendQueueItem? in
            guard let client = clients[plan.clientID], !client.isArchived else { return nil }
            let due = placed(.followUpPhotos, on: plan.dueDay, input: input)
            var item = SendQueueItem(
                kind: .followUpPhotos, client: client,
                occurrence: MessageOccurrence.followUpPhotos(recordID: plan.recordID), due: due,
                expires: expiry(of: .followUpPhotos, due: due, about: due, calendar: input.calendar),
                countsChatsSince: plan.dueDay
            )
            item.photoFormID = plan.formID
            item.serviceName = plan.serviceName
            return item
        }
    }
}
