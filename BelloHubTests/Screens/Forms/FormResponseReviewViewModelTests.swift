//
//  FormResponseReviewViewModelTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

/// Reviewing one answer: her note and the review are kept, a client field is written with its trail in one operation,
/// and nothing she wrote is lost when the vault refuses or the record changed meanwhile.
@MainActor
@Suite("FormResponseReviewViewModel")
struct FormResponseReviewViewModelTests {
    private let repository = InMemoryClientRecordRepository()
    private let fieldKey = "custom-routine"

    private struct Rig {
        let viewModel: FormResponseReviewViewModel
        let responses: FormResponseService
        let answer: FormResponse
    }

    /// The vault, shut while the app is locked.
    @MainActor
    private final class Door {
        var isOpen = true
    }

    private func makeRig(
        _ answer: FormResponse? = nil, earlier: [FormResponse] = [], responses: FormResponseService? = nil,
        forms extra: [CustomForm] = []
    ) async throws -> Rig {
        var ana = makeClient(id: makeID(500), name: "Ana Costa")
        ana.fieldEntries = [makeFieldEntry(fieldKey, value: "Soap")]
        _ = try await repository.save(ana)
        try await repository.save(makeSkinForm())
        try await repository.save(makeSkinFormV2())
        for form in extra { try await repository.save(form) }
        await repository.save(RecordTemplate(
            fields: [RecordFieldSetting(
                profession: .esthetician, key: fieldKey, customName: "Home routine", isOn: true, place: .client
            )],
            intake: [], updatedAt: formsNow
        ))
        await repository.save(ProfessionalProfile(
            displayName: "Maria Silva", regionCode: "BR", timeZoneID: "America/Sao_Paulo", currencyCode: "BRL",
            appLocaleID: "en", bookingLocaleIDs: ["en"], professions: [.esthetician], createdAt: formsNow
        ))
        let answer = answer ?? makeAnswer(reviewedAnswers)
        for item in earlier + [answer] { _ = await repository.importFormResponse(item) }
        let vault = VaultService(repository: repository)
        let forms = FormsService(repository: repository, now: { formsNow })
        let profile = ProfileService(repository: repository)
        await profile.load()
        let service = responses ?? FormResponseService(vault: vault, now: { formsNow })
        await service.load()
        let viewModel = FormResponseReviewViewModel(
            clientID: makeID(500), responseID: answer.id, vault: vault, forms: forms, profile: profile,
            responses: service, now: { formsNow }
        )
        await viewModel.loadAsync()
        return Rig(viewModel: viewModel, responses: service, answer: answer)
    }

    @Test("It opens with the answer, its version, the client and what she can keep")
    func opens() async throws {
        let rig = try await makeRig()
        #expect(rig.viewModel.form?.version == 1 && rig.viewModel.client?.name == "Ana Costa")
        #expect(!rig.viewModel.isNew && rig.viewModel.errorMessage == nil, "opening it reviewed it (P6, D231)")
        #expect(rig.viewModel.answeredQuestions.map(\.id) == [10, 20, 30].map(makeID))
        #expect(rig.viewModel.fieldRows.map(\.key) == [fieldKey])
        #expect(rig.viewModel.comparisonGap == .firstAnswer)
    }

    @Test("Compare with changes the answer compared, and what she chose before it is the newest")
    func comparesWithTheChosenAnswer() async throws {
        let older = makeAnswer(earlierAnswers, submittedAt: formsNow.addingTimeInterval(-200), reviewedAt: formsNow)
        let newer = makeAnswer(reviewedAnswers, submittedAt: formsNow.addingTimeInterval(-100), reviewedAt: formsNow)
        let rig = try await makeRig(earlier: [older, newer])
        #expect(rig.viewModel.candidates.map(\.id) == [newer.id, older.id])
        #expect(rig.viewModel.candidates.map(\.points) == [7, 2])
        #expect(rig.viewModel.chosenCandidateID == newer.id)
        rig.viewModel.comparedID = older.id
        #expect(rig.viewModel.content(words: reviewWords)?.comparison?.previousID == older.id)
    }

    @Test("The next answer is another client's that waits, with the name; none waits, none is offered")
    func nextAnswer() async throws {
        let alone = try await makeRig()
        #expect(alone.viewModel.next == nil)
        let bia = makeClient(id: makeID(501), name: "Bia Lima")
        _ = try await repository.save(bia)
        let waiting = makeAnswer(reviewedAnswers, clientID: bia.id)
        _ = await repository.importFormResponse(waiting)
        await alone.responses.load()
        await alone.viewModel.loadAsync()
        #expect(alone.viewModel.next?.responseID == waiting.id && alone.viewModel.next?.clientName == "Bia Lima")
    }

    @Test("A kept answer is marked on its question")
    func keptQuestion() async throws {
        let rig = try await makeRig()
        let row = try #require(rig.viewModel.fieldRows.first)
        #expect(await rig.viewModel.updateField(row, value: "Gel", questionID: makeID(10)))
        #expect(rig.viewModel.keptQuestionIDs == [makeID(10)])
    }

    @Test("Opening an answer reviews it: it leaves what waits everywhere, in memory and in the vault (P6, D231)")
    func openingReviews() async throws {
        let rig = try await makeRig()
        #expect(rig.responses.newResponses.isEmpty)
        #expect(await repository.newFormResponses().isEmpty)
        let stored = await repository.formResponses(for: makeID(500)).first { $0.id == rig.answer.id }
        #expect(stored?.reviewedAt == formsNow)
    }

    @Test("Finishing keeps the note, stays on the answer, and takes it out of what waits everywhere")
    func finishes() async throws {
        let rig = try await makeRig()
        rig.viewModel.note = "  Ask about sun "
        #expect(rig.viewModel.hasUnsavedNote)
        await rig.viewModel.finishAsync()
        #expect(!rig.viewModel.isNew && rig.viewModel.note == "Ask about sun" && !rig.viewModel.hasUnsavedNote)
        #expect(rig.responses.newResponses.isEmpty)
        #expect(await repository.formResponses(for: makeID(500)).first?.note == "Ask about sun")
    }

    @Test("Her block is filled in on the answer and kept with the review in her record; the answers stay the client's")
    func officeBlock() async throws {
        let rig = try await makeRig(makeAnswer(reviewedAnswers, version: 3), forms: [makeOfficeForm()])
        #expect(rig.viewModel.officeQuestions.map(\.id) == [70, 80, 90].map(makeID))
        #expect(!rig.viewModel.hasUnsavedChanges)
        rig.viewModel.office[makeID(70)] = .text(" Cheeks, mild ")
        rig.viewModel.office[makeID(80)] = .choices([FormOption.yesID])
        #expect(rig.viewModel.hasUnsavedOffice && rig.viewModel.hasUnsavedChanges)
        await rig.viewModel.finishAsync()
        #expect(!rig.viewModel.hasUnsavedChanges && !rig.viewModel.isNew)
        let stored = try #require(await repository.formResponses(for: makeID(500)).first)
        #expect(stored.officeAnswers == [
            FormAnswer(questionID: makeID(70), value: .text("Cheeks, mild")),
            FormAnswer(questionID: makeID(80), value: .choices([FormOption.yesID]))
        ])
        #expect(stored.answers == reviewedAnswers)
    }

    @Test("A form without her block offers none and stores none")
    func noOfficeBlock() async throws {
        let rig = try await makeRig()
        #expect(rig.viewModel.officeQuestions.isEmpty)
        await rig.viewModel.finishAsync()
        #expect(await repository.formResponses(for: makeID(500)).first?.officeAnswers == nil)
    }

    @Test("Saving a note later says it was saved until she writes again")
    func laterNote() async throws {
        let rig = try await makeRig(makeAnswer(reviewedAnswers, reviewedAt: formsNow))
        rig.viewModel.note = "Later"
        await rig.viewModel.finishAsync()
        #expect(rig.viewModel.noteSaved)
        rig.viewModel.note = "Later still"
        #expect(!rig.viewModel.noteSaved)
    }

    @Test("A field and its trail are written together, and the screen says where it is now")
    func remembers() async throws {
        let rig = try await makeRig()
        let row = try #require(rig.viewModel.fieldRows.first)
        #expect(await rig.viewModel.updateField(row, value: "Soap; Gel"))
        #expect(rig.viewModel.remembered?.value == "Soap; Gel")
        #expect(rig.viewModel.fieldUpdates.map(\.after.value) == ["Soap; Gel"])
        #expect(await repository.client(id: makeID(500))?.fieldEntries?.first?.value == "Soap; Gel")
    }

    @Test("A field that changed meanwhile is never overwritten: the new value shows, to check again")
    func changedMeanwhile() async throws {
        let rig = try await makeRig()
        let row = try #require(rig.viewModel.fieldRows.first)
        var ana = try #require(await repository.client(id: makeID(500)))
        ana.fieldEntries = [makeFieldEntry(fieldKey, value: "Oil")]
        _ = try await repository.save(ana)
        #expect(await !rig.viewModel.updateField(row, value: "Gel"))
        #expect(rig.viewModel.fieldFailure == .changedMeanwhile)
        #expect(rig.viewModel.fieldRows.first?.entry?.value == "Oil")
        #expect(rig.viewModel.fieldUpdates.isEmpty)
        rig.viewModel.dismissFieldFailure()
        #expect(rig.viewModel.fieldFailure == nil)
    }

    @Test("The same value again writes nothing")
    func sameValue() async throws {
        let rig = try await makeRig()
        let row = try #require(rig.viewModel.fieldRows.first)
        #expect(await !rig.viewModel.updateField(row, value: " Soap "))
        #expect(rig.viewModel.fieldUpdates.isEmpty && rig.viewModel.fieldFailure == nil)
    }

    @Test("An earlier answer on the same questions is compared; on other questions the screen says why not")
    func comparison() async throws {
        let before = formsNow.addingTimeInterval(-86_400)
        let compared = try await makeRig(earlier: [makeAnswer(earlierAnswers, submittedAt: before)])
        #expect(compared.viewModel.comparisonGap == nil)
        let content = try #require(compared.viewModel.content(words: reviewWords))
        #expect(content.comparison?.coversWholeForm == true)
    }

    @Test("An earlier answer whose version is not here is said, and compared once the version arrives")
    func missingVersion() async throws {
        let before = formsNow.addingTimeInterval(-86_400)
        let rig = try await makeRig(earlier: [makeAnswer(earlierAnswers, version: 3, submittedAt: before)])
        #expect(rig.viewModel.comparisonGap == .missingVersion)
        try await repository.save(makeSkinForm(version: 3))
        await rig.viewModel.loadAsync()
        #expect(rig.viewModel.comparisonGap == nil && rig.viewModel.errorMessage == nil)
    }

    @Test("A note she is writing stays through a reading that failed, and after it")
    func keepsWritingThroughALock() async throws {
        let door = Door()
        let rig = try await makeRig(responses: FormResponseService(
            source: { [repository] in door.isOpen ? repository : nil }, now: { formsNow }
        ))
        rig.viewModel.note = "Half writ"
        door.isOpen = false
        await rig.viewModel.loadAsync()
        #expect(rig.viewModel.errorMessage != nil && rig.viewModel.note == "Half writ")
        door.isOpen = true
        await rig.viewModel.loadAsync()
        #expect(rig.viewModel.errorMessage == nil && rig.viewModel.note == "Half writ")
        #expect(rig.viewModel.hasUnsavedNote)
    }

    @Test("A note she is writing stays when the answer is read again")
    func keepsWriting() async throws {
        let rig = try await makeRig()
        rig.viewModel.note = "Half writ"
        await rig.viewModel.loadAsync()
        #expect(rig.viewModel.note == "Half writ")
    }

    @Test("What she goes on writing during the save stays, as a note not saved yet")
    func writesDuringTheSave() async throws {
        let rig = try await makeRig(makeAnswer(reviewedAnswers, reviewedAt: formsNow))
        rig.viewModel.note = "Ask about sun"
        let saving = Task.immediate { await rig.viewModel.finishAsync() }
        #expect(rig.viewModel.isSaving)
        rig.viewModel.note = "Ask about sun and sleep"
        await saving.value
        #expect(rig.viewModel.note == "Ask about sun and sleep")
        #expect(rig.viewModel.hasUnsavedNote && !rig.viewModel.noteSaved)
        #expect(await repository.formResponses(for: makeID(500)).first?.note == "Ask about sun")
    }

    @Test("A field she switched off or deleted is not offered for a new answer; what it says stays")
    func fieldsNotAsked() async throws {
        let rig = try await makeRig()
        var ana = try #require(await repository.client(id: makeID(500)))
        ana.fieldEntries = [
            makeFieldEntry(fieldKey, value: "Soap"),
            RecordFieldEntry(key: "gone", name: "Skin type", kind: .choice, value: "Oily")
        ]
        _ = try await repository.save(ana)
        await rig.viewModel.loadAsync()
        #expect(rig.viewModel.fieldRows.map(\.key) == [fieldKey])
        #expect(await repository.client(id: makeID(500))?.fieldEntries?.count == 2)
    }

    @Test("An answer that cannot be read says so, and nothing is guessed")
    func unreadable() async throws {
        let vault = VaultService(repository: repository)
        let viewModel = FormResponseReviewViewModel(
            clientID: makeID(500), responseID: makeID(1), vault: vault,
            forms: FormsService(repository: repository, now: { formsNow }),
            profile: ProfileService(repository: repository), now: { formsNow }
        )
        await viewModel.loadAsync()
        #expect(viewModel.errorMessage != nil && viewModel.response == nil && !viewModel.isLoading)
    }
}
