//
//  LanguageRegionViewModel.swift
//  BelloHub
//

import Foundation
import Observation

/// State and actions of Language and region (7.2, MR-A3, D331): the business region, language, currency, week start,
/// clock and page languages, the previews that follow every tap. One way to save: each change saves at once (R3), and
/// a change of region, time zone or currency, the big ones, says so with Undo. The rules live in
/// `LanguageRegionRules` and the previews in `LocalePreview`; the ViewModel only holds the values and talks to the
/// Services.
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
    /// The save of the last change; the next one waits for it, so changes land in order.
    private var saveTask: Task<Void, Never>?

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

    // MARK: - Editing (each saves)

    func choose(_ preset: RegionPreset) {
        commit(LanguageRegionRules.choosing(preset, in: draft, phoneZoneID: phoneZoneID), offersUndo: true)
    }

    func setTimeZone(_ identifier: String) {
        guard let zone = BusinessTimeZones.choosing(identifier, current: draft.timeZoneID, preset: selectedPreset)
        else { return }
        var next = draft
        next.timeZoneID = zone
        commit(next, offersUndo: true)
    }

    func choose(_ localization: AppLocalization) {
        commit(LanguageRegionRules.choosing(localization, in: draft), offersUndo: false)
    }

    func setCurrency(_ code: String) {
        var next = draft
        next.currencyCode = code
        commit(next, offersUndo: true)
    }

    func setFirstWeekday(_ weekday: Int) {
        var next = draft
        next.firstWeekday = weekday
        commit(next, offersUndo: false)
    }

    func setUse24Hour(_ value: Bool) {
        var next = draft
        next.use24Hour = value
        commit(next, offersUndo: false)
    }

    func setClientTerm(_ term: ClientTerm) {
        var next = draft
        next.clientTerm = term
        commit(next, offersUndo: false)
    }

    func togglePageLanguage(_ localization: AppLocalization) {
        commit(LanguageRegionRules.toggling(localization, in: draft), offersUndo: false)
    }

    /// Shows the change at once and saves it after the one before; `offersUndo` keeps what it replaced for Undo.
    private func commit(_ next: LanguageRegionDraft, offersUndo: Bool) {
        guard next != draft else { return }
        let previous = draft
        draft = next
        let earlier = saveTask
        saveTask = Task { [weak self] in
            await earlier?.value
            await self?.persist(undoing: offersUndo ? previous : nil)
        }
    }

    // MARK: - Loading and saving

    func loadPolicies() async {
        try? await bookingSetup.load(timeZoneID: timeZone.identifier)
    }

    /// Waits for the changes she made to be saved (and saves what is left, if any).
    func saveAsync() async {
        await saveTask?.value
        await persist(undoing: nil)
    }

    private func persist(undoing previous: LanguageRegionDraft?) async {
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
            if let previous {
                offerUndo(back: previous, zoneChanged: draft.timeZoneID != stored.timeZoneID)
            } else {
                // No "Saved" box (D125): VoiceOver hears it and the success haptic plays (toasts.md S37).
                toasts?.announce(SettingsToastText.saved, haptic: true)
            }
        } catch {
            errorMessage = String(interface: LocalizedStringResource(
                "languageRegion.error.save",
                defaultValue: "Couldn't save your changes. Check your iPhone's storage and try again."
            ))
        }
    }

    /// "Time zone: São Paulo · Undo", or "Saved · Undo" for a region or a currency.
    private func offerUndo(back previous: LanguageRegionDraft, zoneChanged: Bool) {
        let city = TimeZoneLabel.city(draft.timeZoneID, locale: InterfaceLocale.current)
        let message = zoneChanged
            ? String(interface: LocalizedStringResource(
                "languageRegion.timeZoneCity", defaultValue: "Time zone: \(city)"
            ))
            : SettingsToastText.saved
        toasts?.show(message, action: ToastAction(.undo) { [weak self] in
            self?.commit(previous, offersUndo: false)
        })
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
