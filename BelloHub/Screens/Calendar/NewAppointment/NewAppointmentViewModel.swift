//  NewAppointmentViewModel.swift
//  BelloHub

import Foundation
import Observation

/// New appointment state: choices, schedule warnings and booking through `AppointmentService`.
/// Occupied times cannot be booked; other warnings remain her decision.
@MainActor
@Observable
final class NewAppointmentViewModel {
    // MARK: - What she chose
    private(set) var clientID: UUID?
    var visitType = VisitType.treatment
    private(set) var serviceID: UUID?
    private(set) var addOnIDs: Set<UUID> = []
    private(set) var guestNames: [String] = []
    /// The day the time is on, as the start of the day in the business time zone.
    private(set) var day: Date
    private(set) var start: Date?
    /// The treatment plan this visit is a session of (D62-9); set from the plan's "Book session", changed in "Part of
    /// a plan" (`NewAppointmentViewModel+Plan`).
    var sessionPlanID: UUID?
    /// The client's running plans; empty hides "Part of a plan".
    var planChoices: [SessionPlanChoice] = []

    // MARK: - What the screen shows
    private(set) var clients: [Client] = []
    /// Her visits of the last months, for the recent-client shortcuts (`RecentClients`); empty if they cannot be read.
    /// Written only by `loadRecentVisits()` (`NewAppointmentViewModel+Clients`).
    var recentVisits: [Appointment] = []
    private(set) var services: [Service] = []
    private(set) var addOns: [AddOn] = []
    private(set) var context = SchedulingContext.empty
    private(set) var isLoading = false
    private(set) var hasLoaded = false
    /// The first read failed; the screen shows this with a retry.
    private(set) var errorMessage: String?
    /// The client's health form and patch tests could not be read, so the warnings about them may be missing.
    private(set) var contextIsIncomplete = false
    private(set) var saveErrorMessage: String?
    private(set) var isSaving = false
    private(set) var didBook = false
    /// The client's exclusive manage link minted when booking if online booking is configured.
    private(set) var exclusiveManageLink: String?
    /// How the last "Send" on the confirmation screen ended; nil before she taps.
    /// Set by `NewAppointmentViewModel+Messages`.
    var confirmationOutcome: MessageService.Outcome?
    /// W07: the visit is booked here, but her booking page does not hold it yet; the confirmation step says so.
    private(set) var pageRegistration: PageRegistration?
    /// What the form held once it was ready, so Cancel asks before dropping her choices (W10).
    var openingChoices: Choices?

    let days: CalendarDays
    let timeZoneID: String
    let appointmentService: AppointmentService
    let bookingSetup: BookingSetupService
    /// Read by `NewAppointmentViewModel+Plan` too.
    let vault: VaultService
    // Internal for the confirmation message (`NewAppointmentViewModel+Messages`).
    let profileService: ProfileService
    let messages: MessageService
    private let clientLinks: ClientLinkService?
    let toasts: ToastService
    private let loader: SchedulingContextLoader
    let now: @Sendable () -> Date
    private var contextGeneration = 0

    init(
        clientID: UUID?, startsAt: Date?, prefill: NewAppointmentPrefill = NewAppointmentPrefill(),
        timeZoneID: String, firstWeekday: Int = 2,
        appointments: AppointmentService, timeBlocks: TimeBlockService, bookingSetup: BookingSetupService,
        vault: VaultService, profileService: ProfileService? = nil, messages: MessageService? = nil,
        clientLinks: ClientLinkService? = nil,
        catalogProvider: any HealthFormCatalogProviding = BundleHealthFormCatalogProvider(),
        localization: AppLocalization = .en, toasts: ToastService = ToastService(),
        now: @escaping @Sendable () -> Date = { Date() }
    ) {
        self.toasts = toasts
        let days = CalendarDays(timeZone: TimeZone(identifier: timeZoneID) ?? .current, firstWeekday: firstWeekday)
        self.days = days
        self.timeZoneID = timeZoneID
        appointmentService = appointments
        self.bookingSetup = bookingSetup
        self.vault = vault
        self.profileService = profileService ?? ProfileService(vault: vault)
        self.messages = messages ?? MessageService(vault: vault)
        self.clientLinks = clientLinks
        loader = SchedulingContextLoader(
            appointments: appointments, timeBlocks: timeBlocks, vault: vault, catalogProvider: catalogProvider,
            localization: localization
        )
        self.now = now
        self.clientID = clientID
        serviceID = prefill.serviceID
        visitType = prefill.visitType
        sessionPlanID = prefill.sessionPlanID
        start = startsAt
        // A plan's suggested day that is already past opens today: the session is due now.
        day = days.start(of: startsAt ?? prefill.day.map { max($0, now()) } ?? now())
    }

    // MARK: - Reading
    /// Her hours, read in the zone this screen cuts its days in: a day chosen here gets that day's hours even when
    /// they were saved in another zone (`AvailabilitySettings.inTimeZone`).
    var availability: AvailabilitySettings { bookingSetup.availability.inTimeZone(days.calendar.timeZone) }

    var selectedClient: Client? { clients.first { $0.id == clientID } }
    var selectedService: Service? { services.first { $0.id == serviceID } }

    static let maximumGuests = 4

    var chosenAddOns: [AddOn] { addOns.filter { addOnIDs.contains($0.id) } }

    var totalMinutes: Int {
        guard let service = selectedService else { return 0 }
        return VisitDuration.totalMinutes(
            serviceMinutes: service.durationMinutes, addOnMinutes: chosenAddOns.map(\.minutes),
            guests: guestNames.count
        )
    }

    var endsAt: Date? {
        start.map { $0.addingTimeInterval(TimeInterval(totalMinutes * 60)) }
    }

    var exceedsMaximumDuration: Bool { VisitDuration.exceedsMaximum(totalMinutes) }

    var canAddGuest: Bool { guestNames.count < Self.maximumGuests }

    /// The free starts of the chosen day for this visit (D56: her slot interval, extra and processing time).
    var slotPlan: FreeSlotsPlan {
        guard totalMinutes > 0 else { return .empty }
        return OpenTimes.plan(on: day, request(duration: totalMinutes))
    }

    /// The times suggested first: with "Keep my day compact", the ones that leave no gap nobody can book.
    var slots: [Date] { slotPlan.recommended }

    /// The other free times, behind "Show all times".
    var moreSlots: [Date] { slotPlan.more }

    var warnings: [SchedulingWarning] {
        guard let start, let service = selectedService, totalMinutes > 0 else { return [] }
        return SchedulingWarningEngine.warnings(for: SchedulingWarningInput(
            interval: DateInterval(start: start, duration: TimeInterval(totalMinutes * 60)),
            settings: availability, appointments: context.appointments, blocks: context.blocks, service: service,
            clientID: clientID, clientAppointments: context.clientAppointments, form: context.form,
            catalog: context.catalog, patchTests: context.patchTests, now: now(), services: services
        ))
    }

    /// A warning about the time itself: the primary action changes to "Book anyway" or "Choose another time".
    var hasScheduleConflict: Bool { warnings.contains { $0.isScheduleConflict } }

    var hasOccupiedTime: Bool { warnings.contains { $0.preventsBooking } }

    var canBook: Bool {
        clientID != nil && selectedService != nil && start != nil && !exceedsMaximumDuration
            && !hasOccupiedTime && !isSaving
    }

    // MARK: - Loading
    /// Entry point for appearing and retrying; `loadAsync()` is what tests await.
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
        guard let repository = vault.repository else {
            errorMessage = Self.unavailableMessage
            return
        }
        do {
            clients = try await repository.allClients()
                .sorted { $0.name.localizedStandardCompare($1.name) == .orderedAscending }
            services = try await repository.services().filter(\.isActive)
            addOns = try await repository.addOns().filter(\.isOffered)
            await loadRecentVisits()
            try await bookingSetup.load(timeZoneID: timeZoneID)
            if profileService.profile == nil { await profileService.load() }
            let appLocale = profileService.profile.flatMap { AppLocalization(rawValue: $0.appLocaleID) } ?? .en
            try? await bookingSetup.loadQuickReplies(localization: appLocale)
        } catch {
            errorMessage = Self.unavailableMessage
            return
        }
        // A prefilled service that is gone or switched off falls back to the first one, like no service at all.
        if !services.contains(where: { $0.id == serviceID }) { serviceID = services.first?.id }
        await refreshContext()
        await loadPlans()
        if openingChoices == nil { openingChoices = choices }
    }

    // MARK: - Booking
    /// Books the visit. Returns true when it is stored.
    @discardableResult
    func bookAsync() async -> Bool {
        guard canBook, let clientID, let service = selectedService, let start else { return false }
        isSaving = true
        saveErrorMessage = nil
        defer { isSaving = false }
        await refreshContext()
        guard !hasOccupiedTime else {
            saveErrorMessage = String(interface: LocalizedStringResource("newAppointment.chooseAnother"))
            return false
        }
        let linked = AppointmentBuilder.visitToCheck(among: context.clientAppointments, before: start)
        let appointment = AppointmentBuilder.appointment(
            from: AppointmentBuilder.Choice(
                clientID: clientID, service: service, visitType: visitType, addOns: chosenAddOns,
                guestNames: guestNames, startsAt: start, linkedAppointmentID: linked?.id,
                sessionPlanID: chosenPlanID
            ),
            now: now()
        )
        do {
            try await appointmentService.book(appointment)
            guard await registerManualVisit(appointment) else { return false }
            didBook = true
            return true
        } catch {
            saveErrorMessage = String(interface: LocalizedStringResource("newAppointment.error.save"))
            return false
        }
    }

    private func registerManualVisit(_ appointment: Appointment) async -> Bool {
        guard let client = selectedClient, let clientLinks,
              clientLinks.registersManualBooking(clientPhone: client.phoneE164) else { return true }
        let appLocale = profileService.profile.flatMap { AppLocalization(rawValue: $0.appLocaleID) } ?? .en
        do {
            let link = try await clientLinks.registerManualBooking(
                appointment: appointment, client: client,
                timeZoneID: timeZoneID, locale: appLocale.rawValue
            )
            exclusiveManageLink = link.url.absoluteString
            let bookingID = appointment.id.uuidString.lowercased()
            try? await appointmentService.linkManualBooking(id: appointment.id, bookingID: bookingID)
        } catch BookingRepositoryError.conflict {
            do {
                try await appointmentService.discardUnlinkedManualBooking(id: appointment.id)
            } catch {
                saveErrorMessage = String(interface: LocalizedStringResource("newAppointment.error.save"))
                return false
            }
            saveErrorMessage = String(interface: LocalizedStringResource("newAppointment.chooseAnother"))
            return false
        } catch BookingRepositoryError.unreachable, BookingRepositoryError.busy {
            clientLinks.retryManualBooking(id: appointment.id, timeZoneID: timeZoneID, locale: appLocale.rawValue)
            pageRegistration = .waiting
        } catch {
            try? await appointmentService.markManualBookingIssue(id: appointment.id, issue: .failed)
            pageRegistration = .failed
        }
        return true
    }

    func dismissSaveError() {
        saveErrorMessage = nil
    }

    /// Selects a client who was just created through the "New client" sheet.
    func clientWasAdded(_ id: UUID) async {
        if let repository = vault.repository, let loaded = try? await repository.allClients() {
            clients = loaded.sorted { $0.name.localizedStandardCompare($1.name) == .orderedAscending }
        }
        clientID = id
        sessionPlanID = nil
        await refreshContext()
        await loadPlans()
    }

    // MARK: - Private
    private func request(duration: Int) -> OpenTimes.Request {
        OpenTimes.Request(
            durationMinutes: duration, settings: availability, appointments: context.appointments,
            blocks: context.blocks, now: now(), services: services,
            timing: selectedService?.visitTiming ?? .noExtraTime
        )
    }

    /// Reads the visits around the chosen day and everything about the client. A newer call wins over an older one
    /// that finishes late.
    private func refreshContext() async {
        contextGeneration += 1
        let generation = contextGeneration
        let interval = days.interval(of: day)
        let range = DateInterval(start: days.adding(days: -1, to: day), end: days.adding(days: 1, to: interval.end))
        do {
            let loaded = try await loader.load(range: range, clientID: clientID)
            guard generation == contextGeneration else { return }
            context = loaded
            contextIsIncomplete = false
        } catch {
            guard generation == contextGeneration else { return }
            // Keep the surroundings if they can be read: the time warnings still work.
            var partial = SchedulingContext.empty
            partial.catalog = context.catalog
            if let near = try? await loader.surroundings(of: range) {
                partial.appointments = near.appointments
                partial.blocks = near.blocks
            }
            context = partial
            contextIsIncomplete = clientID != nil
        }
    }
}

// MARK: - Choosing

extension NewAppointmentViewModel {
    func selectClient(_ id: UUID) {
        guard id != clientID else { return }
        clientID = id
        // A plan is one client's: another client starts in none.
        sessionPlanID = nil
        planChoices = []
        Task {
            await refreshContext()
            await loadPlans()
        }
    }

    func selectService(_ id: UUID) {
        serviceID = id
    }

    /// The add-ons as the multiple choice list reads and writes them (D108).
    func setAddOns(_ ids: Set<UUID>) {
        addOnIDs = ids.intersection(Set(addOns.map(\.id)))
    }

    /// "New service", Edit or Delete on the pushed list (D108, PICK-2): reads the services again, chooses the one just
    /// created, if any, and drops a choice that is gone or switched off (she chooses again).
    func servicesDidChange() async {
        guard let repository = vault.repository,
              let loaded = try? await repository.services().filter(\.isActive) else { return }
        let known = Set(services.map(\.id))
        services = loaded
        if let created = loaded.first(where: { !known.contains($0.id) }) { serviceID = created.id }
        if !loaded.contains(where: { $0.id == serviceID }) { serviceID = nil }
    }

    /// "New add-on", Edit or Delete on the pushed list: reads the offered add-ons again, adds the ones just created to
    /// the visit and takes out the ones that are gone or switched off.
    func addOnsDidChange() async {
        guard let repository = vault.repository,
              let loaded = try? await repository.addOns().filter(\.isOffered) else { return }
        let known = Set(addOns.map(\.id))
        addOns = loaded
        let offered = Set(loaded.map(\.id))
        addOnIDs = addOnIDs.intersection(offered).union(offered.subtracting(known))
    }

    func toggleAddOn(_ id: UUID) {
        if addOnIDs.contains(id) { addOnIDs.remove(id) } else { addOnIDs.insert(id) }
    }

    func addGuest() {
        guard canAddGuest else { return }
        guestNames.append("")
    }

    func setGuestName(_ name: String, at index: Int) {
        guard guestNames.indices.contains(index) else { return }
        guestNames[index] = name
    }

    func removeGuest(at index: Int) {
        guard guestNames.indices.contains(index) else { return }
        guestNames.remove(at: index)
    }

    /// Moves to another day and forgets the chosen time (a time of one day means little on another).
    func selectDay(_ date: Date) {
        let newDay = days.start(of: date)
        guard newDay != day else { return }
        day = newDay
        start = nil
        Task { await refreshContext() }
    }

    func selectStart(_ date: Date) {
        start = date
    }

    /// A time typed with the picker: `minutes` after midnight on the chosen day.
    func selectTime(minutes: Int) {
        start = days.date(on: day, minutes: minutes)
    }
}
