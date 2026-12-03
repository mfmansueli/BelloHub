//
//  DayPeriod+Title.swift
//  BelloHub
//

import SwiftUI

extension DayPeriod {
    /// "Mornings", "Afternoons", "Evenings": when she usually books, in the reader's language.
    var title: LocalizedStringKey { LocalizedStringKey(titleResource.key) }

    /// The same words, to build a longer line from.
    var titleResource: LocalizedStringResource {
        switch self {
        case .morning: "clientProfile.period.morning"
        case .afternoon: "clientProfile.period.afternoon"
        case .evening: "clientProfile.period.evening"
        }
    }
}
