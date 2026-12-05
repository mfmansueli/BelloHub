//
//  ClientKnowledgeViewModel.swift
//  BelloHub
//

import Foundation
import Observation

/// State and actions of "client knowledge" (4.4): the lists she keeps about a client (allergies,
/// sensitivities, preferences, recurring requests).
/// Nothing is saved until Done, which goes through the registration gate like every client write (it returns
/// `updated` and never counts). An entry handed over and not added yet (`pending`) is added by Done rather than lost.
@MainActor
@Observable
final class ClientKnowledgeViewModel {
    let clientID: UUID
    private(set) var original: Client?
    private(set) var isLoading = true
    private(set) var isMissing = false
    private(set) var isSaving = false
    private(set) var errorMessage: String?
    private(set) var isFinished = false
    private(set) var lists: [KnowledgeSection: [String]] = [:]
    /// What is given for a list and not added yet. The screen has no typed field: its words come from the pushed list.
    var pending: [KnowledgeSection: String] = [:]
    /// The last "add" that was refused because the list already says it, for the screen to point at.
    private(set) var duplicateIn: KnowledgeSection?

    private let registrar: any ClientRegistering
    private let vault: VaultService
    private let toasts: ToastService?

    init(clientID: UUID, registrar: any ClientRegistering, vault: VaultService, toasts: ToastService? = nil) {
        self.clientID = clientID
        self.registrar = registrar
        self.vault = vault
        self.toasts = toasts
    }

    // MARK: - Derived

    func entries(in section: KnowledgeSection) -> [String] { lists[section] ?? [] }

    /// Her first name for the sentence under the title: "What you want to remember about Ana".
    var firstName: String {
        original?.name.split(separator: " ").first.map(String.init) ?? ""
    }

    /// Something changed, including an entry not added yet or a fixed one: the "discard changes?" question.
    var isDirty: Bool {
        guard let original else { return false }
        return !pendingEntries.isEmpty
            || KnowledgeSection.allCases.contains {
                KnowledgeListRules.normalized(entries(in: $0)) != $0.entries(of: original)
            }
    }

    // MARK: - Loading

    func load() async {
        guard let repository = vault.repository else { return fail() }
        do {
            guard let client = try await repository.client(id: clientID) else {
                isMissing = true
                isLoading = false
                return
            }
            original = client
            lists = Dictionary(uniqueKeysWithValues: KnowledgeSection.allCases.map { ($0, $0.entries(of: client)) })
            isLoading = false
        } catch {
            fail()
        }
    }

    /// Fire-and-forget entry point for the retry button after a failed load.
    func retry() {
        isLoading = true
        errorMessage = nil
        Task { await load() }
    }

    // MARK: - Editing

    /// Adds what `pending` holds for `section`, if it says something new.
    func add(to section: KnowledgeSection) {
        switch KnowledgeListRules.adding(pending[section] ?? "", to: entries(in: section)) {
        case .added(let updated):
            lists[section] = updated
            pending[section] = ""
            duplicateIn = nil
        case .empty:
            pending[section] = ""
        case .duplicate:
            duplicateIn = section
        }
    }

    /// Adds a word she just created in the add sheet to `section`; the same words already there are not repeated.
    func add(_ entry: String, to section: KnowledgeSection) {
        if case .added(let updated) = KnowledgeListRules.adding(entry, to: entries(in: section)) {
            lists[section] = updated
            duplicateIn = nil
        }
    }

    /// The ticks of the pushed list of `section` changed (D108): unticked words leave the list, ticked ones join it at
    /// the end (`KnowledgeChoice`).
    func choose(_ chosen: Set<String>, among options: [String], in section: KnowledgeSection) {
        lists[section] = KnowledgeChoice.applying(chosen, among: options, to: entries(in: section))
        duplicateIn = nil
    }

    /// One of her saved words was deleted from the pushed list of `section` (owner, 2026-11-28): it leaves this
    /// client's list too (`KnowledgeChoice.removing`). Done saves that; Cancel brings it back.
    func savedWordDeleted(_ word: String, in section: KnowledgeSection) {
        lists[section] = KnowledgeChoice.removing(word, from: entries(in: section))
        duplicateIn = nil
    }

    /// She renamed one of her saved words from the pushed list: this client's entry follows
    /// (`KnowledgeChoice.renaming`).
    func savedWordRenamed(from old: String, to new: String, in section: KnowledgeSection) {
        lists[section] = KnowledgeChoice.renaming(old, to: new, in: entries(in: section))
    }

    /// She fixed an entry in place (CLI-17). Kept as typed while she edits; Done trims it and drops it if emptied or
    /// now saying the same as another entry.
    func edit(_ text: String, at index: Int, in section: KnowledgeSection) {
        var list = entries(in: section)
        guard list.indices.contains(index) else { return }
        list[index] = text
        lists[section] = list
    }

    func remove(at offsets: IndexSet, from section: KnowledgeSection) {
        lists[section] = KnowledgeListRules.removing(offsets, from: entries(in: section))
    }

    func move(from source: IndexSet, to destination: Int, in section: KnowledgeSection) {
        lists[section] = KnowledgeListRules.moving(source, to: destination, in: entries(in: section))
    }

    // MARK: - Saving

    /// Fire-and-forget entry point for Done (CLAUDE.md section 2).
    func done() {
        Task { await doneAsync() }
    }

    func doneAsync() async {
        guard !isSaving, original != nil else { return }
        isSaving = true
        errorMessage = nil
        defer { isSaving = false }
        // Read again first: only the lists are this screen's, the note and her fields may have changed meanwhile. A
        // failed read never saves the older copy over them.
        guard var client = try? await vault.repository?.client(id: clientID) else {
            errorMessage = String(interface: LocalizedStringResource("clientKnowledge.error.save"))
            return
        }
        for section in KnowledgeSection.allCases where !(pending[section] ?? "").isEmpty { add(to: section) }
        for section in KnowledgeSection.allCases {
            lists[section] = KnowledgeListRules.normalized(entries(in: section))
            section.setEntries(entries(in: section), on: &client)
        }
        do {
            switch try await registrar.register(client) {
            case .updated, .registered:
                // Done pops back to the record, which does not show the lists: the toast says it was kept (C16).
                toasts?.show(Self.savedText)
                isFinished = true
            case .duplicate, .needsSubscription: errorMessage = String(interface: LocalizedStringResource(
                "clientKnowledge.error.save"
            ))
            }
        } catch {
            errorMessage = String(interface: LocalizedStringResource("clientKnowledge.error.save"))
        }
    }

    func dismissError() {
        errorMessage = nil
    }

    /// "Save it for next time" in the add sheet: the entry is in the list either way; only the catalog copy can fail,
    /// and then the toast says so (C18), because the sheet that asked is already gone.
    func saveOption(_ name: String, to context: OptionContext, in options: OptionCatalogService) {
        Task {
            do {
                _ = try await options.add(name, to: context)
            } catch {
                toasts?.show(Self.optionFailedText, kind: .problem)
            }
        }
    }

    static var savedText: String {
        String(interface: LocalizedStringResource("toast.clients.saved", defaultValue: "Saved"))
    }

    static var optionFailedText: String {
        String(interface: LocalizedStringResource(
            "toast.clients.optionFailed", defaultValue: "Couldn't save it for next time"
        ))
    }

    // MARK: - Private

    private var pendingEntries: [String] {
        pending.values.filter { !$0.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty }
    }

    private func fail() {
        isLoading = false
        errorMessage = String(interface: LocalizedStringResource("clientKnowledge.error.load"))
    }
}
