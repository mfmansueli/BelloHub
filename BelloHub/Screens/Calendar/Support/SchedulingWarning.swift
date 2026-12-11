//
//  SchedulingWarning.swift
//  BelloHub
//

import Foundation

/// One thing she may want to know before she books (or moves) a visit. None of them blocks (client-and-visit decision
/// 9, CV-CX1, D317): her rules shape the times the screen suggests and her page offers, but it is her agenda, so a
/// time over another visit, on a block or outside her hours is hers to book, with a calm line that names the rule.
enum SchedulingWarning: Hashable, Sendable {
    /// Where the "way out" is the time: moving the visit or closing the time would fix it.
    case inThePast
    case overlap(with: UUID)
    /// The time falls on one of her blocks: its private name (nil when she gave none) and its time range.
    case blocked(label: String?, interval: DateInterval)
    case dayOff
    case closedDay
    case outsideHours(OutsideHours)
    case insideBreak(label: String)
    /// Less than her buffer between this visit and the neighbouring one.
    case buffer(minutes: Int, neighbour: UUID)

    // The client and the service: the time can be fine and these still matter.
    case missingPatchTest(hoursBefore: Int)
    case patchTestReaction
    case contraindicated([ContraindicationReport.Match])
    /// The service lists contraindications and the client has no health form to check them against.
    case noHealthForm
    case cancelsOften(cancelled: Int, noShows: Int)

    /// Which edge of her hours the time crosses. `start` is the chosen start; the other date is the edge itself, so the
    /// line can say "19:30 is after your hours (until 19:00)".
    enum OutsideHours: Hashable, Sendable {
        case beforeOpening(start: Date, opensAt: Date)
        case afterClosing(start: Date, closesAt: Date)
        case betweenStretches
    }

    /// The order they are shown in: the time first, then the client's health, then her habits.
    var rank: Int {
        switch self {
        case .inThePast: 0
        case .overlap: 1
        case .blocked: 2
        case .dayOff: 3
        case .closedDay: 4
        case .outsideHours: 5
        case .insideBreak: 6
        case .buffer: 7
        case .contraindicated: 8
        case .noHealthForm: 9
        case .patchTestReaction: 10
        case .missingPatchTest: 11
        case .cancelsOften: 12
        }
    }
}
