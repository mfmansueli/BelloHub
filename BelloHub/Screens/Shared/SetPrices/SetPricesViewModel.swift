//
//  SetPricesViewModel.swift
//  BelloHub
//

import Foundation
import Observation

/// State and actions of Set prices (D262, canvas V1-V4): the services waiting for a value, one field each, and one Save
/// for all of them. The rows are read once when the sheet opens and stay while she types, so a row does not leave the
/// list under her finger. Her services change only after the store confirms the write.
@MainActor
@Observable
final class SetPricesViewModel {
    private(set) var rows: [SetPricesRow] = []
    /// What she typed, by row id.
    var texts: [String: String] = [:]
    private(set) var isLoading = false
    private(set) var hasLoaded = false
    private(set) var isSaving = false
    /// The prices were saved (also through the toast's Try again): the sheet closes.
    private(set) var didSave = false
    /// Her services could not be read; the sheet says so with a retry.
    private(set) var errorMessage: String?

    let locale: Locale
    private let repository: (any ServicesRepository)?
    private let toasts: ToastService?
    /// Her services as last read or saved.
    private var services: [Service] = []

    init(repository: (any ServicesRepository)?, locale: Locale, toasts: ToastService? = nil) {
        self.repository = repository
        self.locale = locale
        self.toasts = toasts
    }

    // MARK: - Reading

    var inputs: [String: PriceInput] { SetPricesRules.inputs(texts, locale: locale) }

    var canSave: Bool { !isSaving && SetPricesRules.canSave(inputs) }

    var hasChanges: Bool { SetPricesRules.hasChanges(texts) }

    /// What she typed in this row is not a price (V3).
    func isInvalid(_ row: SetPricesRow) -> Bool {
        inputs[row.id]?.isInvalid ?? false
    }

    func binding(for row: SetPricesRow) -> String {
        texts[row.id] ?? ""
    }

    func set(_ text: String, for row: SetPricesRow) {
        texts[row.id] = text
    }

    // MARK: - Loading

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
        guard let repository else { return }
        do {
            services = try await repository.services()
            rows = SetPricesRules.rows(for: services)
        } catch {
            errorMessage = String(interface: LocalizedStringResource(
                "setPrices.error.load", defaultValue: "Couldn't open your services. Unlock your iPhone and try again."
            ))
        }
    }

    // MARK: - Saving

    /// The Save button.
    func save() {
        Task { _ = await saveAsync() }
    }

    /// Saves every typed price in one write. Returns whether it was saved; then the sheet closes (`didSave`) and the
    /// toast says so on the screen beneath (V4). A failure keeps the sheet and what she typed, with Try again.
    func saveAsync() async -> Bool {
        guard let repository, canSave else { return false }
        let changed = SetPricesRules.applying(inputs, rows: rows, to: services)
        guard !changed.isEmpty else { return false }
        isSaving = true
        defer { isSaving = false }
        do {
            try await repository.save(changed)
            let byID = Dictionary(uniqueKeysWithValues: changed.map { ($0.id, $0) })
            services = services.map { byID[$0.id] ?? $0 }
            didSave = true
            toasts?.showOnReturn(String(interface: LocalizedStringResource(
                "toast.setPrices.saved", defaultValue: "Prices saved"
            )))
            return true
        } catch {
            toasts?.showSaveFailed { [weak self] in _ = await self?.saveAsync() }
            return false
        }
    }
}
