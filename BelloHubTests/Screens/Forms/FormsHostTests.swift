//
//  FormsHostTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

@MainActor
@Suite("FormsHost")
struct FormsHostTests {
    private func makeHost(hasPro: Bool = true) -> FormsHost {
        FormsHost(forms: FormsService(
            repository: InMemoryClientRecordRepository(), access: { FormsAccess(hasPro: hasPro) }, now: { formsNow }
        ))
    }

    @Test("With Pro, a blank form and her own copy of a template open the builder")
    func create() throws {
        let host = makeHost()
        host.create()
        #expect(host.builder?.draft.questions.isEmpty == true && host.proReason == nil)
        let template = FormTemplate(key: "skinFollowUp", professions: [], form: makeSkinForm())
        host.create(template)
        let draft = try #require(host.builder?.draft)
        #expect(draft.templateKey == "skinFollowUp" && draft.formID != makeID(1))
    }

    @Test("Without Pro every action that needs it opens the plan, with its own reason; none is dead")
    func withoutPro() {
        let host = makeHost(hasPro: false)
        host.create()
        #expect(host.proReason == .create && host.builder == nil)
        host.edit(makeSkinForm())
        #expect(host.proReason == .edit)
        host.duplicate(makeSkinForm())
        #expect(host.proReason == .create)
        host.send(makeSkinForm())
        #expect(host.proReason == .send && host.sending == nil && host.builder == nil)
    }

    @Test("Without Pro she still tests her forms, opens her links and goes on with a draft")
    func stillOpen() {
        let host = makeHost(hasPro: false)
        host.test(makeSkinForm())
        #expect(host.tested?.formID == makeID(1))
        let link = makeFormLink()
        host.open(link, formID: makeID(1))
        #expect(host.sending?.linkID == link.id && host.sending?.clientID == link.clientID)
        host.resume(CustomFormDraft(
            form: makeSkinForm(), baseVersion: nil, openQuestion: nil, openIndicator: nil, updatedAt: formsNow
        ))
        #expect(host.builder?.draft.formID == makeID(1) && host.proReason == nil)
    }

    @Test("The health form is sent from its detail on every plan, chosen in the send sheet")
    func sendHealth() {
        let host = makeHost(hasPro: false)
        host.sendHealth()
        #expect(host.sending?.formID == nil && host.sending?.id == FormSendChoice.healthID && host.proReason == nil)
    }

    @Test("The health row's detail and its questions are two routes")
    func healthRoutes() {
        let host = makeHost()
        host.route = .healthDetail
        #expect(host.route == .healthDetail && host.route != .health)
    }

    @Test("A duplicate opens as a copy")
    func duplicate() {
        let host = makeHost()
        host.duplicate(makeSkinForm())
        #expect(host.builder?.isCopy == true && host.builder?.draft.formID != makeID(1))
    }

    @Test("What she chose after saving opens once the builder has gone, once")
    func afterSaving() {
        let host = makeHost()
        host.choose(.send(formID: makeID(1)))
        #expect(host.sending == nil)
        host.builderDismissed()
        #expect(host.sending?.formID == makeID(1))
        host.sending = nil
        host.builderDismissed()
        #expect(host.sending == nil)
        host.choose(.page(formID: makeID(1)))
        host.builderDismissed()
        #expect(host.route == .page(formID: makeID(1)))
    }

    @Test("The gallery is free to look at; a choice opens once it is gone, or Pro without it (A20a)")
    func gallery() {
        let template = FormTemplate(key: "skinFollowUp", professions: [], form: makeSkinForm())
        let host = makeHost(hasPro: false)
        host.openGallery(kind: .questions, templates: [template], professions: [.esthetician])
        #expect(host.gallery?.templates == [template] && host.gallery?.kind == .questions && host.proReason == nil)
        host.choose(.template(template))
        #expect(host.builder == nil)
        host.galleryDismissed()
        #expect(host.proReason == .create && host.builder == nil)
        let withPro = makeHost()
        withPro.choose(.template(template))
        withPro.galleryDismissed()
        #expect(withPro.builder?.draft.templateKey == "skinFollowUp")
        withPro.builder = nil
        withPro.galleryDismissed()
        #expect(withPro.builder == nil, "a choice opens once")
        withPro.choose(.blank(.questions))
        withPro.galleryDismissed()
        #expect(withPro.builder?.draft.questions.isEmpty == true)
        withPro.choose(.blank(.consent))
        withPro.galleryDismissed()
        #expect(withPro.consent?.isNew == true && withPro.consent?.form == nil)
    }

    @Test("With no template of that kind, Blank opens at once instead of an empty gallery")
    func galleryWithoutTemplates() {
        let host = makeHost()
        host.openGallery(kind: .consent, templates: [], professions: [])
        #expect(host.gallery == nil && host.consent?.isNew == true)
        host.openGallery(kind: .questions, templates: [], professions: [])
        #expect(host.gallery == nil && host.builder != nil)
    }

    @Test("A consent from the import opens its editor once the import has gone, once; without Pro, the plan")
    func consentFromImport() {
        let read = FormReadText(lines: ["I agree."], pageCount: 1, fileName: "Consent.pdf")
        let host = makeHost()
        host.makeConsent(from: read)
        #expect(host.consent == nil)
        host.importDismissed()
        #expect(host.consent?.imported == read && host.consent?.isNew == true && host.consent?.form == nil)
        host.consent = nil
        host.importDismissed()
        #expect(host.consent == nil)
        let withoutPro = makeHost(hasPro: false)
        withoutPro.makeConsent(from: read)
        withoutPro.importDismissed()
        #expect(withoutPro.consent == nil && withoutPro.proReason == .create)
    }

    @Test("The paper door opens its picker on any plan; what she picked opens the import, a failure too")
    func ownForm() {
        let host = makeHost(hasPro: false)
        host.importOwnForm(.files)
        #expect(host.paperStart == .files && host.importing == nil)
        host.picked(.success(.images([])))
        #expect(host.importing != nil)
        host.importing = nil
        host.picked(.failure(.unreadable))
        if case .failure(let error)? = host.importing?.pick {
            #expect(error == .unreadable)
        } else {
            Issue.record("the failure did not open the import")
        }
    }

    @Test("Saving an import lands on what was saved: a form's detail, the health form's detail")
    func importedLandsOnDetail() {
        let host = makeHost()
        let form = CustomForm(title: "Skin", createdAt: TestClock.now)
        host.imported(.form(form))
        #expect(host.route == .page(formID: form.formID))
        host.imported(.health(version: 2))
        #expect(host.route == .healthDetail)
    }
}
