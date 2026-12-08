//
//  FormsHost.swift
//  BelloHub
//

import Foundation
import Observation

/// What the library, a form's page and the archive open over themselves, so each does it the same way: the builder
/// (with the plan check), the send sheet, the test and the plan sheet.
@MainActor
@Observable
final class FormsHost {
    /// The builder on a new form, a draft, a copy or one of hers.
    struct BuilderRoute: Identifiable, Hashable {
        let draft: CustomForm
        let isCopy: Bool
        var id: UUID { draft.formID }
    }

    /// The send sheet with the form chosen (`formID` nil: the health form); `linkID` opens on that link.
    struct SendRoute: Identifiable, Hashable {
        let formID: UUID?
        var clientID: UUID?
        var linkID: UUID?
        /// A consent asks for a signature (D188 G).
        var purpose = FormSendPurpose.forms
        var id: String { linkID?.uuidString ?? formID?.uuidString ?? FormSendChoice.healthID }
    }

    /// The consent editor (D188 G): a new consent (`form` nil), one of hers, or words the import read (F5).
    struct ConsentRoute: Identifiable, Hashable {
        var form: CustomForm?
        /// The words the import read (F5), for a new consent.
        var imported: FormReadText?
        /// Not stored yet: once saved, its page opens.
        var isNew: Bool
        let id: UUID
    }

    /// "From a template" (the list) or one template's card (that template), before she uses it.
    struct TemplatesRoute: Identifiable, Hashable {
        let templates: [FormTemplate]
        var start: FormTemplate?
        var id: String { start?.key ?? "all" }
    }

    var route: FormsRoute?
    var builder: BuilderRoute?
    var templates: TemplatesRoute?
    /// "From your own form": the import's door (F5).
    var importsOwnForm = false
    var sending: SendRoute?
    var consent: ConsentRoute?
    var tested: CustomForm?
    var proReason: FormsProReason?
    /// What she chose on "Form saved": it opens once the builder has gone, so it is not lost.
    private var next: FormBuilderNext?
    /// The words the import read for a consent: the editor opens once the import has gone.
    private var importedConsent: FormReadText?
    /// A consent she just made: its page opens once the editor has gone.
    private var madeConsent: UUID?
    /// The template she chose to use: its copy opens once the preview has gone.
    private var chosenTemplate: FormTemplate?
    private let forms: FormsService

    init(forms: FormsService) {
        self.forms = forms
    }

    var access: FormsAccess { forms.currentAccess }

    // MARK: - Actions

    /// Blank (nil) or her own copy of a template (D122).
    func create(_ template: FormTemplate? = nil) {
        guard access.canCreate else {
            proReason = .create
            return
        }
        builder = BuilderRoute(draft: template.map(forms.draft(from:)) ?? forms.blankDraft(), isCopy: false)
    }

    /// "From a template", or one template's card: the preview first, free on every plan.
    func preview(_ templates: [FormTemplate], start: FormTemplate? = nil) {
        guard !templates.isEmpty || start != nil else { return }
        self.templates = TemplatesRoute(templates: templates, start: start)
    }

    /// "Use this template": remembered while the preview closes, then the builder opens on her copy.
    func use(_ template: FormTemplate) {
        chosenTemplate = template
    }

    func templatesDismissed() {
        defer { chosenTemplate = nil }
        if let chosenTemplate { create(chosenTemplate) }
    }

    func importOwnForm() {
        importsOwnForm = true
    }

    /// Her imported form is a form like the others: its page opens (link, test, answers). Her health form stays here.
    func imported(_ saved: FormImportSaved) {
        guard case .form(let form) = saved else { return }
        route = .page(formID: form.formID)
    }

    /// What she left half-done. Opening it never needs the plan: what she wrote is hers.
    func resume(_ draft: CustomFormDraft) {
        builder = BuilderRoute(draft: draft.form, isCopy: false)
    }

    func edit(_ form: CustomForm) {
        guard access.canEdit else {
            proReason = .edit
            return
        }
        if form.kind == .consent {
            consent = ConsentRoute(form: form, isNew: false, id: form.formID)
            return
        }
        builder = BuilderRoute(draft: form, isCopy: false)
    }

    // MARK: - Consents (D188 G)

    /// A new consent from her own words: Pro, like her forms (Q5).
    func createConsent() {
        guard access.canCreate else {
            proReason = .create
            return
        }
        consent = ConsentRoute(form: nil, isNew: true, id: UUID())
    }

    /// The words the import read from her paper, PDF or Word (F5), copied as they are, for her to check and save.
    /// Remembered while the import closes: two sheets cannot be on screen at once.
    func makeConsent(from read: FormReadText) {
        importedConsent = read
    }

    /// After the import: the consent editor on the words it read, or the plan without Pro (Q5).
    func importDismissed() {
        defer { importedConsent = nil }
        guard let importedConsent else { return }
        guard access.canCreate else {
            proReason = .create
            return
        }
        consent = ConsentRoute(imported: importedConsent, isNew: true, id: UUID())
    }

    func consentSaved(_ form: CustomForm, in route: ConsentRoute) {
        if route.isNew { madeConsent = form.formID }
    }

    func consentDismissed() {
        defer { madeConsent = nil }
        if let madeConsent { route = .page(formID: madeConsent) }
    }

    func duplicate(_ form: CustomForm) {
        guard access.canCreate else {
            proReason = .create
            return
        }
        let copy = forms.duplicateDraft(of: form)
        if form.kind == .consent {
            consent = ConsentRoute(form: copy, isNew: true, id: copy.formID)
            return
        }
        builder = BuilderRoute(draft: copy, isCopy: true)
    }

    func send(_ form: CustomForm) {
        guard access.canSend else {
            proReason = .send
            return
        }
        sending = SendRoute(formID: form.formID, purpose: FormSendPurpose(form))
    }

    /// The health form is always free (D163): no plan check.
    func sendHealth() {
        sending = SendRoute(formID: nil)
    }

    func open(_ link: FormLink, formID: UUID) {
        sending = SendRoute(
            formID: formID, clientID: link.clientID, linkID: link.id, purpose: link.isConsent ? .signature : .forms
        )
    }

    /// Answering her own form is always open, on any plan.
    func test(_ form: CustomForm) {
        tested = form
    }

    // MARK: - After the builder

    func choose(_ next: FormBuilderNext) {
        self.next = next
    }

    func builderDismissed() {
        defer { next = nil }
        switch next {
        case .send(let formID)?: sending = SendRoute(formID: formID)
        case .page(let formID)?: route = .page(formID: formID)
        case nil: break
        }
    }
}
