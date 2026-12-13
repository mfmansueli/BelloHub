//
//  MoreRoute.swift
//  BelloHub
//

/// Where the More tab can go, as a typed route on its `NavigationStack` (docs/04-ARCHITECTURE.md section 5). The tab
/// owns the stack and the `navigationDestination`; each case is one screen, and any screen inside the stack can push
/// another with `NavigationLink(value:)`. The `section` groups the cases so the tab's destination switch stays small.
/// Every case has a door (More canvas M1–M2b, D322): Products, Training, Saved options and Integrations left with their
/// rows, and Share your link opens from the Booking page's "More ways to share" only.
enum MoreRoute: Hashable, Sendable {
    /// 6.1 Services (6.2 ServiceEdit and 6.3 AddOns open from it).
    case services
    /// 6.7 BookingSettings (Share your link, Training and Cancellations and no-shows open from it).
    case bookingPage
    /// 6.5 Availability.
    case availability
    /// 6.11 Team (a static "later" screen, D5).
    case team
    /// 6.9 QuickReplies.
    case quickReplies
    /// "Messages to send" (D176): the send queue's kinds, times and notice.
    case sendQueueSettings
    /// 6.12 Tags.
    case tags
    /// 6.13 RecordTemplate: What to record.
    case recordTemplate
    /// 6.14 FormTemplates.
    case formTemplates
    /// 7.1 Account, opened by the profile card.
    case account
    /// 7.2 LanguageRegion, a row of Preferences (MR-A3).
    case languageRegion
    /// 7.1b Account, Profession (D115).
    case profession
    /// 7.3 Plan.
    case plan
    /// Appearance (D174): the mist or the plain page, light or dark.
    case appearance
    /// 7.4 NotificationSettings.
    case notifications
    /// 7.5 AISettings.
    case aiSettings
    /// iPhone Calendar (MR-F2, D324): show her appointments and hide names, where Integrations was.
    case iPhoneCalendar
    /// 7.7 Privacy (7.8 ExportAll opens from it).
    case privacy
    /// 7.8 ExportAll.
    case exportAll
    /// K16: her devices (multi-device step 6), from Privacy and security.
    case devices
    /// K17: one of her devices.
    case device(AccountDevice)
    /// 7.10 Help.
    case help

    enum Section: Hashable, Sendable {
        case business
        case clients
        case messages
        case preferences
        case account
        /// K16, K17: her devices, under Privacy and security.
        case devices
    }

    var section: Section {
        switch self {
        case .services, .bookingPage, .availability, .team: .business
        case .tags, .recordTemplate, .formTemplates: .clients
        case .quickReplies, .sendQueueSettings: .messages
        case .plan, .appearance, .languageRegion, .notifications, .aiSettings, .iPhoneCalendar, .privacy, .exportAll,
             .help:
            .preferences
        case .account, .profession: .account
        case .devices, .device: .devices
        }
    }
}
