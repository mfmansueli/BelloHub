//
//  SettingsStatusText.swift
//  BelloHub
//

import Foundation

/// The status line of each More row in plain words (More canvas R11, D323): "12 services · 2 with no price", "On ·
/// reminder the day before at 18:00", "Locks after 5 min". Compound lines are joined with " · " here, each part its
/// own string so a plural varies one count. Pure: the values come in, the words go out; `SettingsSubtitles` reads the
/// services and hands them over.
enum SettingsStatusText {
    static let separator = " · "

    /// "12 services · 2 with no price"; the second part only when some active service has no price.
    static func services(count: Int, withoutPrice: Int, locale: Locale) -> String {
        var parts = [LocalizedStringResource("serviceCategories.count", defaultValue: "\(count) services")
            .resolved(in: locale)]
        if withoutPrice > 0 {
            parts.append(
                LocalizedStringResource("more.row.services.noPrice", defaultValue: "\(withoutPrice) with no price")
                    .resolved(in: locale)
            )
        }
        return parts.joined(separator: separator)
    }

    /// "Allergies, reaction, aftercare and more": her first three things; just the list when there are three or fewer.
    static func recordItems(_ names: [String], locale: Locale) -> String? {
        guard !names.isEmpty else { return nil }
        guard names.count > 3 else { return list(names, locale: locale) }
        let joined = firstItems(names, locale: locale)
        return LocalizedStringResource("more.row.recordFields.more", defaultValue: "\(joined) and more")
            .resolved(in: locale)
    }

    /// "Allergies, reaction, aftercare": the first three things her records ask for, joined with the language's comma.
    /// The same words on More and on the profession step of the setup (MR-O11), so one owner.
    static func firstItems(_ names: [String], locale: Locale) -> String {
        names.prefix(3).joined(separator: listSeparator(locale))
    }

    /// "On · reminder the day before at 18:00", or "Off".
    static func sendQueue(remindersOn: Bool, reminderTime: String, locale: Locale) -> String {
        guard remindersOn else {
            return LocalizedStringResource("more.row.sendQueue.off", defaultValue: "Off").resolved(in: locale)
        }
        return LocalizedStringResource(
            "more.row.sendQueue.on", defaultValue: "On · reminder the day before at \(reminderTime)"
        ).resolved(in: locale)
    }

    /// "On · names hidden", "On", or "Off".
    static func iPhoneCalendar(isOn: Bool, hidesNames: Bool, locale: Locale) -> String {
        guard isOn else { return LocalizedStringResource("recordField.status.off").resolved(in: locale) }
        guard hidesNames else { return LocalizedStringResource("bookingSettings.suggestion.on").resolved(in: locale) }
        return LocalizedStringResource("more.row.calendar.namesHidden", defaultValue: "On · names hidden")
            .resolved(in: locale)
    }

    /// "On · quiet at night until 08:00" while Hold overnight is on; nothing otherwise (every switch has its own line).
    static func notifications(quietUntil: String?, locale: Locale) -> String? {
        quietUntil.map {
            LocalizedStringResource("more.row.notifications.quiet", defaultValue: "On · quiet at night until \($0)")
                .resolved(in: locale)
        }
    }

    /// "Locks after 5 min · 3 devices": the lock while it is on with a wait of a minute or more, and her devices once
    /// the list was read (K15).
    static func privacy(lockOn: Bool, graceSeconds: Int, deviceCount: Int? = nil, locale: Locale) -> String? {
        var parts: [String] = []
        if lockOn, graceSeconds >= 60 {
            let minutes = graceSeconds / 60
            parts.append(
                LocalizedStringResource("more.row.privacy.locksAfter", defaultValue: "Locks after \(minutes) min")
                    .resolved(in: locale)
            )
        }
        if let deviceCount, deviceCount > 0 {
            parts.append(LocalizedStringResource("more.row.privacy.devices", defaultValue: "\(deviceCount) devices")
                .resolved(in: locale))
        }
        return parts.isEmpty ? nil : parts.joined(separator: separator)
    }

    /// "Português (Brasil) · R$ · 24-hour".
    static func languageRegion(language: String, currencySymbol: String, uses24Hour: Bool, locale: Locale) -> String {
        let key = uses24Hour ? "languageRegion.clock.24" : "languageRegion.clock.12"
        let clock = LocalizedStringResource(String.LocalizationValue(key)).resolved(in: locale)
        return [language, currencySymbol, clock].filter { !$0.isEmpty }.joined(separator: separator)
    }

    /// "5 tags"; nothing before she has one.
    static func tags(_ count: Int, locale: Locale) -> String? {
        guard count > 0 else { return nil }
        return LocalizedStringResource("more.row.tags.count", defaultValue: "\(count) tags").resolved(in: locale)
    }

    /// "9 ready replies".
    static func quickReplies(_ count: Int, locale: Locale) -> String? {
        guard count > 0 else { return nil }
        return LocalizedStringResource("more.row.quickReplies.count", defaultValue: "\(count) ready replies")
            .resolved(in: locale)
    }

    // MARK: - Lists

    private static func list(_ names: [String], locale: Locale) -> String {
        let formatter = ListFormatter()
        formatter.locale = locale
        return formatter.string(from: names) ?? names.joined(separator: listSeparator(locale))
    }

    /// The comma of the language: Arabic writes "،".
    private static func listSeparator(_ locale: Locale) -> String {
        locale.language.languageCode?.identifier == "ar" ? "، " : ", "
    }
}
