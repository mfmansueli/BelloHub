//
//  IPhoneCalendarAccess.swift
//  BelloHub
//

/// How "Show my appointments" reads on iPhone Calendar (MR-F2, D324), from the iPhone's answer and her switch: on only
/// with both; a refusal turns the row into the way to Settings, because the switch cannot ask a second time. Pure and
/// tested.
enum IPhoneCalendarAccess: Equatable, Sendable {
    case on
    case off
    case deniedInSettings

    init(access: CalendarAccessStatus, enabled: Bool) {
        switch access {
        case .denied: self = .deniedInSettings
        case .full, .writeOnly: self = enabled ? .on : .off
        case .notDetermined: self = .off
        }
    }
}
