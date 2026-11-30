//
//  SchedulingNotice.swift
//  BelloHub
//

/// One quiet line under the time of New appointment or Reschedule (D125): a warning that only informs, or "Some checks
/// are missing" when the client's health form or visits could not be read.
enum SchedulingNotice: Hashable, Identifiable, Sendable {
    case warning(SchedulingWarning)
    case incomplete

    var id: Self { self }
}
