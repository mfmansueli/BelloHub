//
//  SettingsSubtitles.swift
//  BelloHub
//

import SwiftUI

/// The live lines under the rows that open her settings ("Taking bookings", "Tue to Sat · 09:00 – 19:00", "Your plan
/// is on", "Esthetician · Brazil"). More and the quick access sheet on Home both read them here, so the two always say
/// the same thing.
@MainActor
struct SettingsSubtitles {
    let profile: ProfileService
    let bookingSetup: BookingSetupService
    let publishing: PublishingService
    let subscription: SubscriptionService?
    let locale: Locale
    /// Her free registrations (D42), for the count under the plan row without a plan (SET-07); nil where unread.
    var registrations: RegistrationUsage?

    /// "Bello Hub Pro", or without a plan how many free registrations she used ("4 of 10 free registrations used"),
    /// "No plan yet" until that is known and while none is used (a new account: "0 of 10 used" would read as a
    /// warning on a row she passes every day; Plan itself shows the full allowance); nothing until the store answered.
    var plan: Text? {
        guard let state = subscription?.state else { return nil }
        switch state {
        case .unknown: return nil
        case .none, .revoked:
            guard let usage = registrations, usage.isKnown, usage.used > 0, !usage.isUnlimited else {
                return Text("more.row.plan.none")
            }
            return Text(RegistrationLimitNote.counter(usage).localized(in: locale))
        case .active, .inGracePeriod: return Text("more.row.plan.active")
        case .paymentIssue: return Text("more.row.plan.paymentIssue")
        }
    }

    /// "Not online yet" until her page is published, then "Taking bookings", "Paused" or "Paused until Oct 20"; nothing
    /// until the settings are read, or while her page is read from the server at start (D204).
    func bookingPage(now: Date = Date()) -> Text? {
        guard bookingSetup.hasLoaded else { return nil }
        let zone = timeZone
        let formatters = Formatters(locale: locale, timeZone: zone, currencyCode: "EUR")
        let summary = BookingSetupSummary.page(
            bookingSetup.setup.page, now: now, timeZone: zone, formatters: formatters
        )
        let subtitle = PublishStatusText.rowSubtitle(
            publishing.state, confirming: publishing.isConfirmingPage, pageSummary: summary
        )
        return subtitle.map { Text($0.localized(in: locale)) }
    }

    /// "Tue to Sat · 09:00 – 19:00"; nothing until the settings are read.
    var availability: Text? {
        guard bookingSetup.hasLoaded else { return nil }
        let formatters = Formatters(locale: locale, timeZone: bookingSetup.availability.timeZone, currencyCode: "EUR")
        let firstWeekday = profile.profile?.weekConfig.firstWeekday ?? Calendar.current.firstWeekday
        return Text(
            spoken: AvailabilityText(formatters: formatters, firstWeekday: firstWeekday)
                .weekSummary(of: bookingSetup.availability),
            locale: locale
        )
    }

    /// Her public name, as on her booking page.
    var name: String {
        profile.profile?.publicName ?? ""
    }

    /// "Esthetician · Brazil": her first profession and her region, in the language of the app.
    var headline: String {
        guard let current = profile.profile else { return "" }
        let region = locale.localizedString(forRegionCode: current.regionCode)
        // The profession's name is interface text: the interface language, not the business one.
        let localization = AppLocalization(resolving: locale)
        let profession = (try? ProfessionCatalog.loadBundled(localization: localization))
            .flatMap { catalog in current.professions.first.flatMap { catalog.entry(for: $0)?.name } }
        return [profession, region].compactMap { $0 }.joined(separator: " · ")
    }

    private var timeZone: TimeZone {
        profile.profile.flatMap { TimeZone(identifier: $0.timeZoneID) } ?? .current
    }
}
