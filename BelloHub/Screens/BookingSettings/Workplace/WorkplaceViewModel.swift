//
//  WorkplaceViewModel.swift
//  BelloHub
//

import Foundation
import Observation

/// State and actions of "Where you see clients" (Booking settings, D115): her place, home visits or both (the same
/// choice as the setup), the address of her place (typed, or filled from the address search), who may see it, a live
/// preview of what a client gets, and the area she covers for home visits. Nothing is saved until she taps Save, so the
/// page is not republished on every letter; it is saved through the shared `BookingSetupEditor` and published with
/// her page (`PublishPayloads.location`).
@MainActor
@Observable
final class WorkplaceViewModel {
    var street: String
    var postalCode: String
    var city: String
    var countryCode: String
    var directions: String
    var visibility: LocationVisibility
    var mode: WorkplaceMode
    var serviceArea: String {
        didSet { if serviceArea.count > BookingSetup.serviceAreaLimit { serviceArea = oldValue } }
    }
    private(set) var isSaving = false

    let editor: BookingSetupEditor
    let businessRegion: String
    /// The app's toasts; nil in previews and older tests. The Save label already says Saved, so the result is said to
    /// VoiceOver only (S23); a failure stays in the notice of this form, which is still open.
    private let toasts: ToastService?

    init(editor: BookingSetupEditor, businessRegion: String, toasts: ToastService? = nil) {
        self.editor = editor
        self.businessRegion = businessRegion
        self.toasts = toasts
        let stored = editor.setup.location
        street = stored?.street ?? ""
        postalCode = stored?.postalCode ?? ""
        city = stored?.city ?? ""
        countryCode = stored?.countryCode ?? businessRegion
        directions = stored?.directions ?? ""
        visibility = stored?.visibility ?? .confirmedClients
        mode = editor.setup.resolvedWorkplaceMode
        serviceArea = editor.setup.serviceArea ?? ""
    }

    // MARK: - Reading

    /// What she typed, cleaned the way it will be stored.
    var draft: BusinessLocation {
        BusinessLocation(
            street: BusinessLocationFormat.clean(street), postalCode: BusinessLocationFormat.clean(postalCode),
            city: BusinessLocationFormat.clean(city), countryCode: countryCode,
            directions: BusinessLocationFormat.clean(directions), visibility: visibility
        )
    }

    var stored: BusinessLocation? { editor.setup.location }

    /// "01304-001 · São Paulo" under the street on the address row; nil while the search has filled neither.
    var addressDetail: String? {
        let parts = [draft.postalCode, draft.city].filter { !$0.isEmpty }
        return parts.isEmpty ? nil : parts.joined(separator: " · ")
    }

    var isComplete: Bool { BusinessLocationFormat.isComplete(draft) }

    var isTooLong: Bool { BusinessLocationFormat.tooLong(draft) }

    /// Nothing typed in the address fields: her place can be saved without an address (it is optional, D115).
    var addressIsEmpty: Bool { draft.street.isEmpty && draft.postalCode.isEmpty && draft.city.isEmpty }

    /// The address that would be saved: none while the fields are empty or her place is not chosen.
    private var locationToSave: BusinessLocation? {
        mode.hasPlace && !addressIsEmpty ? draft : stored
    }

    var cleanedArea: String? {
        let area = serviceArea.trimmingCharacters(in: .whitespacesAndNewlines)
        return area.isEmpty ? nil : area
    }

    var hasChanges: Bool {
        locationToSave != stored || editor.setup.resolvedWorkplaceMode != mode
            || editor.setup.serviceArea != cleanedArea
    }

    /// A started address must be complete; an empty one is fine. Home visits alone never need an address.
    var canSave: Bool {
        let addressReady = !mode.hasPlace || addressIsEmpty || isComplete
        return addressReady && !isTooLong && hasChanges && !isSaving
    }

    /// What the screen shows is what is saved.
    var isSaved: Bool { (stored != nil || editor.setup.workplaceMode != nil) && !hasChanges }

    /// What a client sees, from the fields as they are now; nil until street and city are filled.
    var previewLines: [String]? {
        isComplete ? BusinessLocationFormat.lines(draft) : nil
    }

    var previewDirections: String? {
        let text = draft.directions
        return isComplete && !text.isEmpty ? text : nil
    }

    var appleMapsURL: URL? { isComplete ? BusinessLocationFormat.appleMapsURL(draft) : nil }

    var googleMapsURL: URL? { isComplete ? BusinessLocationFormat.googleMapsURL(draft) : nil }

    var errorMessage: String? { editor.saveErrorMessage }

    // MARK: - Actions

    func appear() {
        editor.adoptStored()
    }

    func save() {
        Task { await saveAsync() }
    }

    @discardableResult
    func saveAsync() async -> Bool {
        guard canSave else { return false }
        isSaving = true
        defer { isSaving = false }
        let location = locationToSave
        let mode = mode
        let area = cleanedArea
        let saved = await editor.apply { setup in
            setup.location = location
            setup.workplaceMode = mode
            setup.serviceArea = area
        }
        if saved { toasts?.announce(BookingSettingsToast.workplaceSaved.message, haptic: true) }
        return saved
    }

    /// The address picked in the search fills the fields; what she typed in "how to find us" and who sees it stay.
    func fill(_ location: BusinessLocation) {
        street = location.street
        postalCode = location.postalCode
        city = location.city
        countryCode = location.countryCode
    }

    func remove() {
        Task { await removeAsync() }
    }

    /// Forgets the address everywhere: the next publish carries none, so the server removes it too.
    @discardableResult
    func removeAsync() async -> Bool {
        let removed = await editor.apply { $0.location = nil }
        if removed {
            street = ""
            postalCode = ""
            city = ""
            countryCode = businessRegion
            directions = ""
            visibility = .confirmedClients
            toasts?.announce(BookingSettingsToast.workplaceRemoved.message, haptic: true)
        }
        return removed
    }

    func dismissError() {
        editor.dismissSaveError()
    }
}
