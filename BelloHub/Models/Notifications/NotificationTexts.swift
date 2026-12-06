//
//  NotificationTexts.swift
//  BelloHub
//

import Foundation

/// The words of the local notifications, in the language of the app. **Generic on purpose**: the only values a text can
/// carry are counts, so no client name and no service name can reach a lock screen, however the planner is called
/// (docs/06-PRIVACY-SECURITY.md section 8; a test proves it for all fourteen localizations).
struct NotificationTexts: Sendable {
    let nextVisitTitle: String
    let nextVisitBody: String
    let birthdayTitle: String
    let birthdayBody: String
    let dailySummaryTitle: String
    /// "You have 3 visits today": the count of visits is the only value.
    let dailySummaryBody: @Sendable (Int) -> String
    let remindersReadyTitle: String
    /// "3 reminders are ready to send".
    let remindersReadyBody: @Sendable (Int) -> String
    let recordsToWriteTitle: String
    /// "2 visits are waiting for their record".
    let recordsToWriteBody: @Sendable (Int) -> String
    /// JOURNEY-04: the evening nudge when the day still has visits to close.
    let closeDayTitle: String
    /// "3 visits to close or register": visits still open and records owed, one count.
    let closeDayBody: @Sendable (Int) -> String
    let checkInTitle: String
    let checkInBody: String
    let followUpsDueTitle: String
    /// "2 clients are due to come back".
    let followUpsDueBody: @Sendable (Int) -> String
    /// D176: "5 messages to send", under the app's name only (no title).
    var messagesToSendBody: @Sendable (Int) -> String = { "\($0)" }
    /// D188 H2.6: a patch test saved with "See later" is ready to read. No name, no product.
    var patchTestTitle = ""
    var patchTestBody = ""

    static func localized(in locale: Locale) -> NotificationTexts {
        var texts = NotificationTexts(
            nextVisitTitle: LocalizedStringResource(
                "notification.nextVisit.title", defaultValue: "Your next visit is about to start"
            ).resolved(in: locale),
            nextVisitBody: LocalizedStringResource(
                "notification.nextVisit.body", defaultValue: "Open Bello Hub to see what to prepare."
            ).resolved(in: locale),
            birthdayTitle: LocalizedStringResource(
                "notification.birthday.title", defaultValue: "Birthdays tomorrow"
            ).resolved(in: locale),
            birthdayBody: LocalizedStringResource(
                "notification.birthday.body", defaultValue: "Open Bello Hub to see who, and send your wishes."
            ).resolved(in: locale),
            dailySummaryTitle: LocalizedStringResource(
                "notification.dailySummary.title", defaultValue: "Your day"
            ).resolved(in: locale),
            dailySummaryBody: { count in
                LocalizedStringResource(
                    "notification.dailySummary.body", defaultValue: "You have \(count) visits today."
                ).resolved(in: locale)
            },
            remindersReadyTitle: LocalizedStringResource(
                "notification.remindersReady.title", defaultValue: "Reminders ready"
            ).resolved(in: locale),
            remindersReadyBody: { count in
                LocalizedStringResource(
                    "notification.remindersReady.body", defaultValue: "\(count) reminders are ready to send."
                ).resolved(in: locale)
            },
            recordsToWriteTitle: LocalizedStringResource(
                "notification.recordsToWrite.title", defaultValue: "Records to finish"
            ).resolved(in: locale),
            recordsToWriteBody: { count in
                LocalizedStringResource(
                    "notification.recordsToWrite.body", defaultValue: "\(count) visits are waiting for their record."
                ).resolved(in: locale)
            },
            closeDayTitle: closeDayTitle(in: locale),
            closeDayBody: { closeDayBody($0, in: locale) },
            checkInTitle: checkInTitle(in: locale),
            checkInBody: checkInBody(in: locale),
            followUpsDueTitle: followUpsDueTitle(in: locale),
            followUpsDueBody: { followUpsDueBody($0, in: locale) },
            messagesToSendBody: { messagesToSendBody($0, in: locale) }
        )
        texts.patchTestTitle = patchTestTitle(in: locale)
        texts.patchTestBody = patchTestBody(in: locale)
        return texts
    }

    private static func patchTestTitle(in locale: Locale) -> String {
        LocalizedStringResource("notification.patchTest.title", defaultValue: "Patch test ready to check")
            .resolved(in: locale)
    }

    private static func patchTestBody(in locale: Locale) -> String {
        LocalizedStringResource(
            "notification.patchTest.body", defaultValue: "Open Bello Hub to note what you saw."
        ).resolved(in: locale)
    }

    // The check-in reminder she asked for ("Remind me tomorrow" after a reaction): its own helpers keep
    // `localized(in:)` within the function length limit.
    private static func followUpsDueTitle(in locale: Locale) -> String {
        LocalizedStringResource("notification.followUpsDue.title", defaultValue: "Follow-ups due").resolved(in: locale)
    }

    private static func followUpsDueBody(_ count: Int, in locale: Locale) -> String {
        LocalizedStringResource(
            "notification.followUpsDue.body", defaultValue: "\(count) clients are due to come back."
        ).resolved(in: locale)
    }

    private static func checkInTitle(in locale: Locale) -> String {
        LocalizedStringResource("notification.checkIn.title", defaultValue: "Time to check in").resolved(in: locale)
    }

    // JOURNEY-04: the evening nudge when the day still has visits nobody closed.
    private static func closeDayTitle(in locale: Locale) -> String {
        LocalizedStringResource("notification.closeDay.title", defaultValue: "Close your day").resolved(in: locale)
    }

    private static func closeDayBody(_ count: Int, in locale: Locale) -> String {
        LocalizedStringResource(
            "notification.closeDay.body", defaultValue: "\(count) visits to close or register."
        ).resolved(in: locale)
    }

    /// D176: a count only, in the language's plural forms.
    private static func messagesToSendBody(_ count: Int, in locale: Locale) -> String {
        LocalizedStringResource("notification.messagesToSend.body", defaultValue: "\(count) messages to send")
            .resolved(in: locale)
    }

    private static func checkInBody(in locale: Locale) -> String {
        LocalizedStringResource(
            "notification.checkIn.body", defaultValue: "You asked for a reminder to check on a client after a visit."
        ).resolved(in: locale)
    }
}
