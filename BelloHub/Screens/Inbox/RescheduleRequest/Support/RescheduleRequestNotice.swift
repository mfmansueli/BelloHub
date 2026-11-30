//
//  RescheduleRequestNotice.swift
//  BelloHub
//

/// One notice of a reschedule request (2.11, D125): the answer that failed, the asked time taken, the request closed
/// by a change to the visit, a request that came after her free-change window, or what became of it.
enum RescheduleRequestNotice: Hashable, Identifiable, Sendable {
    case error
    case slotTaken
    case closed
    case late
    case outcome

    var id: Self { self }
}
