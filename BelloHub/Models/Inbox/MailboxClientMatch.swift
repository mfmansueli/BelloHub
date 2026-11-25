//
//  MailboxClientMatch.swift
//  BelloHub
//

import Foundation

/// Whose a sealed item is, as the iPhone worked it out (`MailboxClientMatcher`), or as she chose it herself when
/// nothing matched: the client and, when the item names a visit she has on the phone, that visit. Ids, a service name
/// and a time only; it lives in memory with the message.
struct MailboxClientMatch: Hashable, Sendable {
    let clientID: UUID
    var appointmentID: UUID?
    var serviceID: UUID?
    var serviceName: String?
    var visitStart: Date?

    init(
        clientID: UUID, appointmentID: UUID? = nil, serviceID: UUID? = nil, serviceName: String? = nil,
        visitStart: Date? = nil
    ) {
        self.clientID = clientID
        self.appointmentID = appointmentID
        self.serviceID = serviceID
        self.serviceName = serviceName
        self.visitStart = visitStart
    }

    /// The client and the visit the item came from.
    init(visit: Appointment) {
        self.init(
            clientID: visit.clientID, appointmentID: visit.id, serviceID: visit.serviceID,
            serviceName: visit.serviceName, visitStart: visit.startsAt
        )
    }
}
