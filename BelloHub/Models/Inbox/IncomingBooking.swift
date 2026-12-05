//
//  IncomingBooking.swift
//  BelloHub
//

import Foundation

/// A booking made through her link, as the server holds it (`bookings/{id}`, API.md section 8). Operational data
/// only: who, what, when and the policy snapshot (D47). **Every field is set by the server**; the app answers a request
/// through `respondBookingRequest` and never writes a booking (rules: `allow write: if false`).
struct IncomingBooking: Identifiable, Hashable, Codable, Sendable {
    struct AddOn: Hashable, Codable, Sendable {
        let id: String
        let name: String
        let minutes: Int
    }

    struct ClientInfo: Hashable, Codable, Sendable {
        let name: String
        let phone: String
        let email: String?
        let locale: String?
    }

    struct NoShowSnapshot: Hashable, Codable, Sendable {
        let isOn: Bool
        let limit: Int
        let lateCancelCounts: Bool
    }

    let id: String
    var status: IncomingBookingStatus
    var pendingReason: PendingReason?
    var serviceId: String
    var serviceName: String
    var durationMinutes: Int
    var addOns: [AddOn]
    /// D183: the options booked; nil for a service without options and for older bookings.
    var serviceOptions: [ServiceOptionPayload]?
    /// D184: the first session of a package was booked.
    var package: IncomingBookingPackage?
    var guestCount: Int
    var prepMinutes: Int?
    var cleanupMinutes: Int?
    var processingStartMinutes: Int?
    var processingMinutes: Int?
    var startsAt: Date
    var endsAt: Date
    var timeZoneID: String
    var client: ClientInfo
    var note: String?
    /// `bookingLink`, `rebook` or `waitlist`; the agenda shows them all as link bookings.
    var origin: String?
    var policy: CancellationPolicy?
    var noShowPolicy: NoShowSnapshot?
    var clientConfirmedAt: Date?
    var lateByMinutes: Int?
    var rescheduleCount: Int
    var cancelledAt: Date?
    var cancelledBy: String?
    var isLateCancellation: Bool?
    var cancelReason: String?
    var intakeSubmittedAt: Date?
    /// `whatsapp`: the client could not receive the e-mail code and confirms with her on WhatsApp, so the contact
    /// details are NOT verified (API.md 5.8). nil: verified. Set by the server only, like everything here.
    var verification: String?
    /// The short code the client quotes in that WhatsApp message.
    var reference: String?
    /// When the server releases the unverified request if she has not answered.
    var pendingExpiresAt: Date?
    /// JOURNEY-07: the client had reached her no-show limit when this booking was made (set once by the server).
    var noShowLimitReached: Bool
    /// D82 (SEC-05): the phone was typed on the page and nobody proved it (no SMS, no proven link, no known address):
    /// the server answered as for a new client. On the iPhone the booking only looks like the client with that phone
    /// until she says so (`UnprovenBookings`). Set by the server only.
    var phoneUnproven: Bool
    /// D116: a home visit: she goes to the client. The server sets it from her page's mode and the client's choice;
    /// it never carries an address (she asks the client for it herself). Absent on older bookings: at her place.
    var atClientHome: Bool
    var createdAt: Date
    var updatedAt: Date

    init(
        id: String,
        status: IncomingBookingStatus,
        pendingReason: PendingReason? = nil,
        serviceId: String,
        serviceName: String,
        durationMinutes: Int,
        addOns: [AddOn] = [],
        serviceOptions: [ServiceOptionPayload]? = nil,
        package: IncomingBookingPackage? = nil,
        guestCount: Int = 0,
        prepMinutes: Int? = nil,
        cleanupMinutes: Int? = nil,
        processingStartMinutes: Int? = nil,
        processingMinutes: Int? = nil,
        startsAt: Date,
        endsAt: Date,
        timeZoneID: String,
        client: ClientInfo,
        note: String? = nil,
        origin: String? = "bookingLink",
        policy: CancellationPolicy? = nil,
        noShowPolicy: NoShowSnapshot? = nil,
        clientConfirmedAt: Date? = nil,
        lateByMinutes: Int? = nil,
        rescheduleCount: Int = 0,
        cancelledAt: Date? = nil,
        cancelledBy: String? = nil,
        isLateCancellation: Bool? = nil,
        cancelReason: String? = nil,
        intakeSubmittedAt: Date? = nil,
        verification: String? = nil,
        reference: String? = nil,
        pendingExpiresAt: Date? = nil,
        noShowLimitReached: Bool = false,
        phoneUnproven: Bool = false,
        atClientHome: Bool = false,
        createdAt: Date,
        updatedAt: Date? = nil
    ) {
        self.id = id
        self.status = status
        self.pendingReason = pendingReason
        self.serviceId = serviceId
        self.serviceName = serviceName
        self.durationMinutes = durationMinutes
        self.addOns = addOns
        self.serviceOptions = serviceOptions
        self.package = package
        self.guestCount = guestCount
        self.prepMinutes = prepMinutes
        self.cleanupMinutes = cleanupMinutes
        self.processingStartMinutes = processingStartMinutes
        self.processingMinutes = processingMinutes
        self.startsAt = startsAt
        self.endsAt = endsAt
        self.timeZoneID = timeZoneID
        self.client = client
        self.note = note
        self.origin = origin
        self.policy = policy
        self.noShowPolicy = noShowPolicy
        self.clientConfirmedAt = clientConfirmedAt
        self.lateByMinutes = lateByMinutes
        self.rescheduleCount = rescheduleCount
        self.cancelledAt = cancelledAt
        self.cancelledBy = cancelledBy
        self.isLateCancellation = isLateCancellation
        self.cancelReason = cancelReason
        self.intakeSubmittedAt = intakeSubmittedAt
        self.verification = verification
        self.reference = reference
        self.pendingExpiresAt = pendingExpiresAt
        self.noShowLimitReached = noShowLimitReached
        self.phoneUnproven = phoneUnproven
        self.atClientHome = atClientHome
        self.createdAt = createdAt
        self.updatedAt = updatedAt ?? createdAt
    }

    /// Service plus add-ons plus guests, as the server computed it.
    var totalMinutes: Int { max(Int(endsAt.timeIntervalSince(startsAt) / 60), 0) }

    var visitTiming: VisitTiming? {
        guard prepMinutes != nil || cleanupMinutes != nil || processingStartMinutes != nil || processingMinutes != nil
        else { return nil }
        return VisitTiming(
            prepMinutes: prepMinutes ?? 0, cleanupMinutes: cleanupMinutes ?? 0,
            processingStartMinutes: processingStartMinutes ?? 0, processingMinutes: processingMinutes ?? 0
        )
    }

    /// The options as the visit keeps them (D183); nil without any.
    var importedOptions: [AppointmentServiceOption]? {
        let options = (serviceOptions ?? []).compactMap(\.snapshot)
        return options.isEmpty ? nil : options
    }

    var baseServiceMinutes: Int? {
        let remaining = totalMinutes - addOns.reduce(0) { $0 + $1.minutes }
        guard guestCount >= 0, remaining > 0, remaining % (guestCount + 1) == 0 else { return nil }
        return remaining / (guestCount + 1)
    }

    /// A request (2.10) that still waits for her answer.
    var isPendingRequest: Bool { status.isRequest }

    /// The service id as the vault knows it (the server keeps ids lower-case).
    var serviceUUID: UUID? { UUID(uuidString: serviceId) }

    /// Optional server fields decode as nil when absent; the required ones must be there.
    init(from decoder: any Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        id = try container.decode(String.self, forKey: .id)
        status = IncomingBookingStatus(persisted: try container.decode(String.self, forKey: .status))
        pendingReason = try container.decodeIfPresent(String.self, forKey: .pendingReason)
            .map(PendingReason.init(persisted:))
        serviceId = try container.decode(String.self, forKey: .serviceId)
        serviceName = try container.decode(String.self, forKey: .serviceName)
        durationMinutes = try container.decodeIfPresent(Int.self, forKey: .durationMinutes) ?? 0
        addOns = try container.decodeIfPresent([AddOn].self, forKey: .addOns) ?? []
        serviceOptions = try? container.decodeIfPresent([ServiceOptionPayload].self, forKey: .serviceOptions)
        package = try? container.decodeIfPresent(IncomingBookingPackage.self, forKey: .package)
        guestCount = try container.decodeIfPresent(Int.self, forKey: .guestCount) ?? 0
        prepMinutes = try container.decodeIfPresent(Int.self, forKey: .prepMinutes)
        cleanupMinutes = try container.decodeIfPresent(Int.self, forKey: .cleanupMinutes)
        processingStartMinutes = try container.decodeIfPresent(Int.self, forKey: .processingStartMinutes)
        processingMinutes = try container.decodeIfPresent(Int.self, forKey: .processingMinutes)
        startsAt = try container.decode(Date.self, forKey: .startsAt)
        endsAt = try container.decode(Date.self, forKey: .endsAt)
        timeZoneID = try container.decodeIfPresent(String.self, forKey: .timeZoneID) ?? "UTC"
        client = try container.decode(ClientInfo.self, forKey: .client)
        note = try container.decodeIfPresent(String.self, forKey: .note)
        origin = try container.decodeIfPresent(String.self, forKey: .origin)
        policy = try? container.decodeIfPresent(CancellationPolicy.self, forKey: .policy)
        noShowPolicy = try? container.decodeIfPresent(NoShowSnapshot.self, forKey: .noShowPolicy)
        clientConfirmedAt = try container.decodeIfPresent(Date.self, forKey: .clientConfirmedAt)
        lateByMinutes = try container.decodeIfPresent(Int.self, forKey: .lateByMinutes)
        rescheduleCount = try container.decodeIfPresent(Int.self, forKey: .rescheduleCount) ?? 0
        cancelledAt = try container.decodeIfPresent(Date.self, forKey: .cancelledAt)
        cancelledBy = try container.decodeIfPresent(String.self, forKey: .cancelledBy)
        isLateCancellation = try container.decodeIfPresent(Bool.self, forKey: .isLateCancellation)
        cancelReason = try container.decodeIfPresent(String.self, forKey: .cancelReason)
        intakeSubmittedAt = try container.decodeIfPresent(Date.self, forKey: .intakeSubmittedAt)
        verification = try container.decodeIfPresent(String.self, forKey: .verification)
        reference = try container.decodeIfPresent(String.self, forKey: .reference)
        pendingExpiresAt = try container.decodeIfPresent(Date.self, forKey: .pendingExpiresAt)
        noShowLimitReached = try container.decodeIfPresent(Bool.self, forKey: .noShowLimitReached) ?? false
        phoneUnproven = try container.decodeIfPresent(Bool.self, forKey: .phoneUnproven) ?? false
        atClientHome = try container.decodeIfPresent(Bool.self, forKey: .atClientHome) ?? false
        createdAt = try container.decodeIfPresent(Date.self, forKey: .createdAt) ?? startsAt
        updatedAt = try container.decodeIfPresent(Date.self, forKey: .updatedAt) ?? createdAt
    }
}
