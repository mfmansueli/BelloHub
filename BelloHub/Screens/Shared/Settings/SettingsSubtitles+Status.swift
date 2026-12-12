//
//  SettingsSubtitles+Status.swift
//  BelloHub
//

import SwiftUI

// MARK: - Every row's status line (More canvas R11, D323)

extension SettingsSubtitles {
    /// The status line of a row of More or Quick access, in plain words; nothing where there is nothing to say yet.
    /// Appearance and Forms bring their own (a choice of this iPhone, and the answers chip).
    func status(of item: SettingsItem) -> Text? {
        switch item {
        case .bookingPage: bookingPage()
        case .availability: availability
        case .plan: plan
        default: words(of: item).map { Text(spoken: $0, locale: locale) }
        }
    }

    private func words(of item: SettingsItem) -> String? {
        switch item.group {
        case .preferences: preferenceWords(of: item)
        default: clientWords(of: item)
        }
    }

    private func clientWords(of item: SettingsItem) -> String? {
        switch item {
        case .services: services.map { list in
            SettingsStatusText.services(
                count: list.count, withoutPrice: list.filter { $0.isActive && ServiceValue.isMissing($0) }.count,
                locale: locale
            )
        }
        case .recordFields: SettingsStatusText.recordItems(recordItemNames, locale: locale)
        case .tags: SettingsStatusText.tags(profile.tags.count, locale: locale)
        case .importClients: LocalizedStringResource("more.row.import.subtitle").resolved(in: locale)
        case .quickReplies: SettingsStatusText.quickReplies(bookingSetup.quickReplies.count, locale: locale)
        case .sendQueue: notifications.map {
            SettingsStatusText.sendQueue(
                remindersOn: $0.prefs.clientRemindersEnabled, reminderTime: clock($0.prefs.reminderTimeMinutes),
                locale: locale
            )
        }
        default: nil
        }
    }

    private func preferenceWords(of item: SettingsItem) -> String? {
        switch item {
        case .languageRegion: languageRegion
        case .iPhoneCalendar: calendar.map {
            SettingsStatusText.iPhoneCalendar(
                isOn: $0.isConnected, hidesNames: notifications?.hideNamesOnLockScreen ?? true, locale: locale
            )
        }
        case .notifications: SettingsStatusText.notifications(
            quietUntil: notifications?.prefs.quietHours.map { clock($0.untilMinutes) }, locale: locale
        )
        case .privacy: SettingsStatusText.privacy(
            lockOn: lock?.isEnabled ?? false, graceSeconds: lock?.graceSeconds ?? 0, deviceCount: deviceCount,
            locale: locale
        )
        case .help: LocalizedStringResource("more.row.help.subtitle").resolved(in: locale)
        default: nil
        }
    }

    /// Her first profession's things after each visit, in the record's order and the interface language: the words
    /// her records ask for ("Concentration, depth and time, Reaction, …").
    var recordItemNames: [String] {
        guard let current = profile.profile, let profession = current.professions.first else { return [] }
        let catalog = try? ProfessionCatalog.loadBundled(localization: AppLocalization(resolving: locale))
        let names = catalog?.entry(for: profession)?.fields
        return (profile.template?.fields ?? [])
            .filter { $0.profession == profession && $0.place == .visit && $0.isOn }
            .map { field in field.customName ?? names?.first { $0.key == field.key }?.name ?? field.key }
    }

    /// "Português (Brasil) · R$ · 24-hour".
    private var languageRegion: String? {
        guard let current = profile.profile else { return nil }
        let language = AppLocalization(rawValue: current.appLocaleID)?.nativeName ?? current.appLocaleID
        let formatter = NumberFormatter()
        formatter.numberStyle = .currency
        formatter.locale = locale
        formatter.currencyCode = current.currencyCode
        return SettingsStatusText.languageRegion(
            language: language, currencySymbol: formatter.currencySymbol ?? current.currencyCode,
            uses24Hour: current.weekConfig.use24Hour, locale: locale
        )
    }

    /// A time of day in her clock ("18:00", "6:00 PM").
    private func clock(_ minutes: Int) -> String {
        Formatters(locale: locale, timeZone: .current, currencyCode: "EUR")
            .time(minutes: minutes, use24Hour: profile.profile?.weekConfig.use24Hour)
    }
}
