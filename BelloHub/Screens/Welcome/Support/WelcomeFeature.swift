//
//  WelcomeFeature.swift
//  BelloHub
//

import SwiftUI

/// What Welcome says Bello Hub does, one row each, in the owner's order (WELCOME-1, D114): the record that remembers
/// each client, the visits followed over time, the day's calendar, and clients booking themselves from her link. The
/// headline names the calendar and the record; the rows say what each gives her.
enum WelcomeFeature: String, CaseIterable, Identifiable {
    case memory
    case visits
    case day
    case link

    var id: String { rawValue }

    /// One outline symbol style for the four rows, in the app's rose tile.
    var icon: Icon {
        switch self {
        case .memory: .record
        case .visits: .history
        case .day: .calendar
        case .link: .link
        }
    }

    var title: LocalizedStringKey {
        switch self {
        case .memory: "onb.welcome.feature.memory.title"
        case .visits: "onb.welcome.feature.visits.title"
        case .day: "onb.welcome.feature.day.title"
        case .link: "onb.welcome.feature.link.title"
        }
    }

    var line: LocalizedStringKey {
        switch self {
        case .memory: "onb.welcome.feature.memory.line"
        case .visits: "onb.welcome.feature.visits.line"
        case .day: "onb.welcome.feature.day.line"
        case .link: "onb.welcome.feature.link.line"
        }
    }
}
