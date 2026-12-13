//
//  MailboxAlertsTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

/// The "From your clients" section of Alerts: every opened message and every item that did not open becomes a card,
/// oldest first, and each card's action acknowledges it on the server.
@MainActor
@Suite("MailboxAlerts")
struct MailboxAlertsTests {
    private func checkin(
        _ id: String, minutesAgo: Double, feeling: String = "irritated", note: String? = " Red "
    ) -> MailboxMessage {
        MailboxMessage(
            id: id, bookingId: "bk-1", content: .checkin(feeling: feeling, note: note, photo: nil),
            receivedAt: TestClock.now.addingTimeInterval(-minutesAgo * 60), submittedAt: nil
        )
    }

    private func makeAlerts(
        vault: VaultService, mailbox: MailboxService, photos: any PhotoProcessing = FakePhotoProcessing()
    ) -> AlertsViewModel {
        let permissions = PermissionService(provider: FakePermissionStatusProvider(status: .granted))
        let appointments = AppointmentService(vault: vault)
        let notifications = NotificationService(
            appointments: appointments, vault: vault, permissions: permissions, profile: ProfileService(vault: vault),
            prefs: FixedNotificationPrefsStore(), scheduler: FakeNotificationScheduler(), now: { TestClock.now }
        )
        return AlertsViewModel(
            settings: CalendarSettings(profile: nil, fallbackTimeZoneID: "America/Sao_Paulo"),
            digest: AgendaDigestService(
                appointments: appointments, timeBlocks: TimeBlockService(vault: vault), vault: vault
            ),
            bookingSetup: BookingSetupService(vault: vault), permissions: permissions, notifications: notifications,
            prefs: FixedNotificationPrefsStore(), mailbox: mailbox, vault: vault, photos: photos
        )
    }

    @Test("Messages first, oldest first, then what did not open; notes are trimmed and blanks dropped")
    func order() {
        let request = MailboxMessage(
            id: "dr-1", bookingId: "bk-2",
            content: .dataRequest(request: "delete", name: "Ana Costa", phone: "+5511981234410", note: "  "),
            receivedAt: TestClock.now.addingTimeInterval(-3_600), submittedAt: nil
        )
        let alerts = MailboxAlerts.make(
            messages: [checkin("ck-new", minutesAgo: 5), request, checkin("ck-old", minutesAgo: 90, feeling: "weird")],
            undecryptable: [
                UndecryptableItem(id: "u-2", kind: .intake, reason: .unmatched, at: TestClock.now),
                UndecryptableItem(id: "u-1", kind: .intake, reason: .openFailed, at: TestClock.days(-1))
            ],
            imports: []
        )

        #expect(alerts.items.map(\.id) == ["ck-old", "dr-1", "ck-new", "u-1", "u-2"])
        #expect(alerts.items[0] == .checkin(id: "ck-old", feeling: .okay, note: "Red", photo: nil, who: nil))
        #expect(alerts.items[1] == .dataRequest(
            id: "dr-1", isDeletion: true, name: "Ana Costa", phone: "+5511981234410", note: nil, who: nil
        ))
        #expect(alerts.items[3] == .unopened(id: "u-1"))
        #expect(alerts.items[4] == .unmatched(id: "u-2", isForm: true))
        #expect(alerts.items.filter(\.isMessage).count == 3)
    }

    @Test("Imported forms alone make the section appear; nothing at all keeps it away")
    func emptiness() {
        let imported = HealthFormImport(id: "it-1", clientID: UUID(), formID: UUID(), at: TestClock.now)
        #expect(!MailboxAlerts.make(messages: [], undecryptable: [], imports: [imported]).isEmpty)
        #expect(MailboxAlerts.make(messages: [], undecryptable: [], imports: []).isEmpty)
    }

    @Test("A matched message names her client and the visit; a match to a client who is gone names nobody")
    func namesTheClient() {
        let ana = UUID()
        let visit = UUID()
        var known = checkin("ck-1", minutesAgo: 5, feeling: "reaction")
        known.match = MailboxClientMatch(
            clientID: ana, appointmentID: visit, serviceID: nil, serviceName: "Glow Facial", visitStart: TestClock.now
        )
        var gone = checkin("ck-2", minutesAgo: 1)
        gone.match = MailboxClientMatch(clientID: UUID())

        let alerts = MailboxAlerts.make(
            messages: [known, gone], undecryptable: [], imports: [], clientNames: [ana: "Ana Costa"]
        )

        let who = MailboxAlerts.Who(
            clientID: ana, name: "Ana Costa", appointmentID: visit, serviceName: "Glow Facial",
            visitStart: TestClock.now
        )
        #expect(alerts.items[0] == .checkin(id: "ck-1", feeling: .reaction, note: "Red", photo: nil, who: who))
        #expect(alerts.items[1] == .checkin(id: "ck-2", feeling: .irritated, note: "Red", photo: nil, who: nil))
        #expect(MailboxAlerts.Feeling.reaction.needsAttention && MailboxAlerts.Feeling.irritated.needsAttention)
        #expect(!MailboxAlerts.Feeling.good.needsAttention && !MailboxAlerts.Feeling.okay.needsAttention)
        #expect(who.firstName == "Ana")
    }

    @Test("D82, SEC-04: a likely client is offered apart from a sure one; a number that does not agree names nobody")
    func likelyAndMismatch() {
        let ana = UUID()
        var looksLike = checkin("ck-1", minutesAgo: 5)
        looksLike.likely = MailboxClientMatch(clientID: ana)
        var request = MailboxMessage(
            id: "dr-1", bookingId: "bk-2",
            content: .dataRequest(request: "copy", name: "Ana", phone: "+5511900000000", note: nil),
            receivedAt: TestClock.now, submittedAt: nil
        )
        request.numberMismatch = true
        var sure = request
        sure = MailboxMessage(
            id: "dr-2", bookingId: "bk-1", content: request.content, receivedAt: TestClock.now, submittedAt: nil
        )
        sure.match = MailboxClientMatch(clientID: ana)

        let alerts = MailboxAlerts.make(
            messages: [looksLike, request, sure], undecryptable: [], imports: [], clientNames: [ana: "Ana Costa"],
            clientPhones: [ana: "+5511981234410"]
        )

        let who = MailboxAlerts.Who(clientID: ana, name: "Ana Costa", phoneE164: "+5511981234410")
        #expect(alerts.items[0] == .checkin(
            id: "ck-1", feeling: .irritated, note: "Red", photo: nil, who: nil, likely: who
        ))
        #expect(alerts.items.contains(.dataRequest(
            id: "dr-1", isDeletion: false, name: "Ana", phone: "+5511900000000", note: nil, who: nil,
            numberMismatch: true
        )))
        #expect(alerts.items.contains(.dataRequest(
            id: "dr-2", isDeletion: false, name: "Ana", phone: "+5511900000000", note: nil, who: who
        )), "Tell writes to her number on file, not the typed one")
    }

    @Test("Each imported form is its own card with the client's name and the form it opens, oldest first")
    func importedForms() {
        let ana = UUID()
        let gone = UUID()
        let anaForm = UUID()
        let goneForm = UUID()
        let alerts = MailboxAlerts.make(
            messages: [], undecryptable: [],
            imports: [
                HealthFormImport(id: "f2", clientID: gone, formID: goneForm, at: TestClock.now),
                HealthFormImport(id: "f1", clientID: ana, formID: anaForm, at: TestClock.days(-1))
            ],
            clientNames: [ana: "Ana Costa"]
        )
        #expect(alerts.imported == [
            MailboxAlerts.Imported(id: "f1", clientID: ana, formID: anaForm, name: "Ana Costa"),
            MailboxAlerts.Imported(id: "f2", clientID: gone, formID: goneForm, name: nil)
        ])
        #expect(alerts.imported.count == 2)
    }

    @Test("A notification's place is shown once its card or the records owed are on the list")
    func focus() {
        let alerts = MailboxAlerts.make(messages: [checkin("ck-1", minutesAgo: 1)], undecryptable: [], imports: [])
        #expect(AlertsFocus.mailboxItem(id: "ck-1").isShown(in: alerts, recordsOwed: false))
        #expect(!AlertsFocus.mailboxItem(id: "ck-9").isShown(in: alerts, recordsOwed: true))
        #expect(AlertsFocus.recordsOwed.isShown(in: .empty, recordsOwed: true))
        #expect(!AlertsFocus.recordsOwed.isShown(in: alerts, recordsOwed: false))
        #expect(AlertsFocus.recordsOwed.anchor != AlertsFocus.mailboxItem(id: "ck-1").anchor)
    }

    @Test("Handling a card: a message is acknowledged on the server; an unopened item leaves the list only (D201)")
    func resolveAcknowledges() async throws {
        let rig = try await MailboxRig.make()
        defer { rig.cleanUp() }
        let payload: [String: Any] = ["schema": 1, "bookingId": MailboxRig.bookingID, "request": "copy",
                                      "name": "Ana Costa", "phone": "+5511981234410"]
        let request = try rig.keys.seal(payload, kind: .datarequest, itemId: "dr-1")
        let stranger = try FakeInboxKeys().seal(MailboxRig.intake(), kind: .intake, itemId: "u-1")
        await rig.repository.setMailbox([
            MailboxRig.item(request, kind: .datarequest, id: "dr-1"), MailboxRig.item(stranger, id: "u-1")
        ])
        await rig.start()
        let alerts = MailboxAlerts.make(
            messages: rig.mailbox.messages, undecryptable: rig.mailbox.undecryptable, imports: rig.mailbox.imports
        )
        #expect(alerts.items.map(\.id) == ["dr-1", "u-1"])
        let viewModel = makeAlerts(vault: rig.inbox.vault, mailbox: rig.mailbox)
        #expect(viewModel.mailboxAlerts == alerts)

        for item in alerts.items { viewModel.resolve(item) }

        #expect(viewModel.mailboxAlerts.isEmpty)
        let repository = rig.repository
        #expect(await Wait.until { await repository.writes.contains("acknowledgeMailboxItem:dr-1") })
        #expect(!(await repository.writes.contains("acknowledgeMailboxItem:u-1")), "her other iPhone may open it")
    }

    @Test("Keeping a check-in puts the note and the photo in the record, then acknowledges it (FT-10)")
    func keepPutsItInTheRecord() async throws {
        let rig = try await MailboxRig.make()
        defer { rig.cleanUp() }
        let payload: [String: Any] = [
            "schema": 1, "bookingId": MailboxRig.bookingID, "feeling": "irritated", "note": "A bit red",
            "photoJpeg": Data([1, 2, 3]).base64EncodedString(), "submittedAt": "2026-10-01T11:00:00.000Z"
        ]
        let envelope = try rig.keys.seal(payload, kind: .checkin, itemId: "ck-1")
        await rig.repository.setMailbox([MailboxRig.item(envelope, kind: .checkin, id: "ck-1")])
        await rig.start()
        let viewModel = makeAlerts(vault: rig.inbox.vault, mailbox: rig.mailbox)
        viewModel.start()
        await Wait.untilMain {
            if case .checkin(_, _, _, _, let who, _)? = viewModel.mailboxAlerts.items.first { return who != nil }
            return false
        }
        let item = try #require(viewModel.mailboxAlerts.items.first)

        await viewModel.keepAsync(item)

        let repository = try rig.vaultRepository()
        let kept = try #require(try await repository.checkins(for: rig.clientID).first)
        #expect(kept.feeling == .irritated)
        #expect(kept.note == "A bit red")
        #expect(kept.sourceID == "ck-1")
        let photo = try #require(try await repository.photos(for: rig.clientID).first)
        #expect(kept.photoID == photo.id)
        #expect(photo.visibility == .professionalOnly)
        #expect(viewModel.mailboxAlerts.isEmpty)
        let inbox = rig.repository
        #expect(await Wait.until { await inbox.writes.contains("acknowledgeMailboxItem:ck-1") })
    }

    @Test("A check-in that cannot be kept stays on Alerts and on the server")
    func keepFailureKeepsTheItem() async throws {
        let rig = try await MailboxRig.make()
        defer { rig.cleanUp() }
        let payload: [String: Any] = [
            "schema": 1, "bookingId": MailboxRig.bookingID, "feeling": "good",
            "photoJpeg": Data([1, 2, 3]).base64EncodedString(), "submittedAt": "2026-10-01T11:00:00.000Z"
        ]
        let envelope = try rig.keys.seal(payload, kind: .checkin, itemId: "ck-1")
        await rig.repository.setMailbox([MailboxRig.item(envelope, kind: .checkin, id: "ck-1")])
        await rig.start()
        let viewModel = makeAlerts(
            vault: rig.inbox.vault, mailbox: rig.mailbox, photos: FakePhotoProcessing(fails: true)
        )
        viewModel.start()
        await Wait.untilMain {
            if case .checkin(_, _, _, _, let who, _)? = viewModel.mailboxAlerts.items.first { return who != nil }
            return false
        }
        let item = try #require(viewModel.mailboxAlerts.items.first)

        await viewModel.keepAsync(item)

        #expect(viewModel.keepFailed)
        #expect(viewModel.mailboxAlerts.items.map(\.id) == ["ck-1"])
        #expect(try await rig.vaultRepository().checkins(for: rig.clientID).isEmpty)
        #expect(await rig.repository.writes.isEmpty)
    }
}
