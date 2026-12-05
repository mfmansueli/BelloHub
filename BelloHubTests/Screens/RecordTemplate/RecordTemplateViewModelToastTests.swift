//
//  RecordTemplateViewModelToastTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

/// Services for "ask this field only for…" whose read can be told to fail (S51). Only `services()` matters here.
private actor ServicesSource: AgendaRepository {
    struct Failure: Error {}

    private var stored: [Service]
    private var failsReads = false

    init(_ services: [Service]) { stored = services }

    func setFailsReads(_ value: Bool) { failsReads = value }

    nonisolated func appointments(in range: DateInterval) -> AsyncStream<[Appointment]> { AsyncStream { $0.finish() } }
    func loadAppointments(in range: DateInterval) async throws -> [Appointment] { [] }
    func appointments(for clientID: UUID) async throws -> [Appointment] { [] }
    func appointment(id: UUID) async throws -> Appointment? { nil }
    func save(_ appointment: Appointment) async throws {}
    func deleteAppointment(id: UUID) async throws {}

    func services() async throws -> [Service] {
        if failsReads { throw Failure() }
        return stored
    }

    func save(_ service: Service) async throws { stored.append(service) }
    func deleteService(id: UUID) async throws { stored.removeAll { $0.id == id } }
}

/// The Record fields results (docs/plans/toasts.md S50-S54): a switch that could not be saved goes back and offers
/// Try again with the same value; the sheets that close say what they kept; a failed services read says so.
@MainActor
@Suite("RecordTemplateViewModel toasts")
struct RecordTemplateViewModelToastTests {
    private struct Rig {
        let model: RecordTemplateViewModel
        let repository: FakeBusinessRepository
        let probe: SettingsToastProbe
    }

    private func makeRig(
        professions: [ProfessionID] = [.esthetician], services: (any AgendaRepository)? = nil
    ) async -> Rig {
        let repository = FakeBusinessRepository()
        await repository.seed(TagsRecordFixtures.result(professions: professions))
        let profile = ProfileService(repository: repository)
        await profile.load()
        let probe = SettingsToastProbe()
        let model = RecordTemplateViewModel(
            profile: profile, catalog: makeCatalog(), services: services, toasts: probe.service,
            now: { TestClock.now }
        )
        return Rig(model: model, repository: repository, probe: probe)
    }

    private func storedOn(_ rig: Rig, _ profession: ProfessionID = .esthetician) async -> [String]? {
        await rig.repository.storedRecordTemplate()?.enabledKeys(for: profession)
    }

    // MARK: - Autosave (S50)

    @Test("A switch the vault refuses goes back and says Couldn't save that change, with Try again")
    func failedSwitchToasts() async {
        let rig = await makeRig()
        await rig.repository.setFailsWrites(true)

        rig.model.setField("est.technique", on: true)

        #expect(await Wait.untilMain { rig.probe.current != nil })
        #expect(rig.probe.kind == .problem && rig.probe.message == SettingsToastText.saveFailed)
        #expect(rig.probe.actionTitle == .tryAgain)
        #expect(rig.model.counts(for: .esthetician).on == 1, "the switch is back where the vault has it")
        #expect(rig.model.errorMessage == nil, "the toast takes the place of the notice at the top of the list")
    }

    @Test("Try again writes the same switch with the same value")
    func tryAgainRepeatsTheSwitch() async {
        let rig = await makeRig()
        await rig.repository.setFailsWrites(true)
        rig.model.setField("est.technique", on: true)
        #expect(await Wait.untilMain { rig.probe.actionTitle == .tryAgain })
        await rig.repository.setFailsWrites(false)

        rig.probe.tapAction()

        #expect(await Wait.untilMain { rig.model.counts(for: .esthetician).on == 2 })
        let repository = rig.repository
        #expect(await Wait.until {
            await repository.storedRecordTemplate()?.enabledKeys(for: .esthetician) == ["est.skin", "est.technique"]
        })
        #expect(rig.probe.current == nil)
    }

    @Test("Try again keeps the profession of the switch she moved, even after she picked another chip")
    func tryAgainKeepsTheProfession() async {
        let rig = await makeRig(professions: [.esthetician, .hair])
        await rig.repository.setFailsWrites(true)
        let wasOn = rig.model.current("est.skin")?.isOn ?? false
        let formulaWasOn = await rig.repository.storedRecordTemplate()?.fields.first { $0.key == "hair.formula" }?.isOn
        rig.model.setField("est.skin", on: !wasOn)
        #expect(await Wait.untilMain { rig.probe.actionTitle == .tryAgain })
        await rig.repository.setFailsWrites(false)
        rig.model.select(.hair)

        rig.probe.tapAction()

        let repository = rig.repository
        #expect(await Wait.until {
            await repository.storedRecordTemplate()?.fields.first { $0.key == "est.skin" }?.isOn == !wasOn
        })
        let formula = await repository.storedRecordTemplate()?.fields.first { $0.key == "hair.formula" }
        #expect(formula?.isOn == formulaWasOn)
    }

    // MARK: - Sheets that close (S52-S54)

    @Test("Saving the options says Options saved; restoring says Options are back")
    func answersToasts() async {
        let rig = await makeRig()

        rig.model.setAnswers("est.skin", ["Oily"])
        #expect(await Wait.untilMain { rig.probe.message == RecordTemplateToast.answersSaved.message })
        #expect(rig.probe.kind == .done && rig.probe.actionTitle == nil)

        rig.model.restoreAnswers("est.skin")
        #expect(await Wait.untilMain { rig.probe.message == RecordTemplateToast.answersRestored.message })
    }

    @Test("A field added says Field added, an edited one Field saved; deleted says Field deleted, with no Undo")
    func fieldToasts() async throws {
        let rig = await makeRig()

        #expect(await rig.model.addField(RecordTemplateFixtures.draft("Mood")))
        #expect(rig.probe.kind == .done && rig.probe.message == RecordTemplateToast.fieldAdded.message)

        let mood = try #require(rig.model.customFields(for: .esthetician).first)
        #expect(await rig.model.updateField(mood.key, with: RecordTemplateFixtures.draft("Mood today")))
        #expect(rig.probe.message == RecordTemplateToast.fieldSaved.message)

        var off = RecordFieldDraft(editing: try #require(rig.model.customFields(for: .esthetician).first))
        off.isOn = false
        #expect(await rig.model.updateField(mood.key, with: off))
        #expect(rig.probe.message == RecordTemplateToast.fieldOff.message, "saving with the switch off says so (8I)")
        off.isOn = true
        #expect(await rig.model.updateField(mood.key, with: off))
        #expect(rig.probe.message == RecordTemplateToast.fieldOn.message)

        #expect(await rig.model.deleteField(mood.key))
        #expect(rig.probe.message == RecordTemplateToast.fieldDeleted.message && rig.probe.actionTitle == nil)
    }

    @Test("Switching a field off or on says so, since its row moves to the other list (8I)")
    func switchToasts() async {
        let rig = await makeRig()
        rig.model.setField("est.skin", on: false)
        #expect(await Wait.untilMain { rig.probe.message == RecordTemplateToast.fieldOff.message })
        rig.model.setField("est.skin", on: true)
        #expect(await Wait.untilMain { rig.probe.message == RecordTemplateToast.fieldOn.message })
    }

    @Test("A new field comes back to the door that asked for it, in the place the door fixed (8E, 7C, 10I, 14G)")
    func createdFieldComesBack() async throws {
        let rig = await makeRig()
        let client = try #require(await rig.model.saveField(
            RecordTemplateFixtures.draft("Skin type"), editing: nil, place: .client
        ))
        #expect(client.place == .client && client.customName == "Skin type")
        #expect(rig.model.clientFields(for: .esthetician).map(\.key) == [client.key])

        let visit = try #require(await rig.model.createField(RecordTemplateFixtures.draft("Mood"), place: .visit))
        #expect(visit.place == .visit)
        #expect(await rig.repository.storedRecordTemplate()?.fields.contains(visit) == true, "the vault holds it")

        let edited = try #require(await rig.model.saveField(
            RecordTemplateFixtures.draft("Mood today"), editing: visit, place: .client
        ))
        #expect(edited.key == visit.key && edited.place == .visit, "an existing field keeps its place")
    }

    @Test("A field that could not be written does not come back, and trying again makes one field, not two")
    func retryMakesOneField() async {
        let rig = await makeRig()
        await rig.repository.setFailsWrites(true)
        let draft = RecordTemplateFixtures.draft("Skin type")
        #expect(await rig.model.createField(draft, place: .client) == nil)
        #expect(rig.model.errorMessage == RecordTemplateViewModel.fieldSaveFailure)
        await rig.repository.setFailsWrites(false)
        #expect(await rig.model.createField(draft, place: .client) != nil)
        #expect(rig.model.clientFields(for: .esthetician).count == 1)
    }

    @Test("A field the vault refuses keeps the sheet's notice and raises no toast")
    func failedAddKeepsTheNotice() async {
        let rig = await makeRig()
        await rig.repository.setFailsWrites(true)

        let saved = await rig.model.addField(RecordTemplateFixtures.draft("Mood"))

        #expect(!saved && rig.model.errorMessage != nil && rig.probe.current == nil)
    }

    // MARK: - Services read (S51)

    @Test("A services read that fails says so instead of hiding the choice, and its retry reads them again")
    func servicesReadFailure() async {
        let facial = Service(name: "Facial", durationMinutes: 60)
        let source = ServicesSource([facial])
        let rig = await makeRig(services: source)
        await rig.model.loadAsync()
        #expect(rig.model.services.map(\.id) == [facial.id] && rig.model.servicesErrorMessage == nil)

        await source.setFailsReads(true)
        await rig.model.loadAsync()
        #expect(rig.model.servicesErrorMessage != nil)
        #expect(rig.model.services.map(\.id) == [facial.id], "what was read before stays")
        #expect(rig.model.errorMessage == nil, "the record fields themselves were read")

        await source.setFailsReads(false)
        rig.model.reloadServices()
        #expect(await Wait.untilMain { rig.model.servicesErrorMessage == nil })
    }
}
