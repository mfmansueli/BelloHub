//
//  OnboardingViewModel.swift
//  BelloHub
//

import Foundation
import Observation

/// The workspace setup, from "About you" to "Ready". One ViewModel for every step, so going back and forward keeps
/// each choice (docs/04-ARCHITECTURE.md section 5). Nothing reaches the vault until the end: `finish()` stores the
/// profile, services, tags and record template together. Every change is saved as progress (`OnboardingProgressStore`),
/// so a relaunch resumes on the same step with the same choices.
@MainActor
@Observable
final class OnboardingViewModel {
    private(set) var step: OnboardingStep = .about {
        didSet { saveProgress() }
    }
    /// Which way the last move went, so the next screen slides in from the right side.
    private(set) var isMovingForward = true
    private(set) var draft: OnboardingDraft {
        didSet { saveProgress() }
    }
    private(set) var catalog: ProfessionCatalog
    private(set) var isSaving = false
    private(set) var errorMessage: String?
    private(set) var result: OnboardingResult?
    /// Why the "WhatsApp for clients" number cannot be right; set when she tries to continue, cleared as she types.
    private(set) var clientWhatsAppFailure: PhoneNormalizer.Failure?
    /// ENTRY-05: the server already knows this account (a reinstall or a new iPhone): About you says welcome back.
    /// Set only by `checkAccountAsync()` (+Returning), which needs it settable outside this file.
    var returningAccount: AccountInfo?
    /// Asked once per setup (+Returning).
    @ObservationIgnored var askedAccount = false
    /// D102: her records arrived from iCloud during the setup (a new iPhone with the same Apple Account, no backup):
    /// About you offers to open them instead of setting up again. Set by +Returning.
    var recordsFromICloud = false

    /// Read by +Returning, which looks for a profile that arrived from iCloud.
    let profile: ProfileService
    /// Where the setup stores her "WhatsApp for clients" choice (the booking setup); nil in tests that do not need it.
    /// Read by +BookingSetup.
    let bookingSetup: BookingSetupService?
    /// Her sign-in phone, which the WhatsApp field starts with; nil for Sign in with Apple.
    let signInPhone: String?
    /// How she signed in: Back on About you asks "Use another Apple ID?" or "Use another phone number?".
    let signInMethod: SignInMethod?
    let regions: RegionCatalog
    private let progress: OnboardingProgressStore?
    private let deviceTimeZoneID: String
    let now: @Sendable () -> Date
    private let makeID: @Sendable () -> UUID
    private let onFinished: @MainActor () -> Void
    /// Called before `onFinished` when the workspace saved but its booking-page part did not (E11): `RootView` says
    /// so on Home, since the setup's own screen is gone by then.
    private let onBookingSetupNotSaved: @MainActor () -> Void
    /// The setup's toasts (toasts.md E07 to E11); nil in tests and previews that do not need them.
    private let toasts: ToastService?
    /// The server account (`PublishingService.setupAccount`); nil in tests and previews that do not need it.
    let accountCheck: SetupAccountCheck?
    /// Asks the server whether a link address is free (Ready's suggestion and its Change sheet); nil in tests and
    /// previews that do not need it: the link then reads as not checked.
    let slugCheck: SlugCheck?
    /// The Ready step's link, checked live (+Ready). Made once, when Ready first asks.
    @ObservationIgnored var linkCheckerStore: LinkAddressChecker?
    /// Whether the vault syncs with an iCloud account right now, so a returning professional's records can arrive
    /// (`SyncStatus.syncsWithAccount`); nil when it never does (tests, previews). Read by +Returning.
    let iCloudSync: (@MainActor () -> Bool)?

    init(
        draft: OnboardingDraft,
        catalog: ProfessionCatalog,
        profile: ProfileService,
        regions: RegionCatalog = RegionCatalog(presets: []),
        progress: OnboardingProgressStore? = nil,
        bookingSetup: BookingSetupService? = nil,
        signInPhone: String? = nil,
        signInMethod: SignInMethod? = nil,
        deviceTimeZoneID: String = TimeZone.current.identifier,
        now: @escaping @Sendable () -> Date = { Date() },
        makeID: @escaping @Sendable () -> UUID = { UUID() },
        accountCheck: SetupAccountCheck? = nil,
        slugCheck: SlugCheck? = nil,
        toasts: ToastService? = nil,
        iCloudSync: (@MainActor () -> Bool)? = nil,
        onBookingSetupNotSaved: @escaping @MainActor () -> Void = {},
        onFinished: @escaping @MainActor () -> Void
    ) {
        let saved = progress?.load()
        self.draft = saved?.draft ?? draft
        self.step = saved?.step ?? .about
        self.catalog = catalog
        self.profile = profile
        self.regions = regions
        self.progress = progress
        self.bookingSetup = bookingSetup
        self.signInPhone = signInPhone
        self.signInMethod = signInMethod
        self.deviceTimeZoneID = deviceTimeZoneID
        self.now = now
        self.makeID = makeID
        self.onFinished = onFinished
        self.onBookingSetupNotSaved = onBookingSetupNotSaved
        self.toasts = toasts
        self.accountCheck = accountCheck
        self.slugCheck = slugCheck
        self.iCloudSync = iCloudSync
    }

    // MARK: - Navigation

    var canContinue: Bool { OnboardingRules.canContinue(from: step, draft: draft) }

    func goNext() {
        guard canContinue, let next = step.next else { return }
        if step == .about, !checkClientWhatsApp() { return }
        isMovingForward = true
        step = next
    }

    func goBack() {
        guard let previous = step.previous else { return }
        isMovingForward = false
        step = previous
    }

    /// Back to an earlier step from Ready's checklist ("Where you see clients" opens its step); the choices stay.
    func goBack(to earlier: OnboardingStep) {
        guard earlier.rawValue < step.rawValue else { return }
        isMovingForward = false
        step = earlier
    }

    // MARK: - About you

    func setDisplayName(_ name: String) { draft.displayName = name }
    func setBusinessName(_ name: String) { draft.businessName = name }

    /// The region she works in, as a preset (nil only if the table has no such code).
    var region: RegionPreset? { regions.preset(for: draft.regionCode) }

    /// Her business region (the Where step's Country row): currency, time zone and page languages follow, and an
    /// address picked in another country goes (the search looks in her country).
    func setRegion(_ preset: RegionPreset) {
        var changed = draft
        changed.changeRegion(to: preset, deviceTimeZoneID: deviceTimeZoneID)
        if let location = changed.location, location.countryCode != preset.code { changed.location = nil }
        draft = changed
    }

    // MARK: - WhatsApp for clients

    /// What the field shows: what she typed, else her sign-in phone written the national way (its country is in the
    /// code menu beside it), else nothing.
    var clientWhatsAppText: String {
        if let typed = draft.clientWhatsApp { return typed }
        guard let signInPhone else { return "" }
        return PhoneFormatter(catalog: regions).national(signInPhone)
    }

    /// The country of the number (the code menu): hers when she chose one, else her sign-in phone's, else her business
    /// region's.
    var whatsAppRegion: RegionPreset? {
        if let chosen = regions.preset(for: draft.clientWhatsAppRegionCode) { return chosen }
        if draft.clientWhatsApp == nil, let signInPhone,
           let preset = regions.preset(matchingInternationalDigits: String(signInPhone.dropFirst())) {
            return preset
        }
        return region
    }

    func setClientWhatsApp(_ text: String) {
        // Typing over her sign-in phone keeps its country in the code menu.
        if draft.clientWhatsApp == nil, draft.clientWhatsAppRegionCode == nil, signInPhone != nil {
            draft.clientWhatsAppRegionCode = whatsAppRegion?.code
        }
        draft.clientWhatsApp = text
        clientWhatsAppFailure = nil
    }

    func setWhatsAppRegion(_ preset: RegionPreset) {
        if draft.clientWhatsApp == nil, signInPhone != nil { draft.clientWhatsApp = clientWhatsAppText }
        draft.clientWhatsAppRegionCode = preset.code
        clientWhatsAppFailure = nil
    }

    /// The number in E.164 in her business region, or why it cannot be right. Empty is fine: the field is optional.
    private var normalizedClientWhatsApp: Result<String, PhoneNormalizer.Failure>? {
        guard let typed = draft.clientWhatsApp, !typed.trimmingCharacters(in: .whitespaces).isEmpty,
              let whatsAppRegion else { return nil }
        return PhoneNormalizer(catalog: regions).normalize(typed, defaultRegion: whatsAppRegion)
    }

    /// False (with the reason on the field) when she typed a number that cannot be right.
    private func checkClientWhatsApp() -> Bool {
        if case .failure(let reason) = normalizedClientWhatsApp {
            clientWhatsAppFailure = reason
            return false
        }
        clientWhatsAppFailure = nil
        return true
    }

    /// What goes into her booking setup (`ClientWhatsApp.setupChoice`); nil stores nothing.
    var clientWhatsAppChoice: String? {
        var normalized: String?
        if case .success(let e164) = normalizedClientWhatsApp { normalized = e164 }
        return ClientWhatsApp.setupChoice(
            typed: draft.clientWhatsApp, normalized: normalized, signInPhone: signInPhone
        )
    }

    // MARK: - Profession

    var availableProfessions: [ProfessionEntry] { catalog.entries }

    func isSelected(_ profession: ProfessionID) -> Bool { draft.professions.contains(profession) }

    /// Switches a profession on or off. Her service and tag picks follow: a profession she drops takes its picks with
    /// it; the first service follows her first profession unless she chose one that is still offered; tags take the
    /// catalog's preselection of a profession she adds (she edits them later in More, Tags).
    func toggle(_ profession: ProfessionID) {
        let before = draft
        let previous = draft.professions
        var updated = previous
        if let index = updated.firstIndex(of: profession) {
            updated.remove(at: index)
        } else {
            updated.append(profession)
        }
        let services = OnboardingSuggestions.reconciledServices(
            selected: draft.selectedServiceKeys, firstKey: draft.firstServiceKey, current: updated, in: catalog
        )
        var changed = draft
        changed.selectedServiceKeys = services.selected
        changed.firstServiceKey = services.firstKey
        changed.selectedTagKeys = OnboardingSuggestions.reconciledTagKeys(
            selected: draft.selectedTagKeys, previous: previous, current: updated, in: catalog
        )
        changed.professions = updated
        if let current = changed.recordProfession, !updated.contains(current) { changed.recordProfession = nil }
        draft = changed
        // E07: turning a profession off used to drop its service picks in silence.
        guard updated.count < previous.count,
              !OnboardingFeedback.droppedServiceKeys(before: before, after: changed).isEmpty else { return }
        toasts?.show(.servicesTakenOff, action: ToastAction(.undo) { [weak self] in
            self?.undoProfessionOff(profession, before: before, after: changed)
        })
    }

    /// Puts the profession and its picks back. With nothing changed since, the draft as it was; otherwise the
    /// profession again and the dropped picks still offered, so a later change is never undone with it.
    private func undoProfessionOff(_ profession: ProfessionID, before: OnboardingDraft, after: OnboardingDraft) {
        if draft == after {
            draft = before
        } else {
            if !draft.professions.contains(profession) { toggle(profession) }
            let offered = Set(suggestedServices.map(\.key))
            let dropped = OnboardingFeedback.droppedServiceKeys(before: before, after: after)
            draft.selectedServiceKeys.formUnion(dropped.intersection(offered))
        }
        toasts?.announce(OnboardingFeedback.putBack.text)
    }

    // MARK: - First service

    var suggestedServices: [SuggestedService] {
        OnboardingSuggestions.services(for: draft.professions, in: catalog)
    }

    /// Adds a service she typed. Returns false (and adds nothing) when the sheet's values are not valid.
    /// The sheet stays open on false, with a problem toast over it (E09: a refused service used to vanish).
    @discardableResult
    func addCustomService(_ service: DraftService) -> Bool {
        guard OnboardingRules.issues(in: service).isEmpty else {
            toasts?.show(.serviceNotAdded)
            return false
        }
        draft.customServices.append(service)
        return true
    }

    /// One tap removes it (E10), so the toast offers Undo: it goes back where it was.
    func removeCustomService(id: UUID) {
        guard let index = draft.customServices.firstIndex(where: { $0.id == id }) else { return }
        let removed = draft.customServices.remove(at: index)
        toasts?.show(.serviceRemoved, action: ToastAction(.undo) { [weak self] in
            self?.restoreCustomService(removed, at: index)
        })
    }

    private func restoreCustomService(_ service: DraftService, at index: Int) {
        guard !draft.customServices.contains(where: { $0.id == service.id }) else { return }
        draft.customServices.insert(service, at: min(index, draft.customServices.count))
        toasts?.announce(OnboardingFeedback.putBack.text)
    }

    // MARK: - Finish

    /// Fire-and-forget entry point for the button; `finishAsync()` is what tests await.
    func finish() {
        Task { await finishAsync() }
    }

    /// Saves everything the setup collected. After a failure she stays on the screen and can try again.
    func finishAsync() async {
        guard !isSaving else { return }
        isSaving = true
        errorMessage = nil
        defer { isSaving = false }
        let built = OnboardingBuilder.build(draft: draft, catalog: catalog, now: now(), makeID: makeID)
        do {
            try await profile.saveOnboarding(built)
            let bookingSetupSaved = await storeBookingSetup(timeZoneID: built.profile.timeZoneID)
            result = built
            progress?.clear()
            if !bookingSetupSaved { onBookingSetupNotSaved() }
            onFinished()
        } catch {
            errorMessage = String(interface: LocalizedStringResource(
                "onb.ready.saveError",
                defaultValue: "Couldn't save your workspace. Check your iPhone's storage and try again."
            ))
            // The toast says it where she looks, with Try again (E11); it is the one notice for this failure (D125:
            // a card under the cards said the same thing again, maybe below the fold).
            toasts?.show(.finishFailed, action: ToastAction(.tryAgain) { [weak self] in self?.finish() })
        }
    }

    /// D102: the records that arrived from iCloud are her workspace; the setup ends without writing anything, so
    /// nothing of hers is replaced by a second profile.
    func openRecordsFromICloud() {
        guard recordsFromICloud, result == nil else { return }
        progress?.clear()
        onFinished()
    }

    // MARK: - Private

    /// One change to the draft, for the extensions (the draft is read-only outside this file).
    func updateDraft(_ change: (inout OnboardingDraft) -> Void) {
        var changed = draft
        change(&changed)
        draft = changed
    }

    private func saveProgress() {
        guard result == nil else { return }
        progress?.save(OnboardingProgress(stepName: step.name, draft: draft))
    }
}
