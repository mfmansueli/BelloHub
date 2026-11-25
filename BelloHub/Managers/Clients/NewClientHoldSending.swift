//
//  NewClientHoldSending.swift
//  BelloHub
//

/// Where the registration gate sends "hold new online clients" (D61): `BookingSyncService` queues it for the server
/// (`setHoldNewClients`); fakes in tests.
@MainActor
protocol NewClientHoldSending: AnyObject {
    /// `hold` is on while her free registrations are used and she has no plan. Sending the value it already sent this
    /// session does nothing.
    func sendNewClientHold(_ hold: Bool)
}
