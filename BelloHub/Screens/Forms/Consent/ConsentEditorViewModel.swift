//
//  ConsentEditorViewModel.swift
//  BelloHub
//

import Foundation
import Observation

/// One of her consents by link (D188 G, D191): her title, her words exactly as she has them, and whether the client
/// takes a selfie when she signs, as her profession allows. Saving a sent version with other words or another selfie
/// choice makes a new version (said before she saves); a signed copy keeps the words it signed.
@MainActor
@Observable
final class ConsentEditorViewModel {
    var title: String
    var text: String
    /// The switch as she set it; an injector's is locked on (`isSelfieLocked`).
    var asksSelfie: Bool
    let rule: ConsentSelfieRule
    private(set) var isSaving = false
    /// The issues show only after she tried to save.
    private(set) var showsIssues = false
    private(set) var errorMessage: String?
    /// Saving needs Pro (D121, Q5): the plan sheet.
    var showsPro = false
    /// The version as saved, once she saved.
    private(set) var saved: CustomForm?

    /// The version she opened (nil for a new consent).
    let stored: CustomForm?
    private let base: CustomForm
    /// The consent as it opened, to know whether closing loses something.
    private let initial: CustomForm
    private let forms: FormsService

    init(form: CustomForm, rule: ConsentSelfieRule, forms: FormsService) {
        let stored = forms.form(form.formID)
        self.stored = stored
        let base = stored ?? form
        self.base = base
        self.rule = rule
        self.forms = forms
        title = base.title
        text = base.consent?.text ?? ""
        let shown = ConsentEditorRules.shownSelfie(of: base, rule: rule)
        asksSelfie = shown
        initial = ConsentEditorRules.applying(
            title: base.title, text: base.consent?.text ?? "", asksSelfie: shown, rule: rule, to: base
        )
    }

    // MARK: - Derived

    var draft: CustomForm {
        ConsentEditorRules.applying(title: title, text: text, asksSelfie: asksSelfie, rule: rule, to: base)
    }

    var isNew: Bool { stored == nil }

    var isSelfieLocked: Bool { !rule.canSwitchOff }

    /// Something she wrote or switched would be lost by closing.
    var hasChanges: Bool { CustomFormRules.cleaned(draft) != CustomFormRules.cleaned(initial) }

    var issues: [FormIssue] { showsIssues ? ConsentEditorRules.issues(draft) : [] }

    var hasTitleIssue: Bool { issues.contains(.noTitle) }

    /// The words are missing or too many: said under the text.
    var textIssue: FormIssue? { issues.first { $0 == .noConsentText || $0 == .consentTooLong } }

    /// Said before she saves: the version was sent, so the change is a new version.
    var makesNewVersion: Bool { ConsentEditorRules.makesNewVersion(from: stored, to: draft) }

    /// "Version 2 · text code 3F9A 21C7", for a consent already saved.
    var versionCode: (version: Int, code: String)? {
        guard let stored, let consent = stored.consent else { return nil }
        return (stored.version, ConsentTextHash.code(of: consent.hash))
    }

    // MARK: - Saving

    func save() {
        Task { await saveAsync() }
    }

    /// Saves her consent; the saved version, or nil when something stopped it (said on screen).
    @discardableResult
    func saveAsync() async -> CustomForm? {
        guard !isSaving else { return nil }
        guard ConsentEditorRules.issues(draft).isEmpty else {
            showsIssues = true
            return nil
        }
        isSaving = true
        errorMessage = nil
        defer { isSaving = false }
        do {
            let outcome = try await forms.save(draft, basedOn: stored?.version)
            saved = outcome.form
            return outcome.form
        } catch FormsServiceError.needsPro {
            showsPro = true
        } catch FormsServiceError.invalid {
            showsIssues = true
        } catch {
            errorMessage = String(interface: LocalizedStringResource("formBuilder.error.save"))
        }
        return nil
    }
}

