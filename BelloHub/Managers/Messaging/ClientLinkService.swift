//
//  ClientLinkService.swift
//  BelloHub
//

import Foundation
import Observation

/// Gives a message about a visit its link: the client's own link to change or cancel when the server can mint one
/// (`mintManageLink`, API.md 6.3), otherwise her booking page, and says which (`ClientLinkChoice`). Read with
/// `@Environment(ClientLinkService.self)`; one per signed-in session, created with the inbox Services.
///
/// A minted link is kept in memory for `ClientLinkPlan.reuseInterval`, so opening the sheet again does not ask the
/// server twice. Never persisted and never logged: the link opens the client's booking.
@MainActor
@Observable
final class ClientLinkService {
    @ObservationIgnored private let repository: any InboxRepository
    @ObservationIgnored weak var outboundQueue: OutboundQueue?
    /// Whether her booking page is online now (`PublishingService.state.isLive`), wired by `AppDependencies`. A manual
    /// visit goes to the booking site only while it is (`ManualBookingRegistrationRule`).
    @ObservationIgnored var isBookingPageLive: @MainActor () -> Bool = { true }
    @ObservationIgnored private let now: @Sendable () -> Date
    @ObservationIgnored private var minted: [String: (link: ClientManageLink, fetchedAt: Date)] = [:]

    init(repository: any InboxRepository, now: @escaping @Sendable () -> Date = { Date() }) {
        self.repository = repository
        self.now = now
    }

    // MARK: - Links

    /// The link a message about `appointment` carries. Falls back to `bookingPage` when the visit was added by hand, is
    /// no longer active, the iPhone is offline or the server did not answer; never throws.
    func choice(for appointment: Appointment, bookingPage: BookingLink?) async -> ClientLinkChoice {
        let page = bookingPage?.messageText
        switch ClientLinkPlan.request(for: appointment, now: now()) {
        case .bookingPage(let reason):
            return ClientLinkChoice(source: .bookingPage(reason), link: page)
        case .manageLink(let bookingID):
            if let kept = minted[bookingID], ClientLinkPlan.canReuse(kept.link, fetchedAt: kept.fetchedAt, now: now()) {
                return ClientLinkChoice(source: .manageLink, link: ClientLinkText.text(kept.link.url))
            }
            do {
                let link = try await repository.mintManageLink(bookingId: bookingID)
                minted[bookingID] = (link, now())
                return ClientLinkChoice(source: .manageLink, link: ClientLinkText.text(link.url))
            } catch {
                return ClientLinkChoice(source: .bookingPage(Self.reason(for: error)), link: page)
            }
        }
    }

    /// D62-6: the "fill in your health form" link for `appointment` (the client's own link opened on the form, so the
    /// sealed answer reaches the mailbox as from Bk-9), or `nil` when the server cannot mint one: a visit added by hand,
    /// one no longer active, offline. Never her booking page: the form needs the client's own link.
    func formLink(for appointment: Appointment) async -> String? {
        guard appointment.status.holdsTime, appointment.endsAt > now() else { return nil }
        let choice = await choice(for: appointment, bookingPage: nil)
        guard choice.source == .manageLink, let link = choice.link else { return nil }
        return ClientLinkPlan.formLink(link)
    }

    /// D62-6: the same link from the client's profile, carried by her next visit from the booking site
    /// (`ClientLinkPlan.formVisit`); `nil` when she has none.
    func formLink(forVisits visits: [Appointment]) async -> String? {
        guard let visit = ClientLinkPlan.formVisit(among: visits, now: now()) else { return nil }
        return await formLink(for: visit)
    }

    /// Forgets every minted link (lock, sign-out).
    func clear() {
        minted = [:]
    }

    /// Whether a manual visit for a client with `clientPhone` goes to the booking site now (D-E).
    func registersManualBooking(clientPhone: String?) -> Bool {
        ManualBookingRegistrationRule.applies(pageIsLive: isBookingPageLive(), clientPhone: clientPhone)
    }

    /// A failed network attempt must survive app relaunch without persisting the client's contact details in defaults.
    func retryManualBooking(id: UUID, timeZoneID: String, locale: String?) {
        outboundQueue?.enqueue(.registerManualBooking(appointmentID: id, timeZoneID: timeZoneID, locale: locale))
    }

    /// Registers an appointment scheduled by hand, obtaining the client's exclusive manage link (/m/<token>).
    func registerManualBooking(
        appointment: Appointment,
        client: Client,
        timeZoneID: String,
        locale: String?
    ) async throws -> ClientManageLink {
        let registration = ManualBookingRegistration(
            appointment: appointment,
            timeZoneID: timeZoneID,
            client: .init(
                name: client.name,
                phone: client.phoneE164 ?? "",
                email: client.email,
                locale: locale
            )
        )
        let link = try await repository.registerManualBooking(registration)
        minted[registration.appointmentId] = (link, now())
        return link
    }

    // MARK: - Private

    private static func reason(for error: any Error) -> ClientLinkChoice.Reason {
        switch error as? BookingRepositoryError {
        case .unreachable?, .notPublishedYet?: .offline
        default: .failed
        }
    }
}
