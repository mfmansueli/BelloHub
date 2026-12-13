//
//  SettingsItem.swift
//  BelloHub
//

import Foundation

/// One row of More's index (More canvas M1–M2b, D322) and, for some, of Quick access on Home (M5): its group, its own
/// icon (none repeated) in its area's color (D158), its title and the screens it opens. More and Quick access both
/// draw their rows from here, so the two always show the same icon and words; their status lines come from
/// `SettingsSubtitles`.
enum SettingsItem: String, CaseIterable, Identifiable, Sendable {
    case bookingPage
    case services
    case availability
    case forms
    case recordFields
    case tags
    case importClients = "import"
    case quickReplies
    case sendQueue
    case plan
    case appearance
    case languageRegion
    case iPhoneCalendar
    case notifications
    case privacy
    case help

    /// More's four groups, in the order she meets them (M1, M2, M2b). Account has no group: the profile card is its
    /// door, and Lock now sits alone at the end.
    enum Group: CaseIterable, Sendable {
        case business
        case clients
        case messages
        case preferences
    }

    var id: String { rawValue }

    var group: Group {
        switch self {
        case .bookingPage, .services, .availability: .business
        case .forms, .recordFields, .tags, .importClients: .clients
        case .quickReplies, .sendQueue: .messages
        case .plan, .appearance, .languageRegion, .iPhoneCalendar, .notifications, .privacy, .help: .preferences
        }
    }

    static func items(in group: Group) -> [SettingsItem] {
        allCases.filter { $0.group == group }
    }

    /// Quick access on Home (M5): the settings that keep the business running, then her preferences.
    static let quickAccessBusiness: [SettingsItem] = [.bookingPage, .services, .availability, .recordFields]
    static let quickAccessPreferences: [SettingsItem] = [.plan, .notifications, .languageRegion]

    var icon: Icon {
        switch self {
        case .bookingPage: .globe
        case .services: .scissors
        case .availability: .clock
        case .forms: .document
        case .recordFields: .note
        case .tags: .tag
        case .importClients: .download
        case .quickReplies: .chat
        case .sendQueue: .send
        case .plan: .star
        case .appearance: .appearance
        case .languageRegion: .language
        case .iPhoneCalendar: .calendar
        case .notifications: .bell
        case .privacy: .shield
        case .help: .help
        }
    }

    var area: IconTile.Area {
        switch self {
        case .bookingPage, .availability, .iPhoneCalendar: .agenda
        case .forms: .forms
        case .recordFields, .tags, .importClients: .clients
        case .quickReplies, .sendQueue: .messages
        case .services, .plan, .appearance, .languageRegion, .notifications, .privacy, .help: .rest
        }
    }

    var title: LocalizedStringResource {
        switch self {
        case .bookingPage: "more.row.bookingPage"
        case .services: "more.row.services"
        case .availability: "more.row.availability"
        case .forms: "more.row.forms"
        case .recordFields: "more.row.recordFields"
        case .tags: "more.row.tags"
        case .importClients: "more.row.import"
        case .quickReplies: "more.row.quickReplies"
        case .sendQueue: "more.row.sendQueue"
        case .plan: "more.row.plan"
        case .appearance: "more.row.appearance"
        case .languageRegion: "account.row.languageRegion"
        case .iPhoneCalendar: "iPhoneCalendar.title"
        case .notifications: "more.row.notifications"
        case .privacy: "more.row.privacy"
        case .help: "more.row.help"
        }
    }

    /// The More screens pushed for this item, in order; nil for Import, a task in a sheet over More.
    var path: [MoreRoute]? {
        switch self {
        case .bookingPage: [.bookingPage]
        case .services: [.services]
        case .availability: [.availability]
        case .forms: [.formTemplates]
        case .recordFields: [.recordTemplate]
        case .tags: [.tags]
        case .importClients: nil
        case .quickReplies: [.quickReplies]
        case .sendQueue: [.sendQueueSettings]
        case .plan: [.plan]
        case .appearance: [.appearance]
        case .languageRegion: [.languageRegion]
        case .iPhoneCalendar: [.iPhoneCalendar]
        case .notifications: [.notifications]
        case .privacy: [.privacy]
        case .help: [.help]
        }
    }

    /// "more.servicesRow": the accessibility identifier of its row on More.
    var moreIdentifier: String { "more.\(rawValue)Row" }

    /// "home.quickAccess.services": the accessibility identifier of its row in Quick access.
    var quickAccessIdentifier: String { "home.quickAccess.\(rawValue)" }
}
