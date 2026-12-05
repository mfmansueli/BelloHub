//
//  BookingActivity+Words.swift
//  BelloHub
//

import Foundation

extension BookingActivity.Item {
    /// What the client did: "Ana rescheduled". The row's title, and its stop of the rotor.
    var title: LocalizedStringResource {
        let who = BidiIsolate.wrap(clientName)
        switch kind {
        case .booked where atNoShowLimit:
            return LocalizedStringResource(
                "alerts.activity.bookedAtLimit", defaultValue: "\(who) booked online after reaching your no-show limit"
            )
        case .booked: return LocalizedStringResource("alerts.activity.booked", defaultValue: "\(who) booked online")
        case .cancelled:
            return LocalizedStringResource("alerts.activity.cancelled", defaultValue: "\(who) canceled")
        case .moved: return LocalizedStringResource("alerts.activity.moved", defaultValue: "\(who) rescheduled")
        case .confirmed:
            return LocalizedStringResource("alerts.activity.confirmed", defaultValue: "\(who) confirmed")
        case .late: return LocalizedStringResource("alerts.activity.late", defaultValue: "\(who) is running late")
        }
    }
}
