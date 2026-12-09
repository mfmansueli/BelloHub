//
//  ClientProfileViewModel.swift
//  BelloHub
//

import Foundation
import Observation

/// State and actions of one client's record (4.1): it watches the vault and rebuilds the snapshot
/// (`ClientProfileBuilder`) and the visit timeline (`ClientTimelineBuilder`) when anything changes, so an edit, a new
/// appointment or a saved visit shows at once. Its own actions are the call and the record section she is looking at.
@MainActor
@Observable
final class ClientProfileViewModel {
    let clientID: UUID
    private(set) var snapshot: ClientProfileSnapshot?
    /// Her visits, pending records and bookings that did not happen, newest first.
    private(set) var timeline: ClientTimeline = .empty
    /// Her treatments in sessions, for the sessions rows of Photos (D143j).
    private(set) var photoSessions: [PhotoSessionSeries] = []
    /// "Suggested return by …" under the record's buttons (D142c); nil without a visit or a return interval.
    private(set) var suggestedReturn: Date?
    /// The part of the record on screen; History opens first.
    var section: ClientRecordSection = .history
    /// The field of About she just made or filled in, marked while the record is open.
    var highlightedField: String?
    /// The History chip she chose (D128).
    var timelineFilter: RecordTimelineFilter = .all
    /// She came from "Para ver" with several new things: History shows them first until she picks a chip.
    private(set) var showsNewFirst = false
    /// Grows each time she asks for the new things, so the record scrolls to History again.
    private(set) var newFirstRequests = 0
    private(set) var isLoading = true
    /// She was merged into another profile or deleted while this screen was open.
    private(set) var isMissing = false
    private(set) var errorMessage: String?
    /// The phone could not place the call (an iPhone without a SIM, the simulator): the screen says so.
    private(set) var callFailed = false
    /// The answers this client sent to her own forms, newest first (FORMS-C).
    private(set) var formResponses: [FormResponse] = []

    let vault: VaultService
    private let profile: ProfileService
    private let phone: any PhoneLaunching
    private let now: @Sendable () -> Date
    private let listeners = TaskBag()
    private var isReloading = false
    private var needsReload = false
    /// Decrypted thumbnails, kept only while the record is open. A thumbnail is small (about 20 KB), so even a long
    /// record holds a few megabytes at most; full images are never loaded here.
    private var thumbnails: [UUID: Data] = [:]
    /// Full images for a comparison, only the last few (`PhotoMemoryCache`).
    private var fullImages = PhotoMemoryCache()

    init(
        clientID: UUID,
        vault: VaultService,
        profile: ProfileService,
        phone: any PhoneLaunching = PhoneLauncher(),
        now: @escaping @Sendable () -> Date = { Date() }
    ) {
        self.clientID = clientID
        self.vault = vault
        self.profile = profile
        self.phone = phone
        self.now = now
    }

    // MARK: - Derived

    var tagsByID: [UUID: Tag] {
        Dictionary(profile.tags.map { ($0.id, $0) }, uniquingKeysWith: { first, _ in first })
    }

    var chips: [ClientProfileChip] {
        snapshot.map { ClientProfileChip.chips(for: $0.client, habits: $0.habits, tagsByID: tagsByID) } ?? []
    }

    /// There is a number to call.
    var canCall: Bool {
        snapshot?.client.phoneE164.flatMap(PhoneLauncher.telURL(forE164:)) != nil
    }

    /// Opens the visit flow for a visit with no appointment (a walk-in, an old visit she is writing now).
    var newVisitRequest: TreatmentFlowRequest {
        TreatmentFlowRequest(clientID: clientID)
    }

    /// Opens the visit flow for a completed appointment that has no record yet. If a record appeared meanwhile, the
    /// flow opens that one (`RecordForAppointment`), so this never makes a second record for the appointment.
    func pendingRecordRequest(for appointment: Appointment) -> TreatmentFlowRequest {
        TreatmentFlowRequest(clientID: clientID, appointmentID: appointment.id, serviceID: appointment.serviceID)
    }

    /// Continues a draft where she left it.
    func continueRequest(for visit: VisitSummary) -> TreatmentFlowRequest {
        TreatmentFlowRequest(clientID: clientID, appointmentID: visit.record.appointmentID,
                             serviceID: visit.record.serviceID, recordID: visit.record.id)
    }

    /// A photo's full image, for a comparison. Only the last few stay in memory.
    func fullPhoto(for photo: Photo) async -> PhotoData? {
        if let cached = fullImages.photo(photo.id) { return cached }
        guard let repository = vault.repository, let data = try? await repository.photoData(id: photo.id) else {
            return nil
        }
        fullImages.store(data, for: photo.id)
        return data
    }

    /// The thumbnail of a photo, decrypted on first use and kept while the record is open.
    func thumbnail(for photo: Photo) async -> Data? {
        if let cached = thumbnails[photo.id] { return cached }
        guard let repository = vault.repository,
              let data = try? await repository.photoThumbnail(id: photo.id) else { return nil }
        thumbnails[photo.id] = data
        return data
    }

    // MARK: - History (D128)

    /// The check-ins about this client still waiting in Alerts (sure matches only).
    func waitingCheckins(in messages: [MailboxMessage]) -> [MailboxMessage] {
        messages.filter { message in
            guard message.match?.clientID == clientID, case .checkin = message.content else { return false }
            return true
        }
    }

    /// What arrived and she has not looked at yet, newest first ("Para ver").
    func news(messages: [MailboxMessage], imports: [HealthFormImport]) -> [ClientNewsItem] {
        ClientNews.items(
            clientID: clientID, messages: messages, imports: imports, answers: ClientFormAnswers.news(formResponses)
        )
    }

    /// The single History: every line, from the vault and from what is waiting in the mailbox.
    func timelineItems(
        messages: [MailboxMessage], imports: [HealthFormImport], answers: [ClientFormAnswerLine] = [],
        links: [ClientFormLinkStatus] = []
    ) -> [RecordTimelineItem] {
        let own = imports.filter { $0.clientID == clientID }
        return RecordTimelineBuilder.items(.init(
            timeline: timeline, checkins: snapshot?.checkins ?? [], waitingCheckins: waitingCheckins(in: messages),
            forms: snapshot?.forms ?? [], newFormIDs: Set(own.map(\.formID)),
            formArrivals: Dictionary(own.map { ($0.formID, $0.at) }, uniquingKeysWith: { first, _ in first }),
            answers: answers, newAnswerIDs: newAnswerIDs, links: links,
            changes: changes, firstName: snapshot?.client.firstName ?? "",
            clientSent: ClientSentLines.make(
                photos: timeline.photos, files: snapshot?.files ?? [], calendar: calendar
            ),
            signedConsents: (snapshot?.consents ?? []).filter { $0.source.isSignedByClient && $0.isSigned }
        ))
    }

    /// Her client fields on this record ("O que lembrar"), with this client's answers.
    var fieldRows: [ClientFieldRows.Row] {
        guard let client = snapshot?.client else { return [] }
        return ClientFieldRows.rows(client: client, template: profile.template, professions: professions)
    }

    /// Her visits so far, for the summary on top (`BeforeVisitSummary`).
    var visitsSoFar: BeforeVisitSummary.Visits {
        BeforeVisitSummary.Visits(
            previousVisit: timeline.visits.first { !$0.record.isDraft }, lastBooking: timeline.pendingRecords.first
        )
    }

    /// "Para ver" with several things: History, every line, the new ones first.
    func showNewFirst() {
        section = .history
        timelineFilter = .all
        showsNewFirst = true
        newFirstRequests += 1
    }

    /// She picked a chip herself: the usual order again.
    func chooseFilter(_ filter: RecordTimelineFilter) {
        timelineFilter = filter
        showsNewFirst = false
    }

    private var professions: [ProfessionID] { profile.profile?.professions ?? [] }

    // MARK: - Listening

    /// Starts watching the vault. Safe to call again: a running watch is kept.
    func startListening() {
        guard listeners.isEmpty else { return }
        guard let repository = vault.repository else { return fail() }
        listeners.add([
            Task { [weak self] in
                await self?.reload()
                for await _ in repository.clients() {
                    guard let self, !Task.isCancelled else { return }
                    await self.reload()
                }
            },
            Task { [weak self] in
                for await _ in repository.appointments(in: DateInterval(start: .distantPast, end: .distantFuture)) {
                    guard let self, !Task.isCancelled else { return }
                    await self.reload()
                }
            }
        ])
    }

    func stopListening() {
        listeners.cancelAll()
        snapshot = nil
        timeline = .empty
        photoSessions = []
        formResponses = []
        showsNewFirst = false
        thumbnails = [:]
        fullImages = PhotoMemoryCache()
        isLoading = true
        isMissing = false
        errorMessage = nil
        callFailed = false
    }

    // MARK: - Actions

    /// Fire-and-forget entry point for the retry button (CLAUDE.md section 2).
    func refresh() {
        Task { await refreshAsync() }
    }

    /// For `.refreshable`.
    func refreshAsync() async {
        await reload()
    }

    func call() {
        Task { await callAsync() }
    }

    func callAsync() async {
        guard let number = snapshot?.client.phoneE164 else { return }
        callFailed = !(await phone.call(number))
    }

    func dismissCallFailure() {
        callFailed = false
    }

    // MARK: - Private

    /// One reload at a time; a change that arrives while one runs asks for exactly one more, so the screen always ends
    /// on the latest state without queueing a reload per emission.
    func reload() async {
        if isReloading {
            needsReload = true
            return
        }
        isReloading = true
        defer { isReloading = false }
        repeat {
            needsReload = false
            await performReload()
        } while needsReload
    }

    private func performReload() async {
        guard let repository = vault.repository else { return fail() }
        do {
            guard let client = try await repository.client(id: clientID) else {
                snapshot = nil
                isMissing = true
                isLoading = false
                return
            }
            let appointments = try await repository.appointments(for: clientID)
            let records = try await repository.records(for: clientID)
            let input = ClientProfileBuilder.Input(
                client: client,
                appointments: appointments,
                plans: try await repository.sessionPlans(for: clientID),
                marks: records.map(RecordMark.init),
                forms: try await repository.healthForms(for: clientID),
                consents: try await repository.consents(for: clientID),
                checkins: try await repository.checkins(for: clientID),
                // Files only add History lines: one that cannot be read never blanks the record.
                files: (try? await repository.clientFiles(for: clientID)) ?? []
            )
            let moment = now()
            snapshot = ClientProfileBuilder.make(input, now: moment, calendar: calendar)
            suggestedReturn = await returnDate(repository, appointments: appointments, marks: input.marks)
            // A failure to read her forms' answers must not blank the record: it shows the rest.
            formResponses = (try? await repository.formResponses(for: clientID)) ?? formResponses
            timeline = ClientTimelineBuilder.make(
                try await timelineInput(repository, records: records, appointments: appointments), now: moment,
                list: formatters.list
            )
            photoSessions = PhotoSessionRules.series(
                visits: timeline.visits, plans: input.plans, appointments: appointments
            )
            isMissing = false
            errorMessage = nil
            isLoading = false
        } catch {
            fail()
        }
    }

    /// Everything of hers the timeline groups: records with their corrections, photos (metadata only) and incidents.
    private func timelineInput(
        _ repository: any ClientRecordRepository, records: [TreatmentRecord], appointments: [Appointment]
    ) async throws -> ClientTimelineBuilder.Input {
        var corrections: [RecordCorrection] = []
        for record in records where !record.isDraft {
            corrections += try await repository.corrections(for: record.id)
        }
        return ClientTimelineBuilder.Input(
            records: records, corrections: corrections, appointments: appointments,
            photos: try await repository.photos(for: clientID), incidents: try await repository.incidents(for: clientID)
        )
    }

    private func fail() {
        isLoading = false
        errorMessage = String(interface: LocalizedStringResource("clientProfile.error.message"))
    }
}

extension ClientProfileViewModel {
    /// For the timeline's summaries, in the language of the interface.
    private var formatters: Formatters {
        Formatters(locale: InterfaceLocale.current, timeZone: calendar.timeZone,
                   currencyCode: profile.profile?.currencyCode ?? "USD")
    }

    private var calendar: Calendar {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = profile.profile.flatMap { TimeZone(identifier: $0.timeZoneID) } ?? .current
        return calendar
    }

    /// "Suggested return by …" (D142c). Without her services the line still follows the "Come back in" she chose on
    /// the visit.
    private func returnDate(
        _ repository: any ClientRecordRepository, appointments: [Appointment], marks: [RecordMark]
    ) async -> Date? {
        FollowUpPlanner.suggestedReturn(
            appointments: appointments, marks: marks, services: (try? await repository.services()) ?? [],
            calendar: calendar
        )
    }
}
