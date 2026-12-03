//
//  FormBuilderDraftTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

/// The draft in the builder: kept by itself, opened again where she stopped, never mixed with her saved forms, and
/// said honestly when it could not be kept.
@MainActor
@Suite("Form builder draft")
struct FormBuilderDraftTests {
    /// Her plan, which the test ends.
    @MainActor
    private final class Plan {
        var isActive = true
    }

    private let repository = InMemoryClientRecordRepository()

    private func makeService(hasPro: Bool = true) -> FormsService {
        FormsService(repository: repository, access: { FormsAccess(hasPro: hasPro) }, now: { formsNow })
    }

    private func makeBuilder(
        _ form: CustomForm, forms: FormsService, isCopy: Bool = false, offersSend: Bool = false,
        returnsTo: String? = nil, toasts: ToastService? = nil, onSaved: ((CustomForm) -> Void)? = nil
    ) -> FormBuilderViewModel {
        FormBuilderViewModel(
            draft: form, isCopy: isCopy, returnsTo: returnsTo, offersSend: offersSend, forms: forms, toasts: toasts,
            autosaveDelay: .milliseconds(1), now: { formsNow }, onSaved: onSaved
        )
    }

    private var blank: CustomForm { CustomForm(formID: makeID(90), title: "", createdAt: formsNow) }

    @Test("What she writes is kept a moment later, apart from her forms")
    func autosaves() async throws {
        let forms = makeService()
        let builder = makeBuilder(blank, forms: forms)
        builder.draft.title = "Skin"
        builder.changed()
        #expect(builder.autosave == .saving)
        #expect(await Wait.untilMain { builder.autosave == .saved(formsNow) })
        #expect(await repository.customFormDrafts().map(\.form.title) == ["Skin"])
        #expect(forms.forms.isEmpty && forms.newFormDrafts.map(\.id) == [makeID(90)])
    }

    @Test("Closing keeps what she wrote at once, without asking; an untouched form leaves nothing")
    func closing() async {
        let forms = makeService()
        let untouched = makeBuilder(blank, forms: forms)
        #expect(await untouched.close())
        #expect(forms.drafts.isEmpty)
        let builder = makeBuilder(blank, forms: forms)
        builder.draft.title = "Skin"
        #expect(await builder.close())
        #expect(forms.draft(for: makeID(90))?.form.title == "Skin")
    }

    @Test("A new process opens the draft where she stopped, with the question half written")
    func resumes() async throws {
        let builder = makeBuilder(blank, forms: makeService())
        builder.draft.title = "Skin"
        builder.addQuestion()
        var question = try #require(builder.editedQuestion?.question)
        question.text = "How has your sk"
        builder.questionDraftChanged(question, number: nil)
        await builder.keepNow()

        let relaunched = makeService()
        try await relaunched.load()
        let draft = try #require(relaunched.newFormDrafts.first)
        let again = makeBuilder(draft.form, forms: relaunched)
        #expect(again.draft.title == "Skin" && again.autosave == .saved(formsNow))
        again.resume()
        #expect(again.editedQuestion?.question.text == "How has your sk")
        #expect(again.editedQuestion?.number == nil)
    }

    @Test("An unsaved change to a saved form opens over it, and the saved form stays as it was")
    func savedFormKeepsItsDraft() async throws {
        let forms = makeService()
        try await forms.save(makeSkinForm())
        let builder = makeBuilder(makeSkinForm(), forms: forms)
        builder.draft.title = "Skin check"
        await builder.keepNow()
        #expect(forms.form(makeID(1))?.title == "Skin follow-up")
        #expect(forms.newFormDrafts.isEmpty, "it shows on its form, not as a new one")
        let again = makeBuilder(makeSkinForm(), forms: forms)
        #expect(again.draft.title == "Skin check" && again.hasChanges)
    }

    @Test("Undoing the change forgets the draft")
    func undone() async throws {
        let forms = makeService()
        try await forms.save(makeSkinForm())
        let builder = makeBuilder(makeSkinForm(), forms: forms)
        builder.draft.title = "Skin check"
        await builder.keepNow()
        builder.draft.title = "Skin follow-up"
        await builder.keepNow()
        #expect(forms.drafts.isEmpty && builder.autosave == .idle)
    }

    @Test("A draft that cannot be kept says so and the builder does not close")
    func failure() async {
        let forms = FormsService(
            repository: RefusingFormDrafts(), access: { FormsAccess(hasPro: true) }, now: { formsNow }
        )
        let builder = makeBuilder(blank, forms: forms)
        builder.draft.title = "Skin"
        #expect(await !builder.close())
        #expect(builder.autosave == .failed && builder.draft.title == "Skin")
    }

    @Test("Saving makes it a form, removes the draft and offers to send it")
    func saves() async throws {
        let forms = makeService()
        var saved: CustomForm?
        let builder = makeBuilder(makeSkinForm(), forms: forms, offersSend: true) { saved = $0 }
        builder.draft.title = "Skin check"
        await builder.keepNow()
        await builder.saveNow()
        #expect(builder.savedForm?.formID == makeID(1) && !builder.didSave)
        #expect(saved?.title == "Skin check" && forms.drafts.isEmpty)
        #expect(await repository.customFormDrafts().isEmpty)
    }

    @Test("Saving for a client goes back without the saved page")
    func savesForClient() async {
        let builder = makeBuilder(makeSkinForm(), forms: makeService(), returnsTo: "Ana")
        await builder.saveNow()
        #expect(builder.didSave && builder.savedForm == nil)
    }

    @Test("A change after saving never brings the draft back")
    func nothingAfterSave() async {
        let forms = makeService()
        let builder = makeBuilder(makeSkinForm(), forms: forms)
        builder.changed()
        await builder.saveNow()
        builder.changed()
        #expect(await builder.keepNow())
        #expect(forms.drafts.isEmpty)
    }

    @Test("A copy is kept as a draft as soon as it opens")
    func copy() async throws {
        let forms = makeService()
        try await forms.save(makeSkinForm())
        let copy = forms.duplicateDraft(of: makeSkinForm())
        let builder = makeBuilder(copy, forms: forms, isCopy: true)
        builder.resume()
        #expect(await Wait.untilMain { builder.autosave == .saved(formsNow) })
        #expect(forms.newFormDrafts.map(\.form.title) == ["Skin follow-up 2"])
    }

    @Test("Signing out leaves nothing of hers in memory")
    func signOut() async throws {
        let forms = makeService()
        try await forms.save(makeSkinForm())
        let builder = makeBuilder(blank, forms: forms)
        builder.draft.title = "Skin"
        await builder.keepNow()
        forms.clear()
        #expect(forms.forms.isEmpty && forms.drafts.isEmpty && forms.versions.isEmpty && !forms.hasLoaded)
    }

    @Test("Without Pro a draft still opens and is kept; only saving asks for the plan")
    func withoutPro() async {
        let forms = makeService(hasPro: false)
        let builder = makeBuilder(makeSkinForm(), forms: forms)
        builder.draft.title = "Skin check"
        #expect(await builder.keepNow())
        await builder.saveNow()
        #expect(builder.showsPro && forms.forms.isEmpty && forms.draft(for: makeID(1)) != nil)
    }

    @Test("Pro ends while a saved form is being edited: closing still keeps what she wrote")
    func proEndsMeanwhile() async throws {
        let plan = Plan()
        let forms = FormsService(
            repository: repository, access: { FormsAccess(hasPro: plan.isActive) }, now: { formsNow }
        )
        try await forms.save(makeSkinForm())
        let builder = FormBuilderViewModel(
            draft: makeSkinForm(), forms: forms, autosaveDelay: .seconds(600), now: { formsNow }
        )
        builder.draft.title = "Skin check"
        builder.changed()
        plan.isActive = false
        #expect(builder.isReadOnly)
        #expect(await builder.close())
        #expect(await repository.customFormDrafts().map(\.form.title) == ["Skin check"])
    }

    @Test("Opening a draft without Pro changes nothing of it, not even the question half written")
    func readOnlyKeepsTheDraft() async throws {
        let forms = makeService()
        try await forms.save(makeSkinForm())
        let builder = makeBuilder(makeSkinForm(), forms: forms)
        var question = makeQuestion(95)
        question.text = "How has your sk"
        builder.questionDraftChanged(question, number: nil)
        await builder.keepNow()
        let kept = await repository.customFormDrafts()

        let ended = makeService(hasPro: false)
        try await ended.load()
        let reading = makeBuilder(makeSkinForm(), forms: ended)
        reading.resume()
        #expect(reading.isReadOnly && reading.editedQuestion == nil)
        #expect(await reading.close())
        #expect(await repository.customFormDrafts() == kept)
    }

    @Test("A draft begun before her other iPhone saved a version becomes the next one, and the builder says so")
    func draftBehind() async throws {
        let forms = makeService()
        try await forms.save(makeSkinForm())
        var kept = makeSkinForm()
        kept.title = "Written here"
        await repository.save(CustomFormDraft(
            form: kept, baseVersion: 1, openQuestion: nil, openIndicator: nil, updatedAt: formsNow
        ))
        let theirs = makeSkinForm(version: 2)
        try await repository.save(theirs)
        try await forms.load()
        let builder = makeBuilder(makeSkinForm(), forms: forms)
        #expect(builder.createsVersion && builder.nextVersion == 3)
        builder.draft.details = "More"
        await builder.keepNow()
        #expect(await repository.customFormDrafts().map(\.baseVersion) == [1], "keeping the draft does not hide it")
        await builder.saveNow()
        #expect(builder.didSave)
        let stored = await repository.customForms()
        #expect(stored.map(\.version) == [1, 2, 3] && stored[1] == theirs && stored[2].title == "Written here")
    }

    @Test("A draft left behind by a save that could not remove it makes no version")
    func draftLeftBehind() async throws {
        let forms = makeService()
        try await forms.save(makeSkinForm())
        await repository.save(CustomFormDraft(
            form: makeSkinForm(), baseVersion: nil, openQuestion: nil, openIndicator: nil, updatedAt: formsNow
        ))
        try await forms.load()
        let builder = makeBuilder(makeSkinForm(), forms: forms)
        builder.draft.title = "Skin check"
        #expect(!builder.createsVersion)
        await builder.saveNow()
        #expect(await repository.customForms().map(\.version) == [1])
    }

    @Test("A form with no question cannot be saved or tested, and a template fills it without losing her title")
    func readiness() throws {
        let forms = makeService()
        let builder = makeBuilder(blank, forms: forms)
        builder.draft.title = "Mine"
        #expect(builder.needsFirstQuestion && !builder.canSave && !builder.canTest)
        let template = try #require(forms.templates(for: [.esthetician], localization: .en).first)
        builder.use(template)
        #expect(builder.draft.title == "Mine" && !builder.draft.questions.isEmpty && builder.canSave)
    }

    @Test("A range nobody reaches shows before saving, with what makes it reachable")
    func unreachable() {
        let indicator = FormIndicator(id: totalID, name: "Total", ranges: makeRanges([0, 4, 9]))
        let builder = makeBuilder(makeSkinForm(indicators: [indicator]), forms: makeService())
        #expect(builder.problem(ofIndicator: totalID) == .unreachableRange)
        #expect(builder.maxPoints(for: indicator) == 8)
        builder.draft.title = ""
        #expect(!builder.hasTitleIssue, "the rest waits for Save")
    }

    @Test("Reordering and copying questions are kept")
    func order() async {
        let forms = makeService()
        let builder = makeBuilder(makeSkinForm(), forms: forms)
        builder.moveQuestions(IndexSet(integer: 4), to: 0)
        builder.duplicateQuestion(makeID(50))
        await builder.keepNow()
        let kept = forms.draft(for: makeID(1))?.form.questions.map(\.text)
        #expect(kept == builder.draft.questions.map(\.text) && kept?.count == 6)
    }
}
