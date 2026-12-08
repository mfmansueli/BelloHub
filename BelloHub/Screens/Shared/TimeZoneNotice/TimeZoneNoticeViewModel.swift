//
//  TimeZoneNoticeViewModel.swift
//  BelloHub
//

import Foundation
import Observation

/// State and actions of the time-zone notice on Home and Calendar (tz-mismatch-notice). The rule is
/// `TimeZoneMismatch`'s; this class reads the zones from the Services, and changes the business zone only when she
/// taps "Use my iPhone's time zone".
@MainActor
@Observable
final class TimeZoneNoticeViewModel {
    private(set) var isSaving = false
    private(set) var errorMessage: String?

    private let notice: TimeZoneNoticeService
    private let profile: ProfileService
    private let bookingSetup: BookingSetupService
    /// The app's toast (TS-04); nil in tests that do not read it.
    private let toasts: ToastService?

    init(
        notice: TimeZoneNoticeService, profile: ProfileService, bookingSetup: BookingSetupService,
        toasts: ToastService? = nil
    ) {
        self.toasts = toasts
        self.notice = notice
        self.profile = profile
        self.bookingSetup = bookingSetup
    }

    // MARK: - Reading

    /// The notice to show at `now`, or nil: no profile yet (she is still setting up), the zones show the same hour, or
    /// she kept this pair.
    func mismatch(now: Date) -> TimeZoneMismatch? {
        notice.mismatch(businessZoneID: profile.profile?.timeZoneID, now: now)
    }

    /// Whether to add that the region and the currency stay as they are (the iPhone is in another preset's country).
    func showsRegionNote(for mismatch: TimeZoneMismatch) -> Bool {
        guard let stored = profile.profile else { return false }
        return TimeZoneMismatch.isInAnotherRegion(
            phoneZoneID: mismatch.pair.phoneZoneID, businessRegionCode: stored.regionCode, regions: notice.regions
        )
    }

    /// What the iPhone choice does: save the iPhone's zone, or open Language and region at the time zone row when that
    /// zone is not one of her business country's (`TimeZoneNoticePhoneAction`, D215).
    func phoneAction(for mismatch: TimeZoneMismatch) -> TimeZoneNoticePhoneAction {
        TimeZoneNoticePhoneAction.action(
            phoneZoneID: mismatch.pair.phoneZoneID, businessRegionCode: profile.profile?.regionCode,
            regions: notice.regions
        )
    }

    // MARK: - Actions

    /// "Keep it": hides the notice until one of the two zones changes.
    func keep(_ mismatch: TimeZoneMismatch) {
        errorMessage = nil
        notice.keep(mismatch.pair)
    }

    func usePhoneZone(_ mismatch: TimeZoneMismatch) {
        Task { await usePhoneZoneAsync(mismatch) }
    }

    /// Makes the iPhone's zone the business zone. Her hours are wall-clock hours ("09:00 to 18:00") and her days off
    /// are dates: they keep that meaning in the new zone, which is what she means when she works where she is. The
    /// profile write is a vault change, so a page that is online publishes again by itself (`PublishingService`), with
    /// the new zone on both the profile and the availability payloads.
    func usePhoneZoneAsync(_ mismatch: TimeZoneMismatch) async {
        guard !isSaving, var updated = profile.profile, updated.timeZoneID == mismatch.pair.businessZoneID,
              let zone = TimeZone(identifier: mismatch.pair.phoneZoneID) else { return }
        isSaving = true
        errorMessage = nil
        defer { isSaving = false }
        updated.timeZoneID = zone.identifier
        do {
            try await profile.saveProfile(updated)
        } catch {
            errorMessage = String(interface: LocalizedStringResource(
                "timeZoneNotice.error", defaultValue: "We could not change the time zone. Try again."
            ))
            return
        }
        await bookingSetup.alignAvailability(to: zone)
        // I32: the notice goes away, so a toast says what changed. The hours' alignment is best effort and changes
        // nothing she sees when it fails (`BookingSetupService.alignAvailability`), so it has no failure toast.
        toasts?.show(String(interface: LocalizedStringResource(
            "toast.timeZone.changed", defaultValue: "Time zone changed"
        )))
    }
}
