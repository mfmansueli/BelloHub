//
//  ClientMergeViewModel.swift
//  BelloHub
//

import Foundation
import Observation

/// State and actions of "Merge with a duplicate" (4.3): pick the other profile of the same person, then combine it
/// into the one being edited. The combining is the repository's (`mergeClient`), which moves everything in one step
/// and never touches the registration ledger. The picker only searches the other clients.
@MainActor
@Observable
final class ClientMergeViewModel {
    let keptID: UUID
    private(set) var kept: Client?
    private(set) var candidates: [Client] = []
    private(set) var isLoading = true
    private(set) var isMerging = false
    private(set) var errorMessage: String?
    /// The merge is done; the screen closes the sheet and the edit screen behind it.
    private(set) var didMerge = false
    var searchText = ""
    /// The profile she tapped, waiting for her confirmation. Choosing another one forgets the earlier answers.
    var chosen: Client? {
        didSet { if chosen?.id != oldValue?.id { takingFromMerged = [] } }
    }
    /// The conflicting fields where she chose the other profile's value (CLI-03).
    var takingFromMerged: Set<ClientMergeField> = []

    private let vault: VaultService
    private let profile: ProfileService
    private let toasts: ToastService?
    private let formLinks: FormLinkService?
    private let formResponses: FormResponseService?

    init(
        keptID: UUID, vault: VaultService, profile: ProfileService, toasts: ToastService? = nil,
        formLinks: FormLinkService? = nil, formResponses: FormResponseService? = nil
    ) {
        self.keptID = keptID
        self.vault = vault
        self.profile = profile
        self.toasts = toasts
        self.formLinks = formLinks
        self.formResponses = formResponses
    }

    // MARK: - Derived

    /// The other profiles matching the search, in reading order.
    var results: [Client] {
        candidates.filter { ClientSearch.matches($0, query: searchText, tags: profile.tags) }
    }

    /// What the two profiles disagree on: asked before merging. Empty means the plain confirmation is enough.
    var conflicts: [ClientMergeField] {
        guard let kept, let chosen else { return [] }
        return ClientMerger.conflicts(keeping: kept, merging: chosen)
    }

    /// Her answer for one conflicting field: true when she keeps the other profile's value.
    func takesMerged(_ field: ClientMergeField) -> Bool {
        takingFromMerged.contains(field)
    }

    func choose(_ field: ClientMergeField, fromMerged: Bool) {
        if fromMerged { takingFromMerged.insert(field) } else { takingFromMerged.remove(field) }
    }

    var hasNoCandidates: Bool { !isLoading && candidates.isEmpty && errorMessage == nil }

    var tagsByID: [UUID: Tag] {
        Dictionary(profile.tags.map { ($0.id, $0) }, uniquingKeysWith: { first, _ in first })
    }

    // MARK: - Actions

    func load() async {
        guard let repository = vault.repository else { return fail() }
        do {
            let all = try await repository.allClients()
            kept = all.first { $0.id == keptID }
            let others = ClientSort.sorted(all.filter { $0.id != keptID })
            candidates = ClientDuplicateRules.samePhoneFirst(others, as: kept)
            isLoading = false
            errorMessage = nil
        } catch {
            fail()
        }
    }

    /// Fire-and-forget entry point for the confirmation button (CLAUDE.md section 2).
    func merge(_ other: Client) {
        Task { await mergeAsync(other) }
    }

    /// The sheet and the edit screen close on success, so the toast waits for them (`showOnReturn`). No Undo: a merge
    /// cannot be undone (toasts.md 3.3). A failure, also a vault that is not open, is a toast over the sheet (C14).
    func mergeAsync(_ other: Client) async {
        guard !isMerging else { return }
        isMerging = true
        errorMessage = nil
        defer { isMerging = false }
        do {
            guard let repository = vault.repository else { throw VaultRepositoryError.unavailable }
            try await repository.mergeClient(
                keeping: keptID, merging: other.id, takingFromMerged: takingFromMerged
            )
            // The other profile's links and answers are this client's now.
            formLinks?.reload()
            formResponses?.reload()
            toasts?.showOnReturn(Self.text(merged: true))
            didMerge = true
        } catch {
            if let toasts {
                toasts.show(Self.text(merged: false), kind: .problem)
            } else {
                errorMessage = String(interface: LocalizedStringResource("clientMerge.error.merge"))
            }
        }
    }

    static func text(merged: Bool) -> String {
        merged
            ? String(interface: LocalizedStringResource("toast.clients.merged", defaultValue: "Profiles merged"))
            : String(interface: LocalizedStringResource(
                "toast.clients.mergeFailed", defaultValue: "Couldn't merge the profiles"
            ))
    }

    func dismissError() {
        errorMessage = nil
    }

    private func fail() {
        isLoading = false
        errorMessage = String(interface: LocalizedStringResource("clientMerge.error.load"))
    }
}
