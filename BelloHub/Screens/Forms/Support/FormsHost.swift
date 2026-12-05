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

    /// The send sheet with the form chosen; `linkID` opens on that link.
    struct SendRoute: Identifiable, Hashable {
        let formID: UUID
        var clientID: UUID?
        var linkID: UUID?
        var id: UUID { linkID ?? formID }
    }

    var route: FormsRoute?
    var builder: BuilderRoute?
    var sending: SendRoute?
    var tested: CustomForm?
    var proReason: FormsProReason?
    /// What she chose on "Form saved": it opens once the builder has gone, so it is not lost.
    private var next: FormBuilderNext?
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

    /// What she left half-done. Opening it never needs the plan: what she wrote is hers.
    func resume(_ draft: CustomFormDraft) {
        builder = BuilderRoute(draft: draft.form, isCopy: false)
    }

    func edit(_ form: CustomForm) {
        guard access.canEdit else {
            proReason = .edit
            return
        }
        builder = BuilderRoute(draft: form, isCopy: false)
    }

    func duplicate(_ form: CustomForm) {
        guard access.canCreate else {
            proReason = .create
            return
        }
        builder = BuilderRoute(draft: forms.duplicateDraft(of: form), isCopy: true)
    }

    func send(_ form: CustomForm) {
        guard access.canSend else {
            proReason = .send
            return
        }
        sending = SendRoute(formID: form.formID)
    }

    func open(_ link: FormLink, formID: UUID) {
        sending = SendRoute(formID: formID, clientID: link.clientID, linkID: link.id)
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
