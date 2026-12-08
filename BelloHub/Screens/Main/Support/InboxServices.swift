//
//  InboxServices.swift
//  BelloHub
//

import Foundation

/// The inbox Services (outbound queue, booking sync, mailbox, push, client links) of one session. They depend on each
/// other in a fixed order, so `AppDependencies` builds them together here instead of repeating the wiring in each
/// factory.
@MainActor
struct InboxServices {
    private struct ManualBookingDependencies {
        let repository: any InboxRepository
        let vault: VaultService
        let appointments: AppointmentService
        let clientLinks: ClientLinkService
    }

    let queue: OutboundQueue
    let bookings: BookingSyncService
    let mailbox: MailboxService
    let push: PushService
    /// Deleting a client's data on the phone and, through the queue, on the server.
    let clientDeletion: ClientDataDeletionService
    /// The client's own link to change or cancel, for the messages she sends.
    let clientLinks: ClientLinkService
    /// D132: her individual form links and the answers they brought.
    let formLinks: FormLinkService
    /// D133: which of those answers wait for her, in one place.
    let formResponses: FormResponseService
    private let manualBookings: ManualBookingDependencies

    /// Wires the Services over one inbox server. The defaults are the live ones; UI tests pass short retry delays, no
    /// polling and a notifier that never asks iOS.
    static func make(
        repository: any InboxRepository, keys: KeyManager, vault: VaultService, appointments: AppointmentService,
        pushProvider: any PushTokenProviding, defaults: UserDefaults = .standard,
        retryDelays: [Duration] = [.seconds(15), .seconds(60), .seconds(300)], pollInterval: Duration? = .seconds(90),
        notifier: any ImmediateNotifying = UserNotificationPoster(),
        deliveredAlerts: (any DeliveredAlertsReading)? = UserNotificationDeliveredAlerts(),
        notificationPrefs: any NotificationPrefsStoring = InMemoryNotificationPrefsStore()
    ) -> InboxServices {
        let clientLinks = ClientLinkService(repository: repository)
        let manualBooking = ManualBookingDependencies(
            repository: repository, vault: vault, appointments: appointments, clientLinks: clientLinks
        )
        let queue = OutboundQueue(
            repository: repository,
            registerManualBooking: { id, timeZoneID, locale in
                try await retryManualBooking(
                    id: id, timeZoneID: timeZoneID, locale: locale, dependencies: manualBooking
                )
            },
            defaults: defaults, retryDelays: retryDelays
        )
        clientLinks.outboundQueue = queue
        // Weak: the closure lives on clientLinks, which ManualBookingDependencies holds.
        clientLinks.registerOnDemand = { [weak vault, weak appointments, weak clientLinks] visit in
            guard let vault, let appointments, let clientLinks else { return nil }
            return await registerOnDemand(visit, dependencies: ManualBookingDependencies(
                repository: repository, vault: vault, appointments: appointments, clientLinks: clientLinks
            ))
        }
        let bookings = BookingSyncService(
            repository: repository, queue: queue, appointments: appointments, vault: vault, defaults: defaults,
            pollInterval: pollInterval
        )
        let mailbox = MailboxService(
            repository: repository, keys: keys, vault: vault, queue: queue, bookings: bookings, notifier: notifier,
            delivered: deliveredAlerts, prefs: notificationPrefs, defaults: defaults
        )
        let formLinks = FormLinkService(vault: vault, inbox: repository, queue: queue)
        let formResponses = FormResponseService(vault: vault)
        let reloadForms: @MainActor () -> Void = { [weak formLinks, weak formResponses] in
            formLinks?.reload()
            formResponses?.reload()
        }
        mailbox.formLinkAnswered = reloadForms
        let clientDeletion = ClientDataDeletionService(vault: vault, queue: queue)
        clientDeletion.clientDeleted = reloadForms
        let push = PushService(
            provider: pushProvider, queue: queue, bookings: bookings, mailbox: mailbox, defaults: defaults
        )
        return InboxServices(
            queue: queue, bookings: bookings, mailbox: mailbox, push: push,
            clientDeletion: clientDeletion,
            clientLinks: clientLinks, formLinks: formLinks, formResponses: formResponses, manualBookings: manualBooking
        )
    }

    /// Lock or sign-out: the client links, the form links and the answers the session kept in memory go.
    func clearLinks() {
        clientLinks.clear()
        formLinks.clear()
        formResponses.clear()
    }

    /// The app opened unlocked, or came back: her forms (a client's History names the form of each answer), her form
    /// links and the answers waiting for her.
    func loadForms() async {
        try? await mailbox.forms?.load()
        await formLinks.load()
        await formResponses.load()
    }

    /// Clears the booking-site warning from manual visits that no longer go to the booking site (D-E: her page is not
    /// online, or the client has no phone), so a visit added while she used the app as an agenda only never says it
    /// failed. Silent, and nothing is retried. Run when the app opens unlocked, after publishing started.
    func clearSkippedManualBookings(now: Date = Date()) async {
        let dependencies = manualBookings
        let year: TimeInterval = 366 * 86_400
        let range = DateInterval(start: now.addingTimeInterval(-year), duration: 3 * year)
        _ = try? await dependencies.appointments.clearManualBookingIssues(in: range) { visit in
            let client = try? await dependencies.vault.repository?.client(id: visit.clientID)
            return dependencies.clientLinks.registersManualBooking(clientPhone: client?.phoneE164)
        }
    }

    /// A visit added by hand, registered when a message needs the client's own link
    /// (`ClientLinkPlan.registersOnDemand`): only while her page is online and the client has a phone (D-E), never
    /// queued, silent on failure.
    private static func registerOnDemand(
        _ visit: Appointment, dependencies: ManualBookingDependencies
    ) async -> ClientManageLink? {
        let links = dependencies.clientLinks
        guard let store = dependencies.vault.repository, let client = try? await store.client(id: visit.clientID),
              links.registersManualBooking(clientPhone: client.phoneE164) else { return nil }
        let context = links.registrationContext()
        guard let link = try? await links.registerManualBooking(
            appointment: visit, client: client, timeZoneID: context.timeZoneID, locale: context.locale
        ) else { return nil }
        // The same deterministic id the importer reconciles by, should this write fail.
        let bookingID = visit.id.uuidString.lowercased()
        try? await dependencies.appointments.linkManualBooking(id: visit.id, bookingID: bookingID)
        return link
    }

    private static func retryManualBooking(
        id: UUID, timeZoneID: String, locale: String?, dependencies: ManualBookingDependencies
    ) async throws {
        let repository = dependencies.repository
        let vault = dependencies.vault
        let appointments = dependencies.appointments
        guard let store = vault.repository else { throw BookingRepositoryError.unreachable }
        guard let visit = try await store.appointment(id: id), visit.origin == .manual else { return }
        guard visit.bookingID == nil else { return }
        guard visit.status.holdsTime else {
            // The first server response might have been lost before she cancelled locally.
            try await repository.cancelBookingByOwner(id: id.uuidString.lowercased(), byClient: false)
            return
        }
        guard let client = try await store.client(id: visit.clientID) else { throw BookingRepositoryError.rejected }
        guard dependencies.clientLinks.registersManualBooking(clientPhone: client.phoneE164) else {
            // Her page went offline, or the client has no phone: the visit stays on the iPhone, silently (D-E).
            try? await appointments.clearManualBookingIssue(id: id)
            return
        }
        let registration = ManualBookingRegistration(
            appointment: visit, timeZoneID: timeZoneID,
            client: .init(name: client.name, phone: client.phoneE164 ?? "", email: client.email, locale: locale)
        )
        do {
            _ = try await repository.registerManualBooking(registration)
        } catch let failure as BookingRepositoryError {
            if failure != .unreachable && failure != .busy {
                let issue: ManualBookingSyncIssue = failure == .conflict ? .conflict : .failed
                // Do not drop the queued action until the vault records why registration failed.
                do {
                    try await appointments.markManualBookingIssue(id: id, issue: issue)
                } catch {
                    throw BookingRepositoryError.unreachable
                }
            }
            throw failure
        }
        // A failed local write is reconciled by the importer using the same deterministic booking id.
        try? await appointments.linkManualBooking(id: id, bookingID: registration.appointmentId)
    }
}
