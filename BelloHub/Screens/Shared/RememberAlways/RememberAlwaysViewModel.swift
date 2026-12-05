//
//  RememberAlwaysViewModel.swift
//  BelloHub
//

import Foundation
import Observation

/// "Always remember", after a visit: one tap writes a dated line in About, the next one takes it out. Only the client
/// is written; a failure never touches the visit, which is already saved.
@MainActor
@Observable
final class RememberAlwaysViewModel {
    /// What she was doing when a write failed, for Try again.
    enum Attempt: Equatable {
        case add(line: String, candidateID: String?)
        case remove(lineID: UUID)
    }

    let recordID: UUID
    private(set) var client: Client?
    private(set) var candidates: [RememberCandidate] = []
    /// The lines written from here, by the candidate they came from (her own words have no candidate).
    private(set) var written: [String: UUID] = [:]
    /// The line the last tap wrote; nil once undone.
    private(set) var lastLine: RememberedLine?
    private(set) var failed: Attempt?
    private(set) var isWorking = false
    /// The visit or the client could not be read: said with Try again, never as if there were nothing to remember.
    private(set) var loadFailed = false

    private var since = Date()
    private let repository: (any ClientRecordRepository)?
    private let toasts: ToastService?
    private let locale: Locale
    private let formatters: Formatters
    private let makeID: @Sendable () -> UUID

    init(
        recordID: UUID, repository: (any ClientRecordRepository)?, formatters: Formatters, locale: Locale,
        toasts: ToastService? = nil, makeID: @escaping @Sendable () -> UUID = { UUID() }
    ) {
        self.recordID = recordID
        self.repository = repository
        self.formatters = formatters
        self.locale = locale
        self.toasts = toasts
        self.makeID = makeID
    }

    // MARK: - Derived

    func isRemembered(_ candidate: RememberCandidate) -> Bool { written[candidate.id] != nil }

    // MARK: - Loading

    /// Reads the visit and the client once. The chips do not move while she chooses; the next time, what About already
    /// says is not offered.
    func load() async {
        guard client == nil else { return }
        do {
            guard let repository else { throw VaultRepositoryError.unavailable }
            // Both gone (deleted on her other iPhone): nothing to remember, and nothing failed.
            guard let record = try await repository.record(id: recordID),
                  let loaded = try await repository.client(id: record.clientID) else { return loadFailed = false }
            let values = RecordCurrentValues(
                record: record, corrections: try await repository.corrections(for: recordID)
            )
            var booking: [UUID: Appointment] = [:]
            if let id = record.appointmentID, let appointment = try await repository.appointment(id: id) {
                booking[id] = appointment
            }
            since = values.visitDate(appointments: booking).date
            client = loaded
            candidates = RememberCandidates.make(values: values, client: loaded, locale: locale) { entry in
                RecordEntryText.text(entry, formatters: formatters, locale: locale)
            }
            loadFailed = false
        } catch {
            loadFailed = true
        }
    }

    func reload() {
        Task { await load() }
    }

    // MARK: - Actions

    func tap(_ candidate: RememberCandidate) {
        Task { await tapAsync(candidate) }
    }

    /// Remembers it, or takes it out when it is already chosen.
    func tapAsync(_ candidate: RememberCandidate) async {
        if let lineID = written[candidate.id] {
            await perform(.remove(lineID: lineID))
        } else {
            await perform(.add(line: candidate.line, candidateID: candidate.id))
        }
    }

    /// Her own words. True once the vault holds the line: the sheet that asks stays open until then.
    func write(_ text: String) async -> Bool {
        await perform(.add(line: text, candidateID: nil))
    }

    func undo() {
        Task { await undoAsync() }
    }

    func undoAsync() async {
        guard let lastLine else { return }
        await perform(.remove(lineID: lastLine.id))
    }

    func retry() {
        guard let failed else { return }
        Task { await perform(failed) }
    }

    /// The sheet closed without trying again: the words she typed stay hers, and nothing is said any more.
    func dismissFailure() { failed = nil }

    // MARK: - Private

    @discardableResult
    private func perform(_ attempt: Attempt) async -> Bool {
        guard !isWorking, let repository, let clientID = client?.id else { return false }
        isWorking = true
        defer { isWorking = false }
        do {
            // Read again first, so a line never writes back an older copy of what another screen changed.
            guard let fresh = try await repository.client(id: clientID) else { throw VaultRepositoryError.unavailable }
            switch attempt {
            case .add(let text, let candidateID): try await add(text, candidateID: candidateID, to: fresh, repository)
            case .remove(let lineID): try await remove(lineID, from: fresh, repository)
            }
            failed = nil
            return true
        } catch {
            failed = attempt
            return false
        }
    }

    private func add(
        _ text: String, candidateID: String?, to fresh: Client, _ repository: any ClientRecordRepository
    ) async throws {
        let id = makeID()
        let changed = RememberedLines.adding(text, since: since, recordID: recordID, id: id, to: fresh)
        if changed != fresh { try await repository.save(changed) }
        client = changed
        lastLine = changed.rememberedLines?.first { $0.id == id }
        if let candidateID, lastLine != nil { written[candidateID] = id }
        toasts?.announce(ClientRecordToast.remembered.message, haptic: true)
    }

    private func remove(_ lineID: UUID, from fresh: Client, _ repository: any ClientRecordRepository) async throws {
        if let line = fresh.rememberedLines?.first(where: { $0.id == lineID }) {
            let changed = RememberedLines.removing(.line(line), from: fresh)
            try await repository.save(changed)
            client = changed
        }
        written = written.filter { $0.value != lineID }
        if lastLine?.id == lineID { lastLine = nil }
        toasts?.show(ClientRecordToast.forgotten.message)
    }
}
