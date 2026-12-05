//
//  AddOnsViewModel.swift
//  BelloHub
//

import Foundation
import Observation

/// State and actions of the Add-ons screen (6.3): the list, add, edit, switch on or off, delete and reorder. Every
/// change is written to the vault first and shown after it confirms (CLAUDE.md section 2); a failed write leaves the
/// list as it was and says so, except a drag, which moves at once and moves back if the write fails.
@MainActor
@Observable
final class AddOnsViewModel {
    private(set) var addOns: [AddOn] = []
    private(set) var isLoading = false
    private(set) var hasLoaded = false
    /// The list could not be read; the screen shows this with a retry.
    private(set) var errorMessage: String?
    /// A change could not be saved; the screen shows it above the list and the list stays as it was.
    private(set) var saveErrorMessage: String?
    /// Her services, for "Shows with" (D190); empty when the vault cannot list them.
    private(set) var services: [Service] = []

    private let repository: (any CatalogRepository)?
    private let locale: Locale
    private let makeID: @Sendable () -> UUID
    /// What she just did, said once (toasts.md S61, S62); nil in previews and in tests that do not look.
    private let toasts: ToastService?

    init(
        repository: (any CatalogRepository)?, locale: Locale = .current, toasts: ToastService? = nil,
        makeID: @escaping @Sendable () -> UUID = { UUID() }
    ) {
        self.repository = repository
        self.locale = locale
        self.toasts = toasts
        self.makeID = makeID
    }

    // MARK: - Reading

    /// Whether the list is empty and nothing is wrong: the screen shows its empty state with the next action.
    var showsEmptyState: Bool { hasLoaded && errorMessage == nil && addOns.isEmpty }

    /// Whether to draw placeholder rows: the first read is running and there is nothing to show yet.
    var showsSkeleton: Bool { isLoading && !hasLoaded && addOns.isEmpty }

    /// The add-ons clients can tick, for the "What clients see" card.
    var offered: [AddOn] { AddOnRules.offered(addOns) }

    /// More add-ons switched on than a page offers: the screen says only the first ones show (SET-15).
    var leavesAddOnsOut: Bool { PublishPayloads.leavesAddOnsOut(addOns) }

    func draft(for addOn: AddOn?) -> AddOnDraft {
        addOn.map { AddOnDraft($0, locale: locale) } ?? AddOnDraft()
    }

    func issues(in draft: AddOnDraft, editing id: UUID?) -> [AddOnFormIssue] {
        AddOnRules.issues(in: draft, among: addOns, editing: id, locale: locale)
    }

    // MARK: - Loading

    /// Entry point for appearing and retrying; `loadAsync()` is what `.refreshable` awaits.
    func load() {
        Task { await loadAsync() }
    }

    func loadAsync() async {
        guard !isLoading else { return }
        isLoading = true
        errorMessage = nil
        defer {
            isLoading = false
            hasLoaded = true
        }
        guard let repository else {
            errorMessage = Self.loadFailure
            return
        }
        // Best effort: without them "Shows with" offers only every service.
        if let agenda = repository as? any AgendaRepository, let all = try? await agenda.services() {
            services = ServiceRules.ordered(all.filter { !$0.isPackage })
        }
        do {
            addOns = AddOnRules.ordered(try await repository.addOns())
        } catch {
            errorMessage = Self.loadFailure
        }
    }

    func dismissSaveError() {
        saveErrorMessage = nil
    }

    // MARK: - Editing

    /// Adds an add-on, or applies the draft to the one being edited. Returns whether it was saved; a draft with an
    /// issue returns false without touching anything (the form shows why while she types).
    @discardableResult
    func save(_ draft: AddOnDraft, editing addOn: AddOn?) async -> Bool {
        guard let repository else {
            // No vault (locked or unavailable): the form says it could not save instead of doing nothing.
            saveErrorMessage = Self.saveFailure
            return false
        }
        guard let built = AddOnRules.build(draft, among: addOns, editing: addOn, locale: locale, makeID: makeID)
        else { return false }
        saveErrorMessage = nil
        do {
            try await repository.save(built)
            addOns = AddOnRules.ordered(addOns.filter { $0.id != built.id } + [built])
            toasts?.showOnReturn(AddOnsToast.saved.message)
            return true
        } catch {
            saveErrorMessage = Self.saveFailure
            return false
        }
    }

    /// Deletes an add-on. Returns whether it was deleted. She confirmed it, so the toast has no Undo. `inEditor`: a
    /// failure shows in the form, which stays open; from the list it is a toast with Try again.
    @discardableResult
    func delete(_ addOn: AddOn, inEditor: Bool = false) async -> Bool {
        guard let repository else { return false }
        saveErrorMessage = nil
        do {
            try await repository.deleteAddOn(id: addOn.id)
            addOns.removeAll { $0.id == addOn.id }
            if inEditor {
                toasts?.showOnReturn(AddOnsToast.deleted.message)
            } else {
                toasts?.show(AddOnsToast.deleted.message)
            }
            return true
        } catch {
            if inEditor { saveErrorMessage = Self.saveFailure } else {
                report { [weak self] in _ = await self?.delete(addOn) }
            }
            return false
        }
    }

    /// Entry point for the row's switch; `setOfferedAsync` is what tests await.
    func setOffered(_ isOffered: Bool, for addOn: AddOn) {
        Task { await setOfferedAsync(isOffered, for: addOn) }
    }

    func setOfferedAsync(_ isOffered: Bool, for addOn: AddOn) async {
        guard let repository, addOn.isOffered != isOffered else { return }
        let changed = AddOnRules.setting(addOn, offered: isOffered)
        saveErrorMessage = nil
        do {
            try await repository.save(changed)
            addOns = AddOnRules.ordered(addOns.filter { $0.id != changed.id } + [changed])
        } catch {
            report { [weak self] in await self?.setOfferedAsync(isOffered, for: addOn) }
        }
    }

    /// Entry point for the drag handles; `moveAsync` is what tests await.
    func move(from source: IndexSet, to destination: Int) {
        Task { await moveAsync(from: source, to: destination) }
    }

    func moveAsync(from source: IndexSet, to destination: Int) async {
        guard let repository else { return }
        let before = addOns
        let after = PositionRules.moving(before, from: source, to: destination)
        let changed = PositionRules.changed(from: before, to: after)
        guard !changed.isEmpty else { return }
        addOns = after
        saveErrorMessage = nil
        do {
            try await repository.save(changed)
        } catch {
            addOns = before
            report { [weak self] in await self?.moveAsync(from: source, to: destination) }
        }
    }

    /// A change from the list failed: a problem toast whose Try again repeats it (the notice above the list in
    /// previews and older tests, where there is no toast service).
    private func report(retry: @escaping @MainActor () async -> Void) {
        if let toasts { toasts.showSaveFailed(retry: retry) } else { saveErrorMessage = Self.saveFailure }
    }

    // MARK: - Messages

    private static var loadFailure: String {
        String(interface: LocalizedStringResource(
            "addOns.error.load",
            defaultValue: "Couldn't open your add-ons. Unlock your iPhone and try again."
        ))
    }

    private static var saveFailure: String {
        String(interface: LocalizedStringResource(
            "addOns.error.save",
            defaultValue: "Couldn't save this change. Check your iPhone's storage and try again."
        ))
    }
}
