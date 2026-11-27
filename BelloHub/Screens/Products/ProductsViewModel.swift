//
//  ProductsViewModel.swift
//  BelloHub
//

import Foundation
import Observation

/// State and actions of the Products screen (6.4): the list, add, edit, delete and the switch that shares a product
/// with clients. Every change is written to the vault first and shown after it confirms (CLAUDE.md section 2); a failed
/// write leaves the list as it was and says so.
@MainActor
@Observable
final class ProductsViewModel {
    private(set) var products: [Product] = []
    private(set) var isLoading = false
    private(set) var hasLoaded = false
    /// The list could not be read; the screen shows this with a retry.
    private(set) var errorMessage: String?
    /// A change could not be saved; the screen shows it above the list and the list stays as it was.
    private(set) var saveErrorMessage: String?

    private let repository: (any CatalogRepository)?
    private let toasts: ToastService?
    private let makeID: @Sendable () -> UUID

    init(
        repository: (any CatalogRepository)?, toasts: ToastService? = nil,
        makeID: @escaping @Sendable () -> UUID = { UUID() }
    ) {
        self.repository = repository
        self.toasts = toasts
        self.makeID = makeID
    }

    // MARK: - Reading

    /// Whether the list is empty and nothing is wrong: the screen shows its empty state with the next action.
    var showsEmptyState: Bool { hasLoaded && errorMessage == nil && products.isEmpty }

    /// Whether to draw placeholder rows: the first read is running and there is nothing to show yet.
    var showsSkeleton: Bool { isLoading && !hasLoaded && products.isEmpty }

    func draft(for product: Product?) -> ProductDraft {
        product.map(ProductDraft.init) ?? ProductDraft()
    }

    func issues(in draft: ProductDraft, editing id: UUID?) -> [ProductFormIssue] {
        ProductRules.issues(in: draft, among: products, editing: id)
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
        do {
            products = ProductRules.ordered(try await repository.products())
        } catch {
            errorMessage = Self.loadFailure
        }
    }

    func dismissSaveError() {
        saveErrorMessage = nil
    }

    // MARK: - Editing

    /// Adds a product, or applies the draft to the one being edited. Returns whether it was saved; a draft with an
    /// issue returns false without touching anything (the form shows why while she types). The editor closes on
    /// success, so the toast waits for it (C43); a vault that is not open is a toast too, never a silent no.
    @discardableResult
    func save(_ draft: ProductDraft, editing product: Product?) async -> Bool {
        guard let repository else {
            toasts?.show(Self.text(.saveFailed), kind: .problem)
            return false
        }
        guard let built = ProductRules.build(draft, among: products, editing: product, makeID: makeID)
        else { return false }
        saveErrorMessage = nil
        do {
            try await repository.save(built)
            products = ProductRules.ordered(products.filter { $0.id != built.id } + [built])
            toasts?.showOnReturn(Self.text(.saved))
            return true
        } catch {
            saveErrorMessage = Self.saveFailure
            return false
        }
    }

    /// Deletes a product. Treatment records that mention it keep their own words. Returns whether it was deleted.
    /// From the editor the sheet closes, so a toast says it (C44); from a swipe the row leaves in view, so only
    /// VoiceOver hears it. No Undo: she confirmed.
    @discardableResult
    func delete(_ product: Product, closingEditor: Bool = false) async -> Bool {
        guard let repository else {
            toasts?.show(Self.text(.deleteFailed), kind: .problem)
            return false
        }
        saveErrorMessage = nil
        do {
            try await repository.deleteProduct(id: product.id)
            products.removeAll { $0.id == product.id }
            if closingEditor {
                toasts?.showOnReturn(Self.text(.deleted))
            } else {
                toasts?.announce(Self.text(.deleted), haptic: true)
            }
            return true
        } catch {
            saveErrorMessage = Self.saveFailure
            return false
        }
    }

    /// Shares a product with clients or keeps it private. No screen offers it in v1 (D62-5: no client view shows
    /// products yet); kept, with its tests, for when the client portal ships.
    func setSharedAsync(_ isShared: Bool, for product: Product) async {
        guard let repository, product.sharedWithClient != isShared else { return }
        let changed = ProductRules.setting(product, shared: isShared)
        saveErrorMessage = nil
        do {
            try await repository.save(changed)
            products = ProductRules.ordered(products.filter { $0.id != changed.id } + [changed])
        } catch {
            saveErrorMessage = Self.saveFailure
        }
    }

    // MARK: - Messages

    enum Message: CaseIterable {
        case saved, saveFailed, deleted, deleteFailed
    }

    /// The toasts' words (toasts.md 2.4). The product's name is hers, not a client's, but the toast stays short.
    static func text(_ message: Message) -> String {
        switch message {
        case .saved:
            String(interface: LocalizedStringResource("toast.products.saved", defaultValue: "Product saved"))
        case .saveFailed:
            String(interface: LocalizedStringResource(
                "toast.products.saveFailed", defaultValue: "Couldn't save the product"
            ))
        case .deleted:
            String(interface: LocalizedStringResource("toast.products.deleted", defaultValue: "Product deleted"))
        case .deleteFailed:
            String(interface: LocalizedStringResource(
                "toast.products.deleteFailed", defaultValue: "Couldn't delete the product"
            ))
        }
    }

    private static var loadFailure: String {
        String(interface: LocalizedStringResource(
            "products.error.load",
            defaultValue: "We could not read your products. Check that your iPhone is unlocked and try again."
        ))
    }

    private static var saveFailure: String {
        String(interface: LocalizedStringResource(
            "products.error.save",
            defaultValue: "We could not save this change. Check that your iPhone has space and try again."
        ))
    }
}
