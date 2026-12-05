//
//  SessionPlanRules.swift
//  BelloHub
//

import Foundation

/// The rules of the plan form (4.8): the allowed sizes, whether it can be saved, the plan a draft stores and its
/// ending. Pure.
enum SessionPlanRules {
    /// The sizes of a package (D184), because a booked package becomes a plan she can open and change here.
    static let sessionRange = PackageTerms.sessionsRange
    static let intervalWeekRange = PackageTerms.intervalWeeksRange
    static let maxNameLength = 60
    static let maxNotesLength = 1_000

    /// A plan needs a service or a name of hers (a plan with no service yet, a service since deleted), sizes in range,
    /// and fewer sessions done before than in the plan.
    static func canSave(_ draft: SessionPlanDraft) -> Bool {
        let name = trimmed(draft.name)
        return (draft.serviceID != nil || !name.isEmpty) && name.count <= maxNameLength
            && sessionRange.contains(draft.totalSessions) && intervalWeekRange.contains(draft.intervalWeeks)
            && (0..<draft.totalSessions).contains(draft.sessionsBefore) && trimmed(draft.notes).count <= maxNotesLength
    }

    /// How many sessions she may say were done before: always at least one left to do.
    static func beforeRange(totalSessions: Int) -> ClosedRange<Int> {
        0...max(totalSessions - 1, 0)
    }

    /// The plan to store: `existing` with the draft's values, or a new one that starts at `now`. The service's name is
    /// copied, so a renamed or deleted service never renames the plan.
    static func plan(
        from draft: SessionPlanDraft, clientID: UUID, existing: SessionPlan?, services: [Service], now: Date,
        id: UUID = UUID()
    ) -> SessionPlan {
        var plan = existing ?? SessionPlan(
            id: id, clientID: clientID, name: "", totalSessions: draft.totalSessions,
            intervalWeeks: draft.intervalWeeks, startDate: now, remindToRebook: draft.remindToRebook
        )
        if draft.serviceID != plan.serviceID || plan.serviceName == nil {
            plan.serviceName = services.first { $0.id == draft.serviceID }?.name
        }
        plan.serviceID = draft.serviceID
        plan.name = trimmed(draft.name)
        plan.totalSessions = draft.totalSessions
        plan.intervalWeeks = draft.intervalWeeks
        plan.sessionsBefore = draft.sessionsBefore > 0 ? draft.sessionsBefore : nil
        let notes = trimmed(draft.notes)
        plan.notes = notes.isEmpty ? nil : notes
        plan.remindToRebook = draft.remindToRebook
        return plan
    }

    /// She finished or stopped the plan at `now`.
    static func ended(_ plan: SessionPlan, as ending: SessionPlanEnding, now: Date) -> SessionPlan {
        var ended = plan
        ended.ending = ending
        ended.endedAt = now
        return ended
    }

    /// She took the plan up again: it runs, and its reminder with it.
    static func resumed(_ plan: SessionPlan) -> SessionPlan {
        var running = plan
        running.ending = nil
        running.endedAt = nil
        return running
    }

    private static func trimmed(_ text: String) -> String {
        text.trimmingCharacters(in: .whitespacesAndNewlines)
    }
}
