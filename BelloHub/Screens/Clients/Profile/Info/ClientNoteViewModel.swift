//
//  ClientNoteViewModel.swift
//  BelloHub
//

import Foundation
import Observation

/// The lines of a client's note (14E, 14F): each one corrected in place, taken out with Undo, or a new one written.
/// Removing is kept at once; corrections wait for Save, which stays open until the vault has them.
@MainActor
@Observable
final class ClientNoteViewModel {
    let clientID: UUID
    private(set) var items: [RememberedLines.Item] = []
    /// What she typed over each line, by item.
    var texts: [String: String] = [:]
    /// The new line; nil until she asks for one.
    var newLine: String?
    private(set) var isLoaded = false
    private(set) var isSaving = false
    private(set) var hasFailed = false

    private let repository: (any ClientRecordRepository)?
    private let toasts: ToastService?
    private let now: @Sendable () -> Date
    private let makeID: @Sendable () -> UUID

    init(
        clientID: UUID, repository: (any ClientRecordRepository)?, toasts: ToastService? = nil,
        now: @escaping @Sendable () -> Date = { Date() }, makeID: @escaping @Sendable () -> UUID = { UUID() }
    ) {
        self.clientID = clientID
        self.repository = repository
        self.toasts = toasts
        self.now = now
        self.makeID = makeID
    }

    // MARK: - Derived

    var isChanged: Bool {
        !Self.cleaned(newLine ?? "").isEmpty || items.contains { Self.cleaned(text(of: $0)) != $0.text }
    }

    func text(of item: RememberedLines.Item) -> String { texts[item.id] ?? item.text }

    // MARK: - Loading

    func load() async {
        guard !isLoaded, let client = try? await repository?.client(id: clientID) else { return }
        show(client)
        // With nothing written yet, the sheet is the place to write.
        if items.isEmpty { newLine = "" }
        isLoaded = true
    }

    // MARK: - Actions

    /// Every correction and the new line, in one write. True once the vault holds them.
    func save() async -> Bool {
        guard !isSaving else { return false }
        guard isChanged else { return true }
        return await write { client in
            var result = client
            for item in items where Self.cleaned(text(of: item)) != item.text {
                result = RememberedLines.setting(item, to: text(of: item), in: result)
            }
            if let newLine {
                result = RememberedLines.adding(newLine, since: now(), id: makeID(), to: result)
            }
            return result
        }
    }

    func remove(_ item: RememberedLines.Item) {
        Task { await removeAsync(item) }
    }

    /// Out at once, with Undo. The visit a line came from is not touched.
    func removeAsync(_ item: RememberedLines.Item) async {
        guard !isSaving else { return }
        var place = 0
        let typed = texts[item.id]
        let removed = await write { client in
            place = RememberedLines.index(of: item, in: client)
            return RememberedLines.removing(item, from: client)
        }
        guard removed else { return }
        // Held until the toast goes: Undo is still there once the sheet is closed, and must still put the line back.
        toasts?.show(ClientRecordToast.removed.message, action: ToastAction(.undo) { [self] in
            Task { await restore(item, at: place, typed: typed) }
        })
    }

    /// Undo: the line back where it was, with what she had typed over it.
    func restore(_ item: RememberedLines.Item, at index: Int, typed: String? = nil) async {
        let restored = await write { RememberedLines.restoring(item, at: index, in: $0) }
        if restored {
            texts[item.id] = typed
        } else {
            // The sheet may be closed by now: the toast says it, with the way to try again.
            hasFailed = false
            let again = ToastAction(.tryAgain) { [self] in
                Task { await restore(item, at: index, typed: typed) }
            }
            toasts?.show(ClientRecordToast.notRestored.message, kind: .problem, action: again)
        }
    }

    // MARK: - Private

    private func write(_ change: (Client) -> Client) async -> Bool {
        isSaving = true
        hasFailed = false
        defer { isSaving = false }
        do {
            // Read again first, so nothing another screen changed is written back.
            guard let repository, let fresh = try await repository.client(id: clientID) else {
                throw VaultRepositoryError.unavailable
            }
            let changed = change(fresh)
            if changed != fresh { try await repository.save(changed) }
            show(changed)
            return true
        } catch {
            hasFailed = true
            return false
        }
    }

    private func show(_ client: Client) {
        items = RememberedLines.items(of: client)
        let kept = Set(items.map(\.id))
        texts = texts.filter { kept.contains($0.key) }
    }

    private static func cleaned(_ text: String) -> String {
        text.trimmingCharacters(in: .whitespacesAndNewlines)
    }
}
