//
//  MoreRoute.swift
//  BelloHub
//

/// Where the More tab can go, as a typed route on its `NavigationStack` (docs/04-ARCHITECTURE.md section 5). The tab
/// owns the stack and the `navigationDestination`; each case is one screen, and any screen inside the stack can push
/// another with `NavigationLink(value:)`. The `section` groups the cases so the tab's destination switch stays small.
enum MoreRoute: Hashable, Sendable {
    /// 6.1 Services (6.2 ServiceEdit and 6.3 AddOns open from it).
    case services
    /// 6.4 Products.
    case products
    /// 6.7 BookingSettings (6.8 ShareLink, 6.15 NoShowPolicy and 6.16 CancelPolicy open from it).
    case bookingPage
    /// 6.8 Share your link on its own, for doors outside the booking page (Integrations' Instagram bio link, SET-19).
    case shareLink
    /// 6.5 Availability.
    case availability
    /// 6.10 Credentials.
    case credentials
    /// 6.11 Team (a static "later" screen, D5).
    case team
    /// 6.9 QuickReplies.
    case quickReplies
    /// "Messages to send" (D176): the send queue's kinds, times and notice.
    case sendQueueSettings
    /// 6.12 Tags.
    case tags
    /// 6.13 RecordTemplate.
    case recordTemplate
    /// 6.14 FormTemplates.
    case formTemplates
    /// "Respostas salvas" (D130; it was Personalization): every list of answers she reuses, one per field.
    case personalization
    /// One list of "Respostas salvas", to add, rename, reorder, archive and delete its answers.
    case savedAnswerList(SavedAnswerList)
    /// 7.1 Account (7.2 LanguageRegion opens from it).
    case account
    /// 7.2 LanguageRegion.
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
    /// 7.6 Integrations.
    case integrations
    /// 7.7 Privacy (7.8 ExportAll and 7.9 RecoveryKey open from it).
    case privacy
    /// 7.8 ExportAll.
    case exportAll
    /// 7.9 RecoveryKey.
    case recoveryKey
    /// 7.10 Help.
    case help

    enum Section: Hashable, Sendable {
        case business
        case clients
        case messages
        case preferences
        case account
    }

    var section: Section {
        switch self {
        case .services, .products, .bookingPage, .shareLink, .availability, .credentials, .team: .business
        case .tags, .recordTemplate, .formTemplates, .personalization, .savedAnswerList: .clients
        case .quickReplies, .sendQueueSettings: .messages
        case .plan, .appearance, .notifications, .aiSettings, .integrations, .privacy, .exportAll, .recoveryKey, .help:
            .preferences
        case .account, .languageRegion, .profession: .account
        }
    }
}
