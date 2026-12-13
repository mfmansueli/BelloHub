//
//  ConsentEditorViewModel.swift
//  BelloHub
//

import Foundation
import Observation
import UniformTypeIdentifiers

/// One of her consents by link (D188 G, D191, D227): her title, her words exactly as she has them or her own document
/// shown page by page, and how the client signs: a selfie as her profession allows, initials on every page of a
/// document, a separate image-use tick in her words. Saving a sent version with other signed content makes a new
/// version (said before she saves; with signers, asked first, A24a); a signed copy keeps what it signed (D228).
/// A new one can bring its words from paper (F5a, F5c, D226): scanned or from a file, read on the iPhone, as
/// printed, with the words Vision was unsure of to check and the signature, initials and date lines left to the
/// signing.
@MainActor
@Observable
final class ConsentEditorViewModel {
    /// Her title, at most `CustomFormRules.titleLimit` (the server's `FORM.titleChars`).
    var title: String {
        didSet {
            let capped = CustomFormRules.capped(title, to: CustomFormRules.titleLimit)
            if capped != title { title = capped }
        }
    }
    var text: String
    /// The switch as she set it; an injector's is locked on (`isSelfieLocked`).
    var asksSelfie: Bool
    /// Her words in the box, or her own document (F5a, F5b).
    var mode: ConsentContentMode
    /// D227: the client initials every page of her document.
    var asksInitials: Bool
    /// D227: a separate image-use tick, in her own words.
    var asksImageUse: Bool
    /// Her image-use words, at most `FormConsentText.maxImageUseCharacters` (the server's limit).
    var imageUseText: String {
        didSet {
            let limit = FormConsentText.maxImageUseCharacters
            if imageUseText.count > limit { imageUseText = String(imageUseText.prefix(limit)) }
        }
    }
    let rule: ConsentSelfieRule
    private(set) var isSaving = false
    /// The issues show only after she tried to save.
    private(set) var showsIssues = false
    private(set) var errorMessage: String?
    /// Saving needs Pro (D121, Q5): the plan sheet.
    var showsPro = false
    /// The version as saved, once she saved.
    private(set) var saved: CustomForm?

    // MARK: - Her document (F5b)

    /// The document she attached, drawn into pages.
    private(set) var attachment: ConsentAttachment?
    /// The pages drawn on this screen and not kept yet: they go into the vault when she saves.
    private var newPages: [ConsentPageImage] = []
    private(set) var isDrawing = false
    private(set) var attachProblem: ConsentAttachProblem?
    var showsFileImporter = false
    var showsPages = false
    private let files: any ConsentDocumentReading
    private let renderer: any ConsentDocumentRendering

    // MARK: - New version (A24a)

    /// Asked before saving a new version that clients signed an earlier one of.
    var newVersionAsk: ConsentNewVersionAsk?
    private let links: FormLinkService?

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
    private var initial: CustomForm
    private let forms: FormsService

    init(
        form: CustomForm, rule: ConsentSelfieRule, forms: FormsService, paper: ConsentPaperText? = nil,
        reader: (any FormTextReading)? = nil, links: FormLinkService? = nil,
        files: any ConsentDocumentReading = SystemConsentDocumentReader(),
        renderer: any ConsentDocumentRendering = SystemConsentDocumentRenderer()
    ) {
        let stored = forms.form(form.formID)
        self.stored = stored
        let base = stored ?? form
        self.base = base
        self.rule = rule
        self.forms = forms
        title = base.title
        text = base.consent?.text ?? ""
        asksSelfie = ConsentEditorRules.shownSelfie(of: base, rule: rule)
        attachment = base.consent?.attachment
        mode = base.consent?.attachment == nil ? .text : .document
        asksInitials = base.consent?.asksInitials ?? false
        asksImageUse = base.consent?.imageUse != nil
        imageUseText = base.consent?.imageUse ?? ""
        initial = base
        self.paper = paper
        uncertain = paper?.uncertain ?? []
        self.reader = reader
        self.links = links
        self.files = files
        self.renderer = renderer
        initial = draft
    }

    // MARK: - Derived

    var draft: CustomForm {
        ConsentEditorRules.applying(
            title: title, text: text, asksSelfie: asksSelfie, rule: rule, to: base,
            options: ConsentEditorOptions(
                imageUse: asksImageUse ? imageUseText : nil, attachment: mode == .document ? attachment : nil,
                asksInitials: asksInitials, asksSignedAgain: base.consent?.asksSignedAgain ?? false
            )
        )
    }

    var isNew: Bool { stored == nil }

    var isSelfieLocked: Bool { !rule.canSwitchOff }

    /// Something she wrote or switched would be lost by closing.
    var hasChanges: Bool { CustomFormRules.cleaned(draft) != CustomFormRules.cleaned(initial) }

    var issues: [FormIssue] { showsIssues ? ConsentEditorRules.issues(draft) : [] }

    var hasTitleIssue: Bool { issues.contains(.noTitle) }

    /// The words are missing or too many: said under the text (or, with no document yet, under the document row).
    var textIssue: FormIssue? { issues.first { $0 == .noConsentText || $0 == .consentTooLong } }

    /// The image-use tick is on with none of her words: said under the field once she tried to save.
    var lacksImageUseWords: Bool {
        showsIssues && ConsentEditorRules.lacksImageUseWords(asks: asksImageUse, words: imageUseText)
    }

    /// "Initial every page" only means something beside a document.
    var showsInitials: Bool { mode == .document }

    /// Said before she saves: the version was sent, so the change is a new version.
    var makesNewVersion: Bool { ConsentEditorRules.makesNewVersion(from: stored, to: draft) }

    /// "Version 2 · text code 3F9A 21C7", for a consent already saved.
    var versionCode: (version: Int, code: String)? {
        guard let stored, let consent = stored.consent else { return nil }
        return (stored.version, ConsentTextHash.code(of: consent.hash))
    }

    // MARK: - Document

    var documentTypes: [UTType] { files.allowedContentTypes }

    /// The links already read, so A24a can say who signed (an offline phone just does not ask).
    func load() async {
        await links?.load()
    }

    /// What the file importer gave back: drawn into pages, or why it could not be.
    func attach(_ result: Result<URL, any Error>) {
        Task { await attachAsync(result) }
    }

    func attachAsync(_ result: Result<URL, any Error>) async {
        guard !isDrawing else { return }
        attachProblem = nil
        let url: URL
        switch result {
        case .success(let picked): url = picked
        case .failure(let error):
            if (error as? CocoaError)?.code != .userCancelled { attachProblem = .unreadable }
            return
        }
        isDrawing = true
        defer { isDrawing = false }
        do {
            let file = try await files.readFile(at: url)
            let drawn = try await renderer.render(file)
            if attachment == nil { asksInitials = true }
            attachment = drawn.attachment
            newPages = drawn.images
            if title.trimmingCharacters(in: .whitespaces).isEmpty {
                title = ConsentEditorRules.title(fromFileName: file.fileName)
            }
        } catch {
            attachProblem = ConsentAttachProblem(error)
        }
    }

    /// One page's JPEG for "View": drawn on this screen, or kept in the vault.
    func pageData(_ sha256: String) async -> Data? {
        if let page = newPages.first(where: { $0.sha256 == sha256 }) { return page.data }
        return try? await forms.consentPage(sha256: sha256)?.data
    }

    // MARK: - Paper

    /// "Scan paper" and "From a file" (F5a): for a new consent with no words yet, so nothing she wrote is replaced.
    var canReadPaper: Bool {
        reader != nil && isNew && mode == .text && !isReadingPaper
            && text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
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

    /// How many clients signed a version before the one this save makes (A24a); 0 when the links are not read.
    var signedEarlier: Int {
        guard let stored, let links else { return 0 }
        return ConsentVersionRules.signedEarlier(
            than: stored.version + 1, links: links.links(ofForm: stored.formID), formID: stored.formID
        )
    }

    /// Saves her consent; the saved version, or nil when something stopped it (said on screen) or A24a asks first.
    /// `asksSignedAgain` is her answer to A24a; nil before she was asked.
    @discardableResult
    func saveAsync(asksSignedAgain: Bool? = nil) async -> CustomForm? {
        guard !isSaving else { return nil }
        guard ConsentEditorRules.issues(draft).isEmpty,
              !ConsentEditorRules.lacksImageUseWords(asks: asksImageUse, words: imageUseText)
        else {
            showsIssues = true
            return nil
        }
        let newVersion = makesNewVersion
        if newVersion, asksSignedAgain == nil, let stored, signedEarlier > 0 {
            newVersionAsk = ConsentNewVersionAsk(version: stored.version + 1, signedEarlier: signedEarlier)
            return nil
        }
        newVersionAsk = nil
        var toSave = draft
        if newVersion { toSave.consent?.asksSignedAgain = asksSignedAgain ?? false }
        isSaving = true
        errorMessage = nil
        defer { isSaving = false }
        do {
            if let pages = toSave.consent?.attachment?.pages.map(\.sha256) {
                try await forms.keep(newPages.filter { pages.contains($0.sha256) })
            }
            let outcome = try await forms.save(toSave, basedOn: stored?.version)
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
