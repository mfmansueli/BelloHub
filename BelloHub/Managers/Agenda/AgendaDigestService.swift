//
//  AgendaDigestService.swift
//  BelloHub
//

import Foundation
import Observation

/// What Home, Alerts, Follow-ups and Win back all read: her visits (every one, so "the last visit" of a client is
/// known), her clients, her services and the blocks of the coming days, kept up to date by one observation of the vault
/// (`startListening` / `stopListening`). The rules that turn this into lists (`AgendaDigest`) are pure and live in the
/// screens' support folder; this class only holds the data and says whether it has arrived.
///
/// Read with `@Environment(AgendaDigestService.self)`. It stops and forgets everything when the app locks or she signs
/// out, so no client data stays in memory.
@MainActor
@Observable
final class AgendaDigestService {
    private(set) var appointments: [Appointment] = []
    private(set) var clients: [Client] = []
    /// The clients were read at least once: an empty list before that is "not read yet", not "no clients" (D61's held
    /// new clients are counted only against a list that was read).
    private(set) var hasReadClients = false
    private(set) var services: [Service] = []
    private(set) var blocks: [TimeBlock] = []
    /// Every record reduced to its links and state (`RecordMark`), for "To follow up": completed visits with nothing
    /// written and drafts to finish. No clinical text is held here.
    private(set) var recordMarks: [RecordMark] = []
    /// Every client's treatment plans (D62-9), for the rebook reminders. Their sealed name and notes are read too, so
    /// the queue can say which plan is due; nothing leaves the iPhone.
    private(set) var sessionPlans: [SessionPlan] = []
    /// True until the visits have arrived once.
    private(set) var isLoading = true
    private(set) var errorMessage: String?

    private let appointmentService: AppointmentService
    private let timeBlocks: TimeBlockService
    private let vault: VaultService
    private let now: @Sendable () -> Date
    private let listeners = TaskBag()
    private var isListening = false

    init(
        appointments: AppointmentService, timeBlocks: TimeBlockService, vault: VaultService,
        now: @escaping @Sendable () -> Date = { Date() }
    ) {
        appointmentService = appointments
        self.timeBlocks = timeBlocks
        self.vault = vault
        self.now = now
    }

    // MARK: - Listening

    /// Starts watching the vault. Safe to call again (a screen appearing, a retry): it only starts what is not running.
    func startListening() {
        guard !isListening else { return }
        guard vault.isAvailable, let repository = vault.repository else {
            errorMessage = String(interface: LocalizedStringResource(
                "calendar.error.unavailable",
                defaultValue: "Couldn't open your calendar. Unlock your iPhone and try again."
            ))
            isLoading = false
            return
        }
        isListening = true
        errorMessage = nil
        let moment = now()
        // Every visit ever made through a year ahead: the follow-up rules need each client's last completed visit.
        let history = DateInterval(start: Date(timeIntervalSince1970: 0), end: moment.addingTimeInterval(366 * 86_400))
        let nearby = DateInterval(start: moment.addingTimeInterval(-86_400), end: moment.addingTimeInterval(9 * 86_400))
        let visits = appointmentService.stream(in: history)
        let closed = timeBlocks.stream(in: nearby)
        let people = repository.clients()
        listeners.add([
            Task { [weak self] in
                for await list in visits {
                    guard let self, !Task.isCancelled else { return }
                    appointments = list
                    isLoading = false
                }
            },
            Task { [weak self] in
                for await list in closed {
                    guard let self, !Task.isCancelled else { return }
                    blocks = list
                }
            },
            Task { [weak self] in
                for await list in people {
                    guard let self, !Task.isCancelled else { return }
                    clients = list
                    hasReadClients = true
                    // The clients stream fires on every vault change, so a record saved anywhere is seen here too.
                    await loadRecordMarks()
                }
            },
            Task { [weak self] in
                await self?.loadServices()
            }
        ])
    }

    /// Stops watching and forgets what was loaded.
    func stopListening() {
        listeners.cancelAll()
        isListening = false
        appointments = []
        clients = []
        hasReadClients = false
        services = []
        blocks = []
        recordMarks = []
        sessionPlans = []
        isLoading = true
        errorMessage = nil
    }

    /// Reads the services again and restarts the observation if it stopped (pull to refresh, "Try again").
    func refresh() async {
        if !isListening { startListening() }
        await loadServices()
        await loadRecordMarks()
    }

    // MARK: - Private

    /// The records' marks and the plans: both change when a visit is written or a plan saved, and both arrive with the
    /// clients stream.
    private func loadRecordMarks() async {
        guard let repository = vault.repository else { return }
        if let marks = try? await repository.recordMarks() { recordMarks = marks }
        if let plans = try? await repository.allSessionPlans() { sessionPlans = plans }
    }

    private func loadServices() async {
        guard let repository = vault.repository else { return }
        if let list = try? await repository.services() { services = list }
    }
}
