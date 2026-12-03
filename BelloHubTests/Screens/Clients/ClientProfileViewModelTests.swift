//
//  ClientProfileViewModelTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

@MainActor
@Suite("ClientProfileViewModel", .serialized)
struct ClientProfileViewModelTests {
    private func makeModel(_ world: ClientsWorld, client: Client, phone: FakePhoneLauncher = FakePhoneLauncher())
        -> ClientProfileViewModel {
        ClientProfileViewModel(
            clientID: client.id, vault: world.vault, profile: world.profile, phone: phone, now: { TestClock.now }
        )
    }

    private func loaded(_ model: ClientProfileViewModel) async -> Bool {
        await Wait.untilMain { model.snapshot != nil && !model.isLoading }
    }

    @Test("The profile loads the client, her habits and her last and next visit")
    func loads() async throws {
        let world = try await ClientsWorld.make()
        let ana = makeListedClient(name: "Ana Costa", phone: "+5511981234410")
        try await world.repository.save(ana)
        try await world.repository.save(makeAppointment(clientID: ana.id, daysFromNow: -30, serviceName: "Glow Facial"))
        try await world.repository.save(makeAppointment(clientID: ana.id, daysFromNow: 2, status: .booked))
        let model = makeModel(world, client: ana)

        model.startListening()
        defer { model.stopListening() }

        #expect(await loaded(model))
        let snapshot = try #require(model.snapshot)
        #expect(snapshot.client.name == "Ana Costa")
        #expect(snapshot.habits.visits == 1)
        #expect(snapshot.lastVisit?.serviceName == "Glow Facial")
        #expect(snapshot.nextAppointment != nil)
        #expect(!model.isLoading && !model.isMissing && model.errorMessage == nil)
    }

    @Test("Para ver with several things opens History with every line, new first, until she picks a chip (D128)")
    func newFirstUntilAChip() async throws {
        let world = try await ClientsWorld.make()
        let ana = makeListedClient(name: "Ana Costa")
        let model = makeModel(world, client: ana)
        model.section = .photos
        model.chooseFilter(.visits)

        model.showNewFirst()
        #expect(model.section == .history && model.timelineFilter == .all && model.showsNewFirst)
        #expect(model.newFirstRequests == 1)
        model.chooseFilter(.checkins)
        #expect(model.timelineFilter == .checkins && !model.showsNewFirst)
        model.showNewFirst()
        #expect(model.newFirstRequests == 2, "asking again scrolls again")
    }

    @Test("A change in History opens About with its field marked (7G)")
    func opensAboutFromAChange() async throws {
        let model = makeModel(try await ClientsWorld.make(), client: makeListedClient(name: "Ana Costa"))
        model.showAbout(fieldKey: "routine")
        #expect(model.section == .info && model.highlightedField == "routine")
    }

    @Test("A client field answer is kept on the client, and an emptied one is removed (D128)")
    func savesAClientField() async throws {
        let world = try await ClientsWorld.make()
        let ana = makeListedClient(name: "Ana Costa")
        try await world.repository.save(ana)
        let model = makeModel(world, client: ana)
        model.startListening()
        defer { model.stopListening() }
        #expect(await loaded(model))

        let entry = RecordFieldEntry(key: "skin", name: "Skin type", kind: .text, value: "Oily")
        #expect(await model.saveField(entry))
        #expect(await Wait.untilMain { model.snapshot?.client.fieldEntries?.first?.value == "Oily" })
        #expect(try await world.repository.client(id: ana.id)?.fieldEntries?.map(\.key) == ["skin"])

        var emptied = entry
        emptied.value = " "
        #expect(await model.saveField(emptied))
        #expect(await Wait.untilMain { model.snapshot?.client.fieldEntries?.isEmpty == true })
    }

    @Test("An answer the vault cannot keep says so to the sheet, which stays open, and shows no toast (14K)")
    func unsavedAnswerIsToldToTheSheet() async {
        let world = ClientsWorld.unavailable()
        let model = ClientProfileViewModel(clientID: UUID(), vault: world.vault, profile: world.profile)
        let probe = SettingsToastProbe()
        let entry = RecordFieldEntry(key: "skin", name: "Skin type", kind: .text, value: "Oily")
        #expect(await !model.saveField(entry, toasts: probe.service))
        #expect(probe.current == nil)
    }

    @Test("A kept answer is said without the client's name, and an emptied one says it was removed")
    func savedAnswerToasts() async throws {
        let world = try await ClientsWorld.make()
        let ana = makeListedClient(name: "Ana Costa")
        try await world.repository.save(ana)
        let model = makeModel(world, client: ana)
        let probe = SettingsToastProbe()
        var entry = RecordFieldEntry(key: "skin", name: "Skin type", kind: .text, value: "Oily")
        #expect(await model.saveField(entry, toasts: probe.service))
        #expect(probe.message == ClientRecordToast.saved.message)
        #expect(!ClientRecordToast.allCases.contains { $0.message.contains("Ana") })
        entry.value = ""
        #expect(await model.saveField(entry, toasts: probe.service))
        #expect(probe.message == ClientRecordToast.removed.message)
    }

    @Test("An answer never writes back an older copy of the client another screen changed meanwhile")
    func answerKeepsOtherChanges() async throws {
        let world = try await ClientsWorld.make()
        var ana = makeListedClient(name: "Ana Costa")
        try await world.repository.save(ana)
        let model = makeModel(world, client: ana)
        ana.allergies = ["Latex"]
        try await world.repository.save(ana)
        let entry = RecordFieldEntry(key: "skin", name: "Skin type", kind: .text, value: "Oily")
        #expect(await model.saveField(entry))
        #expect(try await world.repository.client(id: ana.id)?.allergies == ["Latex"])
    }

    @Test("An edit shows at once: the profile follows the client record")
    func followsTheClient() async throws {
        let world = try await ClientsWorld.make()
        let ana = makeListedClient(name: "Ana Costa")
        try await world.repository.save(ana)
        let model = makeModel(world, client: ana)
        model.startListening()
        defer { model.stopListening() }
        #expect(await loaded(model))

        var renamed = ana
        renamed.name = "Ana C. Costa"
        renamed.sensitivities = ["Cheeks"]
        try await world.repository.save(renamed)

        #expect(await Wait.untilMain { model.snapshot?.client.name == "Ana C. Costa" })
        #expect(model.snapshot?.client.sensitivities == ["Cheeks"])
    }

    @Test("A new appointment shows at once: the profile follows the calendar")
    func followsAppointments() async throws {
        let world = try await ClientsWorld.make()
        let ana = makeListedClient(name: "Ana Costa")
        try await world.repository.save(ana)
        let model = makeModel(world, client: ana)
        model.startListening()
        defer { model.stopListening() }
        #expect(await loaded(model))
        #expect(model.snapshot?.nextAppointment == nil)

        try await world.repository.save(makeAppointment(clientID: ana.id, daysFromNow: 5, status: .confirmed))

        #expect(await Wait.untilMain { model.snapshot?.nextAppointment != nil })
    }

    // MARK: - Timeline

    @Test("A walk-in visit recorded with no appointment and no portal shows on the timeline with its photos")
    func walkInVisit() async throws {
        let world = try await ClientsWorld.make()
        let ana = makeListedClient(name: "Ana")
        try await world.repository.save(ana)
        let record = TreatmentRecord(clientID: ana.id, serviceName: "Brows", createdAt: TestClock.now,
                                     performedAt: TestClock.days(-1), technique: "Henna")
        try await world.repository.save(record)
        let photo = Photo(id: UUID(), clientID: ana.id, recordID: record.id, takenAt: TestClock.now, kind: .after,
                          visibility: .professionalOnly)
        try await world.repository.save(photo, data: PhotoData(image: Data([1]), thumbnail: Data([2])))
        let model = makeModel(world, client: ana)
        model.startListening()
        defer { model.stopListening() }

        #expect(await Wait.untilMain { model.timeline.lastVisit?.id == record.id })
        #expect(model.timeline.lastVisit?.photos.map(\.id) == [photo.id])
        #expect(model.timeline.lastVisit?.visitDate.source == .recorded)
        #expect(model.section == .history, "History opens first")
        #expect(await model.thumbnail(for: photo) == Data([2]))
    }

    @Test("Registering from the record starts a visit with no appointment; a pending booking starts its own")
    func requests() async throws {
        let world = try await ClientsWorld.make()
        let ana = makeListedClient(name: "Ana")
        try await world.repository.save(ana)
        let done = makeAppointment(clientID: ana.id, daysFromNow: -1)
        try await world.repository.save(done)
        let model = makeModel(world, client: ana)
        model.startListening()
        defer { model.stopListening() }

        #expect(await Wait.untilMain { model.timeline.pendingRecords.map(\.id) == [done.id] })
        #expect(model.newVisitRequest.appointmentID == nil)
        #expect(model.newVisitRequest.clientID == ana.id)
        #expect(model.pendingRecordRequest(for: done).appointmentID == done.id)
    }

    @Test("A client who is gone (merged or deleted) is said to be gone, not shown empty")
    func missingClient() async throws {
        let world = try await ClientsWorld.make()
        let model = makeModel(world, client: makeListedClient())

        model.startListening()
        defer { model.stopListening() }

        #expect(await Wait.untilMain { model.isMissing })
        #expect(model.snapshot == nil && !model.isLoading)
    }

    @Test("A profile that is open when the client is deleted turns into the 'gone' state")
    func deletedWhileOpen() async throws {
        let world = try await ClientsWorld.make()
        let ana = makeListedClient(name: "Ana")
        try await world.repository.save(ana)
        let model = makeModel(world, client: ana)
        model.startListening()
        defer { model.stopListening() }
        #expect(await loaded(model))

        try await world.repository.deleteClient(id: ana.id)

        #expect(await Wait.untilMain { model.isMissing })
    }

    @Test("A vault that cannot be opened is an error")
    func unavailableVault() {
        let (vault, profile) = ClientsWorld.unavailable()
        let model = ClientProfileViewModel(clientID: UUID(), vault: vault, profile: profile, phone: FakePhoneLauncher())

        model.startListening()

        #expect(model.errorMessage != nil && !model.isLoading)
    }

    // MARK: - Call

    @Test("Call places the call to her number in international form")
    func call() async throws {
        let world = try await ClientsWorld.make()
        let ana = makeListedClient(name: "Ana", phone: "+5511981234410")
        try await world.repository.save(ana)
        let phone = FakePhoneLauncher()
        let model = makeModel(world, client: ana, phone: phone)
        await model.refreshAsync()

        #expect(model.canCall)
        await model.callAsync()

        #expect(phone.dialed == ["+5511981234410"])
        #expect(!model.callFailed)
    }

    @Test("A phone that cannot call is said so, and the message can be dismissed")
    func callFailure() async throws {
        let world = try await ClientsWorld.make()
        let ana = makeListedClient(name: "Ana", phone: "+5511981234410")
        try await world.repository.save(ana)
        let phone = FakePhoneLauncher()
        phone.canPlaceCalls = false
        let model = makeModel(world, client: ana, phone: phone)
        await model.refreshAsync()

        await model.callAsync()
        #expect(model.callFailed)

        model.dismissCallFailure()
        #expect(!model.callFailed)
    }

    @Test("Without a number there is no Call, and nothing is dialed")
    func noNumber() async throws {
        let world = try await ClientsWorld.make()
        let ana = makeListedClient(name: "Ana")
        try await world.repository.save(ana)
        let phone = FakePhoneLauncher()
        let model = makeModel(world, client: ana, phone: phone)
        await model.refreshAsync()

        await model.callAsync()

        #expect(!model.canCall && phone.dialed.isEmpty)
    }

    // MARK: - Labels

    @Test("The labels under her name resolve her tags by name")
    func chips() async throws {
        let world = try await ClientsWorld.make()
        let tag = try #require(world.tags.first)
        var ana = makeListedClient(name: "Ana", tagIDs: [tag.id])
        ana.onlineBookingStopped = true
        try await world.repository.save(ana)
        let model = makeModel(world, client: ana)
        await model.refreshAsync()

        #expect(model.chips == [.tag(tag.name), .onlineBookingStopped])
    }
}
