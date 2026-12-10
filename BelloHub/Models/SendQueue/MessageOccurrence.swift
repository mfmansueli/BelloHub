//
//  MessageOccurrence.swift
//  BelloHub
//

import Foundation

/// The one name of each message she may send a client (D216): a reminder of one visit, a check-in after it, a return
/// due after one last visit... The send queue (Alerts, one by one) and the follow-up list (Home, "Reach out") name the
/// same message the same way, so one decision of hers settles it everywhere.
enum MessageOccurrence {
    static func reminder(visitID: UUID, startsAt: Date) -> String {
        "reminder:\(visitID.uuidString):\(Int(startsAt.timeIntervalSince1970))"
    }

    /// "How did it go?" the day after a visit (the follow-up list's check-in after a visit too).
    static func checkIn(visitID: UUID) -> String {
        "howDidItGo:\(visitID.uuidString)"
    }

    static func aftercare(visitID: UUID) -> String {
        "aftercare:\(visitID.uuidString)"
    }

    /// A no-show or a cancellation: offer another day.
    static func rebook(_ kind: SendQueueKind, visitID: UUID) -> String {
        "\(kind.rawValue):\(visitID.uuidString)"
    }

    static func returnDue(clientID: UUID, lastVisit: Date) -> String {
        "returnDue:\(clientID.uuidString):\(Int(lastVisit.timeIntervalSince1970))"
    }

    static func planSession(planID: UUID, session: Int) -> String {
        "planSession:\(planID.uuidString):\(session)"
    }

    static func notBack(clientID: UUID, lastVisit: Date) -> String {
        "notBack:\(clientID.uuidString):\(Int(lastVisit.timeIntervalSince1970))"
    }

    static func reaction(noteID: UUID) -> String {
        "reaction:\(noteID.uuidString)"
    }

    /// P6: the one reminder of one form link that waits for its answer.
    static func formReminder(linkID: UUID) -> String {
        "formReminder:\(linkID.uuidString)"
    }

    /// P8: the follow-up photos planned after one visit.
    static func followUpPhotos(recordID: UUID) -> String {
        "followUpPhotos:\(recordID.uuidString)"
    }

    static func birthday(clientID: UUID, year: Int) -> String {
        "birthday:\(clientID.uuidString):\(year)"
    }
}
