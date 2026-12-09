//
//  ConsentEditorViewModel.swift
//  BelloHub
//

import Foundation
import Observation

/// One of her consents by link (D188 G, D191): her title, her words exactly as she has them, and whether the client
/// takes a selfie when she signs, as her profession allows. Saving a sent version with other words or another selfie
/// choice makes a new version (said before she saves); a signed copy keeps the words it signed. A new one can bring
/// its words from paper (F5a, F5c, D226): scanned or from a file, read on the iPhone, as printed, with the words Vision
/// was unsure of to check and the signature, initials and date lines left to the signing.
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

    // MARK: - From paper (F5c)

    /// What was read from her paper: the check line, the words to check and the lines not copied.
    private(set) var paper: ConsentPaperText?
    private var uncertain: [ConsentUncertainWord] = []
    /// The words she fixed or kept.
    private var settled: Set<Int> = []
    private(set) var isReadingPaper = false
    private(set) var paperError: FormTextReadError?
    private let reader: (any FormTextReading)?

    /// The version she opened (nil for a new consent).
    let stored: CustomForm?
    private let base: CustomForm
    /// The consent as it opened, to know whether closing loses something.
    private let initial: CustomForm
    private let forms: FormsService

    init(
        form: CustomForm, rule: ConsentSelfieRule, forms: FormsService, paper: ConsentPaperText? = nil,
        reader: (any FormTextReading)? = nil
    ) {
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
        self.paper = paper
        uncertain = paper?.uncertain ?? []
        self.reader = reader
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

    // MARK: - Paper

    /// "Scan paper" and "From a file" (F5a): for a new consent with no words yet, so nothing she wrote is replaced.
    var canReadPaper: Bool {
        reader != nil && isNew && !isReadingPaper && text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    /// The words Vision was unsure of that she has not fixed or kept, still where they were.
    var wordsToCheck: [ConsentUncertainWord] {
        ConsentPaperWords.pending(uncertain, in: text, settled: settled)
    }

    /// A fix she chose: only that word changes, where the paper had it.
    func fix(_ word: ConsentUncertainWord, with replacement: String) {
        text = ConsentPaperWords.fixing(word, with: replacement, in: text)
        uncertain = ConsentPaperWords.shifted(uncertain, afterFixing: word)
        settled.insert(word.id)
    }

    /// "Keep as it is": the word stays as read.
    func keep(_ word: ConsentUncertainWord) {
        settled.insert(word.id)
    }

    /// What she picked: read it, or say why it could not be opened.
    func readPaper(_ pick: Result<FormImportSource, FormTextReadError>) {
        Task { await readPaperAsync(pick) }
    }

    func readPaperAsync(_ pick: Result<FormImportSource, FormTextReadError>) async {
        guard let reader, !isReadingPaper else { return }
        let source: FormImportSource
        switch pick {
        case .success(let picked): source = picked
        case .failure(let error):
            paperError = error
            return
        }
        isReadingPaper = true
        paperError = nil
        defer { isReadingPaper = false }
        do {
            let read = try await reader.read(source)
            let reading = ConsentPaperRules.reading(of: read.layout)
            paper = reading
            uncertain = reading.uncertain
            settled = []
            text = reading.text
            if title.trimmingCharacters(in: .whitespaces).isEmpty {
                title = ConsentPaperRules.title(of: reading, fileName: read.fileName) ?? ""
            }
        } catch {
            paperError = error == .cancelled ? nil : error
        }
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
