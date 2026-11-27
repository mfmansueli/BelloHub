//
//  OutboundAction+SignOut.swift
//  BelloHub
//

import Foundation

extension OutboundAction.Kind {
    /// Whether this is something she did (an answer, a visit closed, a deletion she asked for) rather than the device's
    /// own bookkeeping (its push token, the registration count the app reserves for her). Only her changes are counted
    /// in the sign-out dialog's "not sent yet" line (toasts.md E16): a token she never saw would be a false alarm.
    var isHerChange: Bool {
        switch self {
        case .registerDevice, .unregisterDevice, .reserveRegistrations: false
        default: true
        }
    }
}
