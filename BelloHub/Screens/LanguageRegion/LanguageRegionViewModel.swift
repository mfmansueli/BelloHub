//
//  LanguageRegionViewModel.swift
//  BelloHub
//

import Foundation
import Observation

/// State and actions of Language and region (7.2): a draft of the business region, language, currency, week start,
/// clock and page languages, the previews that follow every tap, and Save. The rules live in `LanguageRegionRules`
/// and the previews in `LocalePreview`; the ViewModel only holds the draft and talks to the Services.
@MainActor
@Observable
final class LanguageRegionViewModel {
    private(set) var draft: LanguageRegionDraft
    private(set) var isSaving = false
    private(set) var saved = false
    private(set) var errorMessage: String?

    let regions: RegionCatalog
    let professionalName: String
    private let businessName: String
    /// The iPhone's zone: the suggestion when she picks a country that uses it (never offered outside her country).
    let phoneZoneID: String

    private let profile: ProfileService
    private let bookingSetup: BookingSetupService
    private let toasts: ToastService?
    private let phones: any PhoneParsing
    private let now: @Sendable () -> Date

    init(
        profile: ProfileService, bookingSetup: BookingSetupService, regions: RegionCatalog,
        phoneZoneID: String = TimeZone.current.identifier, toasts: ToastService? = nil,
        phones: any PhoneParsing = JSPhoneEngine.shared, now: @escaping @Sendable () -> Date = { Date() }
    ) {
        self.phoneZoneID = phoneZoneID
        self.profile = profile
        self.bookingSetup = bookingSetup
        self.toasts = toasts
        self.phones = phones
        self.regions = regions
        self.now = now
        let stored = profile.profile
        draft = stored.map(LanguageRegionDraft.init) ?? LanguageRegionDraft(
            regionCode: "BR", localization: .en, currencyCode: "BRL", bookingLocaleIDs: ["en"],
            timeZoneID: phoneZoneID
        )
        professionalName = stored?.firstName ?? ""
        businessName = stored?.publicName ?? ""
    }

    // MARK: - Reading

    var presets: [RegionPreset] { regions.presetsForPicker }

    var selectedPreset: RegionPreset? { regions.preset(for: draft.regionCode) }

    var weekConfig: WeekConfig { LanguageRegionRules.effectiveWeekConfig(draft) }

    /// The business time zone as the draft has it (the previews read the clock in it).
    var timeZone: TimeZone { TimeZone(identifier: draft.timeZoneID) ?? .current }

    var timeZoneOptions: [String] {
        BusinessTimeZones.options(current: draft.timeZoneID, preset: selectedPreset)
    }

    /// Something changed since it was saved: Back asks before it drops the changes (SET-22).
    var hasUnsavedChanges: Bool {
        guard let stored = profile.profile else { return false }
        return LanguageRegionRules.hasChanges(draft, profile: stored)
    }

    var currencyOptions: [String] {
        LanguageRegionRules.currencyOptions(current: draft.currencyCode, presets: presets)
    }

    var preview: LocalePreview {
        LocalePreview.make(
            draft: draft, preset: selectedPreset,
            names: LocalePreview.Names(first: professionalName, business: businessName), timeZone: timeZone, now: now(),
            samplePhone: samplePhone, policy: bookingSetup.hasLoaded
                ? (bookingSetup.setup.cancellation, bookingSetup.setup.noShow) : nil
        )
    }

    /// The country's own example number, as people elsewhere write it.
    private var samplePhone: String? {
        phones.example(country: draft.regionCode, line: .mobile).flatMap {
            try? phones.parse($0, country: draft.regionCode, purpose: .client).get().international
        }
    }

    var canSave: Bool {
        guard let stored = profile.profile else { return false }
        return !isSaving && LanguageRegionRules.hasChanges(draft, profile: stored)
    }

    func isOnPage(_ localization: AppLocalization) -> Bool {
        draft.bookingLocaleIDs.contains(localization.rawValue)
    }

    // MARK: - Editing

    func choose(_ preset: RegionPreset) {
        draft = LanguageRegionRules.choosing(preset, in: draft, phoneZoneID: phoneZoneID)
    }

    func setTimeZone(_ identifier: String) {
        guard let zone = BusinessTimeZones.choosing(identifier, current: draft.timeZoneID, preset: selectedPreset)
        else { return }
        draft.timeZoneID = zone
    }

    func choose(_ localization: AppLocalization) {
        draft = LanguageRegionRules.choosing(localization, in: draft)
    }

    func setCurrency(_ code: String) {
        draft.currencyCode = code
    }

    func setFirstWeekday(_ weekday: Int) {
        draft.firstWeekday = weekday
    }

    func setUse24Hour(_ value: Bool) {
        draft.use24Hour = value
    }

    func setClientTerm(_ term: ClientTerm) {
        draft.clientTerm = term
    }

    func togglePageLanguage(_ localization: AppLocalization) {
        draft = LanguageRegionRules.toggling(localization, in: draft)
    }

    // MARK: - Loading and saving

    func loadPolicies() async {
        try? await bookingSetup.load(timeZoneID: timeZone.identifier)
    }

    func save() {
        Task { await saveAsync() }
    }

    func saveAsync() async {
        guard canSave, let stored = profile.profile else { return }
        isSaving = true
        errorMessage = nil
        defer { isSaving = false }
        do {
            try await profile.saveProfile(draft.applied(to: stored))
            saved = true
            if draft.timeZoneID != stored.timeZoneID, let zone = TimeZone(identifier: draft.timeZoneID),
               !(await bookingSetup.alignAvailability(to: zone)) {
                showHoursNotMoved(to: zone)
                return
            }
            // No "Saved" box any more (D125): VoiceOver hears it and the success haptic plays (toasts.md S37).
            toasts?.announce(SettingsToastText.saved, haptic: true)
        } catch {
            errorMessage = String(interface: LocalizedStringResource(
                "languageRegion.error.save",
                defaultValue: "Couldn't save your changes. Check your iPhone's storage and try again."
            ))
        }
    }

    // MARK: - Hours in the new zone

    /// The profile is saved, but her hours are still stored in the old zone: "Saved" alone would be a false success.
    /// Try again moves them once more (the move is safe to repeat).
    private func showHoursNotMoved(to zone: TimeZone) {
        toasts?.show(
            Self.hoursNotMovedText, kind: .problem, feedback: .needsAttention,
            action: ToastAction(.tryAgain) { [weak self] in
                Task { await self?.retryMovingHours(to: zone) }
            }
        )
    }

    func retryMovingHours(to zone: TimeZone) async {
        if await bookingSetup.alignAvailability(to: zone) {
            toasts?.show(SettingsToastText.saved)
        } else {
            showHoursNotMoved(to: zone)
        }
    }

    static var hoursNotMovedText: String {
        String(interface: LocalizedStringResource(
            "toast.languageRegion.hoursNotMoved", defaultValue: "Couldn't move hours to the new time zone"
        ))
    }
}
