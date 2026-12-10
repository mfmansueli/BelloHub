//
//  RemoteInboxRepositoryTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

/// How the app reads her bookings from the server and tells it about her own changes (fix-booking-status): every
/// booking reaches the phone however many there are, one unreadable document hides nothing, and the owner calls match
/// the server's own schema (a strict schema refuses an extra or a null field).
@Suite("RemoteInboxRepository")
struct RemoteInboxRepositoryTests {
    private func makeRow(
        id: String, startsAt: Date, status: String = "confirmed", extra: [String: Any] = [:]
    ) -> FakeFirestoreClient.Row {
        let endsAt = startsAt.addingTimeInterval(3_600)
        var object: [String: Any] = [
            "id": id, "status": status, "serviceId": "svc", "serviceName": "Brow lamination", "durationMinutes": 60,
            "startsAt": CallableJSON.instant(startsAt), "endsAt": CallableJSON.instant(endsAt),
            "timeZoneID": "America/Sao_Paulo", "client": ["name": "Ana Costa", "phone": "+5511981234410"],
            "rescheduleCount": 0, "createdAt": CallableJSON.instant(TestClock.days(-5)),
            "updatedAt": CallableJSON.instant(TestClock.now)
        ]
        object.merge(extra) { _, new in new }
        let json = (try? JSONSerialization.data(withJSONObject: object)) ?? Data()
        return FakeFirestoreClient.Row(id: id, startsAt: startsAt, json: json)
    }

    private struct Rig {
        let client = FakeCallableClient()
        let firestore = FakeFirestoreClient()
        var repository: RemoteInboxRepository { RemoteInboxRepository(client: client, firestore: firestore) }
    }

    @Test("Stopping online booking for a client matches the server's schema")
    func onlineBookingStopped() async throws {
        let rig = Rig()
        rig.client.answer("setOnlineBookingStopped", with: #"{"ok":true}"#)
        try await rig.repository.setOnlineBookingStopped(phone: "+5511987654321", stopped: true)
        let call = try #require(rig.client.calls.first)
        #expect(call.function == "setOnlineBookingStopped")
        #expect(call.object["phone"] as? String == "+5511987654321")
        #expect(call.object["stopped"] as? Bool == true)
        #expect(try ServerContract.violations(of: call.body, for: call.function).isEmpty)
    }

    @Test("Holding new online clients matches the server's schema (D61)")
    func holdNewClients() async throws {
        let rig = Rig()
        rig.client.answer("setHoldNewClients", with: #"{"ok":true}"#)
        try await rig.repository.setHoldNewClients(true)
        let call = try #require(rig.client.calls.first)
        #expect(call.function == "setHoldNewClients")
        #expect(call.object["hold"] as? Bool == true)
        #expect(try ServerContract.violations(of: call.body, for: call.function).isEmpty)
    }

    @Test("Her notification choices match the server's schema, with no quiet hours left out (SET-02)")
    func notificationPrefs() async throws {
        let rig = Rig()
        rig.client.answer("setNotificationPrefs", with: #"{"ok":true}"#)
        try await rig.repository.setNotificationPrefs(ServerNotificationPrefs(
            newBookings: false, cancellations: true,
            quietHours: QuietHoursWindow(fromMinutes: 1_320, untilMinutes: 420), timeZoneID: "America/Sao_Paulo"
        ))
        try await rig.repository.setNotificationPrefs(ServerNotificationPrefs(
            newBookings: true, cancellations: true, quietHours: nil, timeZoneID: "Europe/Lisbon"
        ))
        let calls = rig.client.calls
        #expect(calls.count == 2)
        for call in calls {
            #expect(call.function == "setNotificationPrefs")
            #expect(try ServerContract.violations(of: call.body, for: call.function).isEmpty)
        }
        #expect(calls.last?.object["quietHours"] == nil)
    }

    @Test("More bookings than one page all arrive, each once, even when several share a start")
    func pages() async throws {
        let rig = Rig()
        let (repository, firestore) = (rig.repository, rig.firestore)
        let count = RemoteInboxRepository.pageLimit + 120
        let rows = (0..<count).map { index in
            // Pairs share a start (1-2, 3-4, ... 499-500), so the first page ends inside a pair.
            let start = TestClock.now.addingTimeInterval(Double((index + 1) / 2) * 1_800)
            return makeRow(id: String(format: "bk-%04d", index), startsAt: start)
        }
        firestore.set("bookings", rows: rows)

        let bookings = try await repository.bookings(uid: "u1", since: TestClock.days(-14))

        #expect(bookings.count == count)
        #expect(Set(bookings.map(\.id)).count == count)
        #expect(firestore.queries.count == 2)
    }

    @Test("One booking the app cannot read never hides the others, and a new server field or status is no failure")
    func toleratesUnknownShapes() async throws {
        let rig = Rig()
        let (repository, firestore) = (rig.repository, rig.firestore)
        firestore.set("bookings", rows: [
            makeRow(id: "broken", startsAt: TestClock.now, extra: ["startsAt": "not a date"]),
            makeRow(id: "cancelled", startsAt: TestClock.now, status: "cancelledByClient", extra: [
                "verification": "whatsapp", "reference": "K7Q2M", "lastClientAction": ["kind": "cancelled"],
                "somethingNew": ["nested": true]
            ]),
            makeRow(id: "future", startsAt: TestClock.now, status: "someStatusFromLater")
        ])

        let bookings = try await repository.bookings(uid: "u1", since: TestClock.days(-14))

        #expect(bookings.map(\.id) == ["cancelled", "future"])
        #expect(bookings.first?.status == .cancelledByClient)
        #expect(bookings.last?.status == .pendingApproval, "an unknown status never puts anything in the calendar")
    }

    @Test("One booking is read by id; a missing one is nil")
    func bookingByID() async throws {
        let rig = Rig()
        let (repository, firestore) = (rig.repository, rig.firestore)
        firestore.set("bookings", rows: [makeRow(id: "bk-1", startsAt: TestClock.now, status: "cancelledByPro")])

        let found = try await repository.booking(uid: "u1", id: "bk-1")
        let missing = try await repository.booking(uid: "u1", id: "bk-2")

        #expect(found?.status == .cancelledByPro)
        #expect(missing == nil)
    }

    @Test("Her cancel, move, no-show and forgive match the server's schemas")
    func ownerCallsMatchContract() async throws {
        let rig = Rig()
        let (repository, client) = (rig.repository, rig.client)
        client.answer("cancelBookingByOwner", with: #"{"status":"cancelled"}"#)
        client.answer(
            "moveBookingByOwner", with: #"{"startsAt":"2026-10-03T13:00:00.000Z","endsAt":"2026-10-03T14:00:00.000Z"}"#
        )
        client.answer("markNoShow", with: #"{"counted":1}"#)
        let mark = UUID()

        try await repository.cancelBookingByOwner(id: "bk-1", byClient: false)
        try await repository.moveBookingByOwner(id: "bk-1", startsAt: TestClock.now)
        try await repository.markNoShow(
            phone: "+5511981234410", markId: mark, markedAt: TestClock.now, bookingId: "bk-1"
        )
        try await repository.forgiveNoShow(phone: "+5511981234410", markId: mark)

        let calls = client.calls
        #expect(calls.map(\.function) == ["cancelBookingByOwner", "moveBookingByOwner", "markNoShow", "markNoShow"])
        for call in calls {
            #expect(try ServerContract.violations(of: call.body, for: call.function).isEmpty, "\(call.function)")
        }
        #expect(calls[2].object["action"] as? String == "mark")
        #expect(calls[2].object["bookingId"] as? String == "bk-1")
        #expect(calls[2].object["markId"] as? String == mark.uuidString.lowercased())
        #expect(calls[3].object["action"] as? String == "forgive")
        #expect(calls[3].object["bookingId"] == nil, "a missing field is left out, never sent as null")
    }

    @Test("Her undo of a no-show or a cancel, and a new service, match the server's schemas (WORK-06/07)")
    func undoAndEditMatchContract() async throws {
        let rig = Rig()
        let (repository, client) = (rig.repository, rig.client)
        client.answer("markNoShow", with: #"{"counted":0}"#)
        client.answer("restoreBookingByOwner", with: #"{"status":"confirmed"}"#)
        client.answer("updateBookingByOwner", with: #"{"endsAt":"2026-10-03T14:30:00.000Z"}"#)
        var visit = Appointment(
            clientID: UUID(), serviceID: UUID(), serviceName: "Deep Cleansing", startsAt: TestClock.now,
            endsAt: TestClock.now.addingTimeInterval(90 * 60), totalMinutes: 90, status: .confirmed,
            origin: .bookingLink, bookingID: "bk-1", createdAt: TestClock.days(-1)
        )
        visit.serviceMinutes = 90
        visit.serviceTiming = VisitTiming(prepMinutes: 10)
        let change = try #require(BookingServiceChange(appointment: visit))

        try await repository.unmarkNoShow(phone: "+5511981234410", markId: UUID(), bookingId: "bk-1")
        try await repository.restoreBookingByOwner(id: "bk-1")
        try await repository.updateBookingByOwner(change)

        let calls = client.calls
        #expect(calls.map(\.function) == ["markNoShow", "restoreBookingByOwner", "updateBookingByOwner"])
        for call in calls {
            #expect(try ServerContract.violations(of: call.body, for: call.function).isEmpty, "\(call.function)")
        }
        #expect(calls[0].object["action"] as? String == "unmark")
        #expect(calls[0].object["bookingId"] as? String == "bk-1")
    }

    @Test("Her close of a link visit matches the server's schema, and its stub's TRY_AGAIN waits (JOURNEY-04)")
    func closeMatchesContract() async throws {
        let rig = Rig()
        let (repository, client) = (rig.repository, rig.client)
        client.answer("closeBookingByOwner", with: #"{"status":"completed"}"#)

        try await repository.closeBookingByOwner(BookingClose(bookingId: "bk-1", outcome: .completed))

        let call = try #require(client.calls.first)
        #expect(call.function == "closeBookingByOwner")
        #expect(call.object["outcome"] as? String == "completed")
        #expect(try ServerContract.violations(of: call.body, for: call.function).isEmpty)

        client.fail("closeBookingByOwner", with: .unavailable)
        await #expect(throws: BookingRepositoryError.busy) {
            try await repository.closeBookingByOwner(BookingClose(bookingId: "bk-1", outcome: .noShow))
        }
    }

    @Test("A booking that no longer holds time is refused for good, so the queue drops the change")
    func refusedCancel() async {
        let rig = Rig()
        let (repository, client) = (rig.repository, rig.client)
        client.fail("cancelBookingByOwner", with: .unexpected(code: "BOOKING_NOT_ACTIVE"))

        await #expect(throws: BookingRepositoryError.rejected) {
            try await repository.cancelBookingByOwner(id: "bk-1", byClient: false)
        }
    }

    @Test("A cancel she records for the client says so to the server, and her own leaves the field out (JOURNEY-02)")
    func cancelForTheClient() async throws {
        let rig = Rig()
        let (repository, client) = (rig.repository, rig.client)
        client.answer("cancelBookingByOwner", with: #"{"status":"cancelled"}"#)

        try await repository.cancelBookingByOwner(id: "bk-1", byClient: true)
        try await repository.cancelBookingByOwner(id: "bk-2", byClient: false)

        let calls = client.calls
        for call in calls {
            #expect(try ServerContract.violations(of: call.body, for: call.function).isEmpty)
        }
        #expect(calls.first?.object["by"] as? String == "client")
        #expect(calls.last?.object["by"] == nil)
    }

    @Test("A consent link with its visit, and a returning client's health link, match the server's schema (H2.2, W9)")
    func formLinkWithConsentAndVisit() async throws {
        let rig = Rig()
        rig.client.answer(
            "createFormLink",
            with: #"{"url":"https://bellohub.app/f/Formabcdefghijklmnopqr","expiresAt":"2027-01-09T12:00:00.000Z"}"#
        )
        let consent = try #require(PublicConsent(makeConsentForm()))
        let visit = FormLinkVisit(appointmentID: makeID(9), startsAt: TestClock.now, timeZoneID: "America/Sao_Paulo")
        let repository = rig.repository
        _ = try await repository.createFormLink(
            linkId: makeID(801).uuidString.lowercased(), content: .consent(consent), visit: visit,
            asksWhatChanged: false
        )
        _ = try await repository.createFormLink(
            linkId: makeID(802).uuidString.lowercased(), content: .health, visit: nil,
            asksWhatChanged: true
        )
        let calls = rig.client.calls
        #expect(calls.count == 2)
        for call in calls {
            #expect(try ServerContract.violations(of: call.body, for: call.function).isEmpty)
        }
        let first = try #require(calls.first?.object)
        let sentVisit = try #require(first["visit"] as? [String: Any])
        #expect(sentVisit["timeZone"] as? String == "America/Sao_Paulo" && sentVisit["appointmentID"] == nil)
        let sentConsent = first["consent"] as? [String: Any]
        #expect(sentConsent?["textHash"] as? String == consent.textHash && first["form"] == nil)
        let second = try #require(calls.last?.object)
        #expect(second["visit"] == nil && second["form"] == nil && second["consent"] == nil)
        #expect(second["update"] as? Bool == true && first["update"] == nil, "only a health link asks what changed")
    }

    @Test("A consent as her document, with initials and image use, matches the server's schema (D227)")
    func formLinkWithDocumentConsent() async throws {
        let rig = Rig()
        rig.client.answer(
            "createFormLink",
            with: #"{"url":"https://bellohub.app/f/Formabcdefghijklmnopqr","expiresAt":"2027-01-09T12:00:00.000Z"}"#
        )
        let page = ConsentAttachmentPage(sha256: String(repeating: "c", count: 64), width: 1131, height: 1600,
                                         byteCount: 90_000)
        var form = makeConsentForm()
        form.consent = FormConsentText(
            text: "", imageUse: "Photos of my treatment on my page.",
            attachment: ConsentAttachment(fileName: "termo.pdf", pages: [page, page]), asksInitials: true
        )
        let consent = try #require(PublicConsent(form))
        _ = try await rig.repository.createFormLink(
            linkId: makeID(803).uuidString.lowercased(), content: .consent(consent), visit: nil,
            asksWhatChanged: true
        )
        let call = try #require(rig.client.calls.first)
        #expect(try ServerContract.violations(of: call.body, for: call.function).isEmpty)
        let sent = try #require(call.object["consent"] as? [String: Any])
        #expect(sent["asksInitials"] as? Bool == true && sent["text"] as? String == "")
        #expect((sent["document"] as? [String: Any])?["pages"] is [Any])
    }
}
