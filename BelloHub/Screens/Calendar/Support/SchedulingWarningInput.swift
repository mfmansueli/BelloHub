//
//  SchedulingWarningInput.swift
//  BelloHub
//

import Foundation

/// What the engine looks at for one visit that is about to be booked or moved.
struct SchedulingWarningInput: Sendable {
    /// The visit's real interval (start and end).
    var interval: DateInterval
    var settings: AvailabilitySettings
    /// Every visit that may be near it. Cancelled visits and no-shows do not hold time and are ignored; the visit
    /// being moved is named in `ignoring`.
    var appointments: [Appointment]
    var blocks: [TimeBlock]
    var service: Service?
    var clientID: UUID?
    /// All of the client's visits, for her habits.
    var clientAppointments: [Appointment] = []
    /// Her latest health form (nil when she has none) and the catalog its answers are read against.
    var form: HealthForm?
    var catalog: HealthFormCatalog?
    var patchTests: [PatchTest] = []
    var ignoring: UUID?
    var now: Date
    /// Her services, for the extra and processing time of the visits around (D56). Empty means plain visits.
    var services: [Service] = []
    /// The visit's own extra and processing time when `service` is not given (a move); else the service's.
    var timing: VisitTiming?
}
