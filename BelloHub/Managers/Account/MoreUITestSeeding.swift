//
//  MoreUITestSeeding.swift
//  BelloHub
//

#if DEBUG
import Foundation

/// UI-test states of track E (master build plan): More, its settings and Quick access. `-uiMore <state>` sets the
/// switches the More canvas boards show, so every board is reachable from a launch (the capture pass and the
/// connected UI classes): `quiet` turns Hold overnight on (22:00 to 08:00) and hides names in the calendar;
/// `remindersOff` turns the client reminders off and shows names; `paused` pauses her booking page until a day 24 days
/// ahead, as the Pause sheet saves it (MR-B5, MR-BB14). Called by `UITestSeeding.seedIfRequested`, so
/// the track fills only this file. DEBUG only.
enum MoreUITestSeeding {
    static let argument = "-uiMore"

    @MainActor
    static func seedIfRequested(
        _ dependencies: AppDependencies, options: LaunchOptions,
        arguments: [String] = ProcessInfo.processInfo.arguments
    ) async {
        guard let index = arguments.firstIndex(of: argument), arguments.indices.contains(index + 1) else { return }
        if arguments[index + 1] == "paused" {
            await pauseBookingPage(dependencies)
            return
        }
        let settings = dependencies.notificationSettings
        var prefs = settings.prefs
        switch arguments[index + 1] {
        case "quiet":
            prefs.quietHours = QuietHoursWindow(fromMinutes: 22 * 60, untilMinutes: 8 * 60)
            settings.setHideNamesOnLockScreen(true)
        case "remindersOff":
            prefs.clientRemindersEnabled = false
            settings.setHideNamesOnLockScreen(false)
        default:
            return
        }
        try? settings.save(prefs)
    }

    /// Her page paused with a return date, through the same rule as the Pause sheet (`BookingPause.pausing`).
    @MainActor
    private static func pauseBookingPage(_ dependencies: AppDependencies) async {
        guard let repository = dependencies.vault.repository, var setup = try? await repository.bookingSetup(),
              let profile = try? await repository.profile() else { return }
        let zone = TimeZone(identifier: profile.timeZoneID) ?? .current
        let now = Date()
        // MR-BB14 draws a page that is live and then paused: her link has to exist for the hero to say "Paused".
        if setup.slug == nil { setup.slug = "maria-silva" }
        setup.page = BookingPause.pausing(
            setup.page, until: now.addingTimeInterval(24 * 24 * 3_600), now: now, timeZone: zone
        )
        try? await repository.save(setup)
    }
}
#endif
