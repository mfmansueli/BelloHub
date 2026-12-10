//
//  SavedProgress.swift
//  BelloHub
//

import Foundation

/// What the app itself knows was done after the visit was saved (D163, S1). A step it cannot know has no check. Pure.
struct SavedProgress: Equatable, Sendable {
    /// The client's next appointment, whoever booked it.
    var nextAppointment: Appointment?
    /// The chat was opened with the aftercare. That does not say the message was sent (D14), so the words do not
    /// either.
    var openedAftercare = false
    var savedPost = false
    var setReminder = false
    /// The reaction is written down for this visit.
    var wroteReaction = false
    /// P8: the day the follow-up photos go to "To send", once she planned them.
    var photosDue: Date?

    var done: Set<SavedNextSteps.Step> {
        var done: Set<SavedNextSteps.Step> = []
        if nextAppointment != nil { done.insert(.bookReturn) }
        if openedAftercare { done.insert(.sendAftercare) }
        if savedPost { done.insert(.createPost) }
        if setReminder { done.insert(.remindTomorrow) }
        if wroteReaction { done.insert(.logReaction) }
        if photosDue != nil { done.insert(.followUpPhotos) }
        return done
    }

    /// The first appointment still ahead, other than the visit just saved.
    static func nextAppointment(in appointments: [Appointment], besides visitID: UUID?, now: Date) -> Appointment? {
        appointments
            .filter { $0.id != visitID && $0.status.holdsTime && $0.startsAt > now }
            .min { $0.startsAt < $1.startsAt }
    }

    static func openedAftercare(in logs: [MessageLog], since saved: Date) -> Bool {
        logs.contains { $0.template == BuiltInQuickReply.aftercare.rawValue && $0.openedAt >= saved }
    }
}
