//
//  UITestInboxFixtures.swift
//  BelloHub
//

#if DEBUG
import Foundation

/// The data `UITestInboxRepository` starts with, relative to `now` in the seeded business time zone: a booking
/// request from Ana (no-show limit), a new booking from Helena, Camila's booking with a reschedule request, a visit
/// Júlia cancelled (the time that opened up) and three people waiting for that week. DEBUG only.
enum UITestInboxFixtures {
    static let requestID = "req-ana"
    static let helenaBookingID = "bk-helena"
    static let camilaBookingID = "bk-camila"
    static let rescheduleID = "rr-camila"
    static let cancelledBookingID = "bk-julia"
    static let intakeItemID = "7f0f4c6e-1c2b-4d6a-9a1e-000000000001"
    static let glowServiceID = "11111111-1111-4111-8111-111111111111"
    static let zone = TimeZone(identifier: "America/Sao_Paulo") ?? .current

    /// Lara's request in the `newClientHeld` scenario (D61).
    static let heldNewClientID = "req-lara"

    /// `newClientHeld`: the service both waiting requests ask for (Ana's and Lara's phones are new to her), at R$ 120,
    /// so Home's card and Plan's hero say "2 new clients · R$ 240".
    static var heldService: Service {
        Service(
            id: UUID(uuidString: glowServiceID) ?? UUID(), name: "Brazilian Glow", durationMinutes: 90,
            priceAmount: 120, position: 9
        )
    }

    /// The reference of Ana's request in the `unverified` scenario (verify-fallback).
    static let unverifiedReference = "K7M2P"

    /// `unverified`: Ana's request was made with "Confirm on WhatsApp" (no e-mail code), with no other reason to wait.
    static func bookings(now: Date, unverified: Bool = false) -> [IncomingBooking] {
        let policy = CancellationPolicy.standard
        return [
            IncomingBooking(
                id: requestID, status: .pendingApproval, pendingReason: unverified ? nil : .noShowLimit,
                serviceId: glowServiceID, serviceName: "Brazilian Glow", durationMinutes: 90,
                startsAt: at(days: 6, hour: 10, now: now), endsAt: at(days: 6, hour: 11, minutes: 30, now: now),
                timeZoneID: zone.identifier,
                client: .init(name: "Ana Costa", phone: "+5511981234410", email: nil, locale: "pt-BR"),
                note: "Hi Maria! I can make it this time. I set two reminders.", policy: policy,
                noShowPolicy: .init(isOn: true, limit: 2, lateCancelCounts: true),
                verification: unverified ? "whatsapp" : nil, reference: unverified ? unverifiedReference : nil,
                pendingExpiresAt: unverified ? now.addingTimeInterval(22 * 3_600) : nil,
                createdAt: now.addingTimeInterval(-1_800)
            ),
            IncomingBooking(
                id: helenaBookingID, status: .confirmed, serviceId: glowServiceID, serviceName: "Glow Facial",
                durationMinutes: 60, startsAt: at(days: 3, hour: 14, now: now), endsAt: at(days: 3, hour: 15, now: now),
                timeZoneID: zone.identifier,
                client: .init(
                    name: "Helena Duarte", phone: "+5511977770001", email: "helena@example.com", locale: "pt-BR"
                ),
                policy: policy, createdAt: now.addingTimeInterval(-3_600)
            ),
            IncomingBooking(
                id: camilaBookingID, status: .confirmed, serviceId: glowServiceID, serviceName: "Glow Facial",
                durationMinutes: 60, startsAt: at(days: 2, hour: 10, now: now), endsAt: at(days: 2, hour: 11, now: now),
                timeZoneID: zone.identifier,
                client: .init(name: "Camila Rocha", phone: "+5511977770002", email: nil, locale: "pt-BR"),
                policy: policy, createdAt: now.addingTimeInterval(-7 * 86_400)
            ),
            IncomingBooking(
                id: cancelledBookingID, status: .cancelledByClient, serviceId: glowServiceID,
                serviceName: "Brazilian Glow", durationMinutes: 90, startsAt: at(days: 4, hour: 15, now: now),
                endsAt: at(days: 4, hour: 16, minutes: 30, now: now), timeZoneID: zone.identifier,
                client: .init(name: "Júlia Mendes", phone: "+5511977770006", email: nil, locale: "pt-BR"),
                policy: policy, cancelledAt: now.addingTimeInterval(-1_200), cancelledBy: "client",
                createdAt: now.addingTimeInterval(-10 * 86_400), updatedAt: now.addingTimeInterval(-1_200)
            )
        ]
    }

    /// `newClientHeld`: Lara, a phone the professional does not have, booked while her iPhone told the server that the
    /// free registrations are used and she has no plan (D61). Her page confirms by itself, so only that held it.
    static func heldNewClient(now: Date) -> IncomingBooking {
        IncomingBooking(
            id: heldNewClientID, status: .pendingApproval, pendingReason: .freeRegistrationsUsed,
            serviceId: glowServiceID, serviceName: "Glow Facial", durationMinutes: 60,
            startsAt: at(days: 5, hour: 16, now: now), endsAt: at(days: 5, hour: 17, now: now),
            timeZoneID: zone.identifier,
            client: .init(name: "Lara Prado", phone: "+5511977770009", email: "lara@example.com", locale: "pt-BR"),
            policy: .standard, createdAt: now.addingTimeInterval(-900)
        )
    }

    static func requests(now: Date) -> [RescheduleRequest] {
        [
            RescheduleRequest(
                id: rescheduleID, bookingId: camilaBookingID, clientName: "Camila Rocha", serviceName: "Glow Facial",
                currentStart: at(days: 2, hour: 10, now: now), currentEnd: at(days: 2, hour: 11, now: now),
                requestedStart: at(days: 3, hour: 11, now: now), requestedEnd: at(days: 3, hour: 12, now: now),
                note: "Hi Maria, something came up at work. Could we do Saturday instead? Sorry for the short notice!",
                createdAt: now.addingTimeInterval(-900)
            )
        ]
    }

    static func waitlist(now: Date) -> [WaitlistRequest] {
        let formatter = DateFormatter()
        formatter.timeZone = zone
        formatter.dateFormat = "yyyy-MM-dd"
        let from = formatter.string(from: now)
        let until = formatter.string(from: now.addingTimeInterval(7 * 86_400))
        return [
            WaitlistRequest(
                id: "wl-paula", name: "Paula Nunes", phone: "+5511977770003", serviceId: glowServiceID,
                serviceName: "Glow Facial", dayFrom: from, dayTo: until, createdAt: now.addingTimeInterval(-6 * 86_400)
            ),
            WaitlistRequest(
                id: "wl-marina", name: "Marina Alves", phone: "+5511977770004", serviceName: "Deep Cleansing",
                dayFrom: from, dayTo: until, createdAt: now.addingTimeInterval(-4 * 86_400)
            ),
            WaitlistRequest(
                id: "wl-beatriz", name: "Beatriz Lima", phone: "+5511977770005", serviceId: glowServiceID,
                serviceName: "Glow Facial", dayFrom: from, dayTo: until, createdAt: now.addingTimeInterval(-2 * 86_400)
            )
        ]
    }

    /// Helena's health form, schema 2, as the page would seal it.
    static func intakePlaintext(now: Date) -> Data {
        let payload: [String: Any] = [
            "schema": 2, "bookingId": helenaBookingID, "localeId": "pt-BR", "formVersion": "1",
            "answers": [
                "allergies": ["fragrance", "latex"], "medication": false, "pregnantOrBreastfeeding": false,
                "skinCondition": true, "anythingElse": "Sensitive to fragrances; had a peel two weeks ago."
            ],
            "isForMinor": false, "submittedAt": CallableJSON.instant(now.addingTimeInterval(-600)), "_pad": ""
        ]
        return (try? JSONSerialization.data(withJSONObject: payload)) ?? Data()
    }

    // MARK: - flow-mailbox (`-uiInbox mailbox`)

    static let checkinItemID = "7f0f4c6e-1c2b-4d6a-9a1e-000000000002"
    static let deletionItemID = "7f0f4c6e-1c2b-4d6a-9a1e-000000000003"
    static let unmatchedItemID = "7f0f4c6e-1c2b-4d6a-9a1e-000000000004"

    struct SealedFixture {
        let id: String
        let kind: MailboxKind
        let bookingID: String
        let minutesAgo: Double
        let plaintext: Data
    }

    /// Helena reports a reaction after her visit, Camila asks to have her data deleted, and a health form arrives for
    /// a booking this phone does not know.
    static func mailboxItems(now: Date) -> [SealedFixture] {
        func json(_ object: [String: Any]) -> Data { (try? JSONSerialization.data(withJSONObject: object)) ?? Data() }
        let submitted = CallableJSON.instant(now.addingTimeInterval(-300))
        var stranger = (try? JSONSerialization.jsonObject(with: intakePlaintext(now: now)) as? [String: Any]) ?? [:]
        stranger["bookingId"] = "bk-unknown"
        return [
            SealedFixture(
                id: checkinItemID, kind: .checkin, bookingID: helenaBookingID, minutesAgo: 8,
                plaintext: json([
                    "schema": 1, "bookingId": helenaBookingID, "feeling": "reaction",
                    "note": "My cheeks are red since this morning.", "submittedAt": submitted
                ])
            ),
            SealedFixture(
                id: deletionItemID, kind: .datarequest, bookingID: camilaBookingID, minutesAgo: 6,
                plaintext: json([
                    "schema": 1, "bookingId": camilaBookingID, "request": "delete", "name": "Camila Rocha",
                    "phone": "+5511977770002", "submittedAt": submitted
                ])
            ),
            SealedFixture(
                id: unmatchedItemID, kind: .intake, bookingID: "bk-unknown", minutesAgo: 4, plaintext: json(stranger)
            )
        ]
    }

    // MARK: - fix-booking-status (`-uiInbox clientOnTheWeb` and `-uiInbox linkVisit`)

    static let linkVisitBookingID = "bk-bianca"

    /// D236: the address Bianca sent sealed for her home visit (`homeVisitAddress`).
    static func homeVisitAddress(now: Date) -> SealedFixture {
        let address: [String: Any] = [
            "country": "BR", "street": "Rua das Flores 120", "extra": "apto 42", "area": "Jardins",
            "city": "São Paulo", "postal": "01310-100", "directions": "Blue gate, ring 42"
        ]
        let payload: [String: Any] = [
            "schema": 1, "bookingId": linkVisitBookingID, "address": address,
            "submittedAt": ISO8601DateFormatter().string(from: now.addingTimeInterval(-3_600))
        ]
        return SealedFixture(
            id: "it-address-bianca", kind: .address, bookingID: linkVisitBookingID, minutesAgo: 60,
            plaintext: (try? JSONSerialization.data(withJSONObject: payload)) ?? Data()
        )
    }

    /// Bianca's confirmed booking from the link, half an hour from now: the next visit on Home.
    static func linkVisit(now: Date) -> IncomingBooking {
        let start = now.addingTimeInterval(30 * 60)
        return IncomingBooking(
            id: linkVisitBookingID, status: .confirmed, serviceId: glowServiceID, serviceName: "Consultation",
            durationMinutes: 30, startsAt: start, endsAt: start.addingTimeInterval(30 * 60),
            timeZoneID: zone.identifier,
            client: .init(name: "Bianca Lopes", phone: "+5511977770007", email: "bianca@example.com", locale: "pt-BR"),
            policy: .standard, createdAt: now.addingTimeInterval(-2 * 86_400)
        )
    }

    /// `clientMovesOnTheWeb` (D202): from eight seconds after the app's first read, Bianca's booking is moved.
    static func movedWhileTheAppIsOpen(
        _ bookings: [IncomingBooking], firstRead: Date, now: Date
    ) -> [IncomingBooking] {
        guard now.timeIntervalSince(firstRead) >= 8 else { return bookings }
        return bookings.map {
            $0.id == linkVisitBookingID && $0.rescheduleCount == 0 ? movedOnTheWeb($0, now: now) : $0
        }
    }

    /// What the owner saw on 2026-12-07: the client moved her booking on the web (to the next day), still confirmed.
    static func movedOnTheWeb(_ booking: IncomingBooking, now: Date) -> IncomingBooking {
        var changed = booking
        changed.startsAt = booking.startsAt.addingTimeInterval(86_400)
        changed.endsAt = booking.endsAt.addingTimeInterval(86_400)
        changed.rescheduleCount += 1
        changed.updatedAt = now
        return changed
    }

    /// What the owner saw on 2026-10-12: on her manage page the client first moved the booking to another day, then
    /// cancelled it.
    static func movedThenCancelledOnTheWeb(_ booking: IncomingBooking, now: Date) -> IncomingBooking {
        var changed = booking
        changed.startsAt = booking.startsAt.addingTimeInterval(20 * 86_400)
        changed.endsAt = booking.endsAt.addingTimeInterval(20 * 86_400)
        changed.rescheduleCount += 1
        changed.status = .cancelledByClient
        changed.cancelledBy = "client"
        changed.cancelledAt = now
        changed.isLateCancellation = false
        changed.updatedAt = now
        return changed
    }

    private static func at(days: Int, hour: Int, minutes: Int = 0, now: Date) -> Date {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = zone
        let day = calendar.startOfDay(for: now.addingTimeInterval(TimeInterval(days * 86_400)))
        return calendar.date(bySettingHour: hour, minute: minutes, second: 0, of: day) ?? day
    }
}
#endif
