//
//  TagsViewModel.swift
//  BelloHub
//

import Foundation
import Observation

/// State and actions of the Client tags screen (6.12): the list with how many clients carry each tag, and add, rename,
/// recolor, reorder and delete. Reads and writes go through `ProfileService`, which owns the tags every screen reads.
@MainActor
@Observable
final class TagsViewModel {
    /// The list as the screen shows it. A copy of `ProfileService.tags` that a drag reorders at once, so the row does
    /// not snap back while the new order is being written; every other change waits for the vault to confirm.
    private(set) var tags: [Tag]
    private(set) var isLoading = false
    private(set) var hasLoaded = false
    /// The list or the counts could not be read; the screen shows this with a retry.
    private(set) var errorMessage: String?
    /// A change could not be saved; the screen shows it above the list and the list stays as it was.
    private(set) var saveErrorMessage: String?
    private(set) var clientCounts: [UUID: Int] = [:]
    /// "Same tag twice" (D211): the copies she chose to keep apart, so the offer comes once.
    private(set) var keptDuplicateKeys: Set<String> = []

    private let profile: ProfileService
    private let clients: (any ClientRepository)?
    /// What she just did, said once (docs/plans/toasts.md S63); nil in previews and in tests that do not look.
    private let toasts: ToastService?
    private let makeID: @Sendable () -> UUID
    /// Where two copies of a tag become one (D211); nil where the screen does not offer it.
    private let merger: (any DuplicateMergeRepository)?
    private let keptDuplicates: KeptDuplicates

    init(
        profile: ProfileService,
        clients: (any ClientRepository)?,
        toasts: ToastService? = nil,
        merger: (any DuplicateMergeRepository)? = nil,
        keptDuplicates: KeptDuplicates = KeptDuplicates(),
        makeID: @escaping @Sendable () -> UUID = { UUID() }
    ) {
        self.profile = profile
        self.clients = clients
        self.toasts = toasts
        self.merger = merger
        self.keptDuplicates = keptDuplicates
        self.makeID = makeID
        self.tags = profile.tags
        keptDuplicateKeys = keptDuplicates.keys
    }

    // MARK: - Reading

    /// Whether the list is empty and nothing is wrong: the screen shows its empty state with the next action.
    var showsEmptyState: Bool { hasLoaded && errorMessage == nil && tags.isEmpty }

    /// Whether to draw placeholder rows: the first read is running and there is nothing to show yet.
    var showsSkeleton: Bool { isLoading && !hasLoaded && tags.isEmpty }

    /// What she calls the people she serves, for "2 clientes".
    var clientTerm: ClientTerm { profile.clientTerm }

    /// How many clients carry `tag`, or nil while that is not known.
    func clientCount(for tag: Tag) -> Int? { clientCounts[tag.id] }

    func checkName(_ raw: String, editing id: UUID? = nil) -> TagNameCheck {
        TagRules.check(raw, among: tags, editing: id)
    }

    /// The color a new tag starts with.
    var suggestedColor: TagColor { TagRules.suggestedColor(among: tags) }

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
        do {
            try await profile.reloadTags()
            guard let clients else { throw VaultRepositoryError.unavailable }
            let everyone = try await clients.allClients()
            tags = profile.tags
            clientCounts = TagUsage.counts(tags: tags, clients: everyone)
        } catch {
            errorMessage = String(interface: LocalizedStringResource(
                "tags.error.load",
                defaultValue: "Couldn't open your tags. Unlock your iPhone and try again."
            ))
        }
    }

    func dismissSaveError() {
        saveErrorMessage = nil
    }

    // MARK: - Editing

    /// Adds a tag, or applies the new name and color to the one being edited. Returns whether it was saved; a name that
    /// is not accepted returns false without touching anything (the sheet shows why while she types). The sheet closes
    /// on success, so the list beneath says it (S63); on failure the sheet stays open with the notice.
    @discardableResult
    func save(name: String, color: TagColor, editing tag: Tag?) async -> Bool {
        let result: Tag?
        if let tag {
            result = TagRules.updating(tag, name: name, color: color, among: tags)
        } else {
            result = TagRules.makeTag(name: name, color: color, among: tags, makeID: makeID)
        }
        guard let result else { return false }
        saveErrorMessage = nil
        do {
            try await profile.saveTag(result)
            tags = profile.tags
            if clientCounts[result.id] == nil { clientCounts[result.id] = 0 }
            toasts?.showOnReturn(TagsToast.saved.message)
            return true
        } catch {
            saveErrorMessage = Self.saveFailure
            return false
        }
    }

    /// Deletes a tag and takes it off every client that has it. Returns whether it was deleted. Always confirmed first
    /// (the dialog says who loses it), so the toast has no Undo (S63).
    @discardableResult
    func delete(_ tag: Tag) async -> Bool {
        saveErrorMessage = nil
        do {
            try await profile.deleteTag(id: tag.id)
            tags = profile.tags
            clientCounts[tag.id] = nil
            toasts?.showOnReturn(TagsToast.deleted.message)
            return true
        } catch {
            saveErrorMessage = Self.saveFailure
            return false
        }
    }

    /// Entry point for the drag handles; `moveAsync` is what tests await.
    func move(from source: IndexSet, to destination: Int) {
        Task { await moveAsync(from: source, to: destination) }
    }

    func moveAsync(from source: IndexSet, to destination: Int) async {
        let before = tags
        let after = TagRules.moving(before, from: source, to: destination)
        let changed = TagRules.changed(from: before, to: after)
        guard !changed.isEmpty else { return }
        tags = after
        saveErrorMessage = nil
        do {
            try await profile.saveTags(changed)
        } catch {
            tags = before
            saveErrorMessage = Self.saveFailure
        }
    }

    // MARK: - Same tag twice

    /// The groups to offer (D211): not while the list is loading or failed, and not the ones she kept apart.
    var duplicateGroups: [DuplicateGroup<Tag>] {
        guard merger != nil, hasLoaded, errorMessage == nil else { return [] }
        return TagDuplicateRules.groups(in: tags).filter { !keptDuplicateKeys.contains($0.key) }
    }

    /// "Regular, VIP": the names the line and the dialog say.
    var duplicateNames: String {
        duplicateGroups.map(\.kept.name).formatted(.list(type: .and))
    }

    /// Entry point for the dialog's Merge; `mergeDuplicatesAsync` is what tests await.
    func mergeDuplicates() {
        Task { await mergeDuplicatesAsync() }
    }

    /// Gives every client with a copy the tag that stays, deletes the copies, then reads the list and counts again.
    func mergeDuplicatesAsync() async {
        guard let merger else { return }
        let groups = duplicateGroups
        guard !groups.isEmpty else { return }
        saveErrorMessage = nil
        do {
            for group in groups {
                for extra in group.extras { try await merger.mergeTag(extra.id, into: group.kept.id) }
            }
            await loadAsync()
            toasts?.show(TagsToast.merged.message)
        } catch {
            await loadAsync()
            saveErrorMessage = Self.saveFailure
        }
    }

    /// "Keep both": the copies on screen now are not offered again.
    func keepDuplicates() {
        let keys = duplicateGroups.map(\.key)
        keptDuplicates.keep(keys)
        keptDuplicateKeys.formUnion(keys)
    }

    private static var saveFailure: String {
        String(interface: LocalizedStringResource(
            "tags.error.save",
            defaultValue: "Couldn't save this change. Check your iPhone's storage and try again."
        ))
    }
}
