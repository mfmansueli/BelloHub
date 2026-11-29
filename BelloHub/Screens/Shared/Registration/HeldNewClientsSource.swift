//
//  HeldNewClientsSource.swift
//  BelloHub
//

import Foundation

/// `HeldNewClients.make` from the Services Home and Plan read, so both screens gather the same inputs: the requests the
/// inbox lists (`InboxAlerts`, without the ones being answered), her clients and services as the digest holds them,
/// the free-registration count and whether the plan is known. Reading it in a view's body or a ViewModel's getter
/// observes them all, so the card and the caption follow a new request or a purchase.
@MainActor
struct HeldNewClientsSource {
    let inbox: BookingSyncService?
    let digest: AgendaDigestService?
    let registration: ClientRegistrationService?
    let subscription: (any SubscriptionStatusProviding)?

    /// Nil without an inbox, before the clients were read, or when nothing waits for the plan.
    func read(settings: CalendarSettings, now: Date) -> HeldNewClients? {
        guard let inbox, let digest, let registration, let subscription else { return nil }
        let requests = InboxAlerts.make(
            snapshot: inbox.snapshot, answering: inbox.answering, timeZone: settings.timeZone, now: now
        ).bookingRequests
        return HeldNewClients.make(
            requests: requests, clients: digest.hasReadClients ? digest.clients : nil,
            catalog: HeldNewClients.Catalog(services: digest.services, currencyCode: settings.currencyCode),
            usage: registration.usage, planKnown: subscription.knowsPlan
        )
    }
}
