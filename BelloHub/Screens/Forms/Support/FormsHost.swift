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

    /// The creating gallery (A20a, D221): one kind's templates with Blank first, filtered by profession.
    struct GalleryRoute: Identifiable, Hashable {
        let kind: CustomFormKind
        let templates: [FormTemplate]
        /// Hers, for the filter to start on.
        let professions: [ProfessionID]
        var id: String { kind.rawValue }
    }

    /// What she picked behind the paper door (F1-ia): the import opens on it and reads it at once (F3b), or says why
    /// it could not be opened.
    struct ImportRoute: Identifiable {
        let pick: Result<FormImportSource, FormTextReadError>
        let id = UUID()
    }

    /// What she chose in the gallery: it opens once the gallery has gone, so two sheets are never on screen at once.
    enum GalleryChoice: Hashable {
        case blank(CustomFormKind)
        case template(FormTemplate)
    }

    var route: FormsRoute?
    var builder: BuilderRoute?
    var gallery: GalleryRoute?
    /// The paper door's menu item (F1-ia, D225): its system picker opens over the screen (`FormImportSourcePicker`).
    var paperStart: FormImportStart?
    /// "From your own form" with what she picked: the import sheet (F3b, F3c).
    var importing: ImportRoute?
    var sending: SendRoute?
    var consent: ConsentRoute?
    var tested: CustomForm?
    /// "Fill in here" (F6, P4): who it is for, then client mode on this form.
    var fillingHere: CustomForm?
    /// "Fill in here" on the health form's detail (A19-detalhe): who it is for, then client mode on her health form.
    var fillsHealthHere = false
    var proReason: FormsProReason?
    /// What she chose on "Form saved": it opens once the builder has gone, so it is not lost.
    private var next: FormBuilderNext?
    /// The words the import read for a consent: the editor opens once the import has gone.
    private var importedConsent: FormReadText?
    /// A consent she just made: its page opens once the editor has gone.
    private var madeConsent: UUID?
    /// What she chose in the gallery: it opens once the gallery has gone.
    private var galleryChoice: GalleryChoice?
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

    /// "New form" or "New consent" (F1): the gallery, free to look at on every plan; with no template of that kind,
    /// Blank opens at once (`FormGalleryRules`). Making one needs Pro, checked when she chooses.
    func openGallery(kind: CustomFormKind, templates: [FormTemplate], professions: [ProfessionID]) {
        let offered = FormGalleryRules.templates(templates, kind: kind)
        guard FormGalleryRules.opensGallery(templates: offered) else {
            make(.blank(kind))
            return
        }
        gallery = GalleryRoute(kind: kind, templates: offered, professions: professions)
    }

    /// Blank or "Use this template": remembered while the gallery closes.
    func choose(_ choice: GalleryChoice) {
        galleryChoice = choice
    }

    func galleryDismissed() {
        defer { galleryChoice = nil }
        if let galleryChoice { make(galleryChoice) }
    }

    /// A menu item of the paper door: the picker opens; cancelling it leaves her where she was.
    func importOwnForm(_ start: FormImportStart) {
        paperStart = start
    }

    /// What she picked: the import opens on it.
    func picked(_ pick: Result<FormImportSource, FormTextReadError>) {
        importing = ImportRoute(pick: pick)
    }

    /// Saving lands on what she saved (F3c, D225): a form on its detail (F6), the health form on its own (A19-detalhe).
    func imported(_ saved: FormImportSaved) {
        switch saved {
        case .form(let form): route = .page(formID: form.formID)
        case .health: route = .healthDetail
        }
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

    /// A24b: who signed which version.
    func showVersions(_ form: CustomForm) {
        route = .consentVersions(formID: form.formID)
    }

    /// A blank form in the builder, a blank consent in its editor, or her copy of a template.
    private func make(_ choice: GalleryChoice) {
        switch choice {
        case .blank(.questions): create()
        case .blank(.consent): createConsent()
        case .template(let template) where template.form.kind == .consent:
            guard access.canCreate else {
                proReason = .create
                return
            }
            let copy = forms.draft(from: template)
            consent = ConsentRoute(form: copy, isNew: true, id: copy.formID)
        case .template(let template): create(template)
        }
    }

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

    /// "Fill in here" (F6, P4): the client's hands, on her iPhone. It follows Send's plan rule (D242).
    func fillHere(_ form: CustomForm) {
        guard access.canSend else {
            proReason = .send
            return
        }
        fillingHere = form
    }

    /// The health form is always free (D163): no plan check.
    func fillHealthHere() {
        fillsHealthHere = true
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
