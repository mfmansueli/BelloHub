//
//  ClientHealthViewModel.swift
//  BelloHub
//

import Foundation
import Observation

/// One client's health papers and answers: the health forms and consents the professional filled in and signed with the
/// client in person (D55, D60), the patch tests, and the health forms answered in the app or from the booking page.
/// The app keeps a record of each paper (label, date, a photo or file of it); it asks no questions itself. It loads
/// from the vault, derives what the screens show with the pure rules, and owns the two sheets (a patch test, a form or
/// consent record) so their lifetime is the screen's. The record's Documents uses it for the papers, the sheets and
/// the review rule; the health form answer page (`HealthFormAnswerView`, D173) uses it for one form's answers; the
/// pre-visit line uses it to open a sheet (`HealthStartSheets`). It used to back the "Health and consents" folder,
/// which D173 removed.
@MainActor
@Observable
final class ClientHealthViewModel {
    let clientID: UUID
    private(set) var isLoading = false
    private(set) var hasLoaded = false
    private(set) var errorMessage: String?
    private(set) var client: Client?
    private(set) var forms: [HealthForm] = []
    private(set) var consents: [ConsentRecord] = []
    private(set) var patchTests: [PatchTest] = []
    /// Files she keeps for the client, and the ones the client sent (D188 H2.5), newest first.
    private(set) var clientFiles: [ClientFile] = []
    /// Her products, for the patch test's one-tap product chips.
    private(set) var products: [Product] = []
    private(set) var templates: [HealthFormTemplate] = []
    private(set) var catalog: HealthFormCatalog?
    /// Her visits, newest first, so a document can say which visit it belongs to (optional).
    private(set) var visits: [TreatmentRecord] = []
    /// Her consents (current versions), so a signed paper can say which one it is (A21b).
    private(set) var consentForms: [CustomForm] = []
    /// The health form whose answers the answer page shows (D173); nil where no single form is shown (Documents).
    let formID: UUID?
    /// The sheets. Setting one to nil closes it; the view reloads when a sheet goes away.
    var patchSheet: PatchTestViewModel?
    var consentSheet: ConsentRecordViewModel?
    var fileSheet: ClientFileViewModel?

    private let repository: (any HealthRepository)?
    private let records: (any TreatmentRepository)?
    private let fileStore: (any ClientFileRepository)?
    private let catalogStore: (any CatalogRepository)?
    private let formStore: (any CustomFormRepository)?
    private let profile: ProfileService
    private let catalogProvider: any HealthFormCatalogProviding
    private let photos: any PhotoProcessing
    private let files: any ConsentDocumentReading
    private let localization: AppLocalization
    private let locale: Locale
    /// Handed to the two sheets, which say what they saved once they close (toasts.md 2.4, C35 to C39).
    private let toasts: ToastService?
    private let now: @Sendable () -> Date
    private let makeID: @Sendable () -> UUID

    init(
        clientID: UUID,
        formID: UUID? = nil,
        repository: (any HealthRepository)?,
        records: (any TreatmentRepository)? = nil,
        fileStore: (any ClientFileRepository)? = nil,
        catalogStore: (any CatalogRepository)? = nil,
        formStore: (any CustomFormRepository)? = nil,
        profile: ProfileService,
        catalogProvider: any HealthFormCatalogProviding = BundleHealthFormCatalogProvider(),
        photos: any PhotoProcessing = ImageIOPhotoProcessing(),
        files: any ConsentDocumentReading = SystemConsentDocumentReader(),
        locale: Locale = .current,
        toasts: ToastService? = nil,
        now: @escaping @Sendable () -> Date = { Date() },
        makeID: @escaping @Sendable () -> UUID = { UUID() }
    ) {
        self.clientID = clientID
        self.formID = formID
        self.repository = repository
        self.records = records
        self.fileStore = fileStore
        self.catalogStore = catalogStore
        self.formStore = formStore
        self.profile = profile
        self.catalogProvider = catalogProvider
        self.photos = photos
        self.files = files
        self.locale = locale
        self.localization = AppLocalization(locale: locale)
        self.toasts = toasts
        self.now = now
        self.makeID = makeID
    }

    // MARK: - Loading

    /// Fire-and-forget entry point (a retry button, a sheet that closed); `load()` is what `.refreshable` awaits.
    func reload() {
        Task { await load() }
    }

    /// Reads the client, her forms, consents and patch tests, the form versions and the catalog. A second call while
    /// one is running does nothing. A failure keeps what was already on screen.
    func load() async {
        guard !isLoading else { return }
        guard let repository else {
            errorMessage = String(interface: LocalizedStringResource("health.error.load"))
            return
        }
        isLoading = true
        errorMessage = nil
        defer { isLoading = false }
        do {
            guard let loadedClient = try await repository.client(id: clientID) else {
                errorMessage = String(interface: LocalizedStringResource("health.error.load"))
                return
            }
            let loadedCatalog = try catalogProvider.catalog(for: localization)
            forms = try await repository.healthForms(for: clientID)
            consents = try await repository.consents(for: clientID)
            patchTests = try await repository.patchTests(for: clientID)
            templates = try await repository.healthFormTemplates()
            // Files and products only add to the screen: one that cannot be read never hides the papers.
            clientFiles = (try? await fileStore?.clientFiles(for: clientID)) ?? []
            products = (try? await catalogStore?.products()) ?? []
            consentForms = ClientModeEntryRules.offered(
                CustomFormRules.currentVersions(of: (try? await formStore?.customForms()) ?? []), kind: .consent
            )
            // A visit list that cannot be read only costs the optional link, never the screen.
            // Finalized visits only: a draft may still be discarded, which would leave the document pointing nowhere.
            visits = ((try? await records?.records(for: clientID)) ?? [])
                .filter { !$0.isDraft }
                .sorted { ($0.performedAt ?? $0.createdAt) > ($1.performedAt ?? $1.createdAt) }
            client = loadedClient
            catalog = loadedCatalog
            hasLoaded = true
        } catch {
            errorMessage = String(interface: LocalizedStringResource("health.error.load"))
        }
    }

    // MARK: - What the screen shows

    var formatters: Formatters {
        let zone = profile.profile.flatMap { TimeZone(identifier: $0.timeZoneID) } ?? .current
        return Formatters(locale: locale, timeZone: zone, currencyCode: profile.profile?.currencyCode ?? "USD")
    }

    /// The form the answer page reads. Nil when it is gone (deleted with the client's data): the page says so rather
    /// than showing another form's answers.
    var shownForm: HealthForm? {
        guard let formID else { return nil }
        return forms.first { $0.id == formID }
    }

    var currentTemplate: HealthFormTemplate? { HealthFormTemplateRules.current(of: templates) }

    /// "Ask again every": the professional's setting, or the default until she has edited the form.
    var reviewMonths: Int { currentTemplate?.reviewEveryMonths ?? HealthFormTemplateRules.defaultReviewMonths }

    /// The papers kept in the "Health forms" folder (D60), newest first.
    var healthForms: [ConsentRecord] { consents.filter { $0.kind == .healthForm } }

    /// Every other signed paper: treatment, photos, guardian, her own.
    var otherConsents: [ConsentRecord] { consents.filter { $0.kind != .healthForm } }

    /// "Next review on": counted from the last time she gave her health history, on paper or in the app before D60.
    /// Nil until there is a dated one.
    var reviewStatus: HealthReviewStatus? {
        guard let date = HealthFormTemplateRules.lastHealthFormDate(forms: forms, records: consents) else { return nil }
        return HealthFormTemplateRules.reviewStatus(
            signedAt: date, months: reviewMonths, now: now(), calendar: formatters.calendar
        )
    }

    /// "Health form · yesterday, 18:20" under the client's name on the answer page; only "Health form" when the form
    /// has no date. The moment is the one the review of her own forms uses (`recentMoment`).
    var headerLine: String {
        let title = text("clientRecord.documents.healthForm")
        guard let signedAt = shownForm?.signedAt else { return title }
        return "\(title) · \(formatters.recentMoment(signedAt, now: now(), midSentence: true))"
    }

    /// The first name, for "Reported by Ana".
    var clientFirstName: String {
        client?.name.split(separator: " ").first.map(String.init) ?? client?.name ?? ""
    }

    /// The rows of the shown form, read against the questions of the version it was signed on.
    var answerRows: [HealthAnswerSummary.Row] {
        shownForm.map(rows(of:)) ?? []
    }

    /// The rows of one form, read against the questions of the version it was signed on.
    func rows(of form: HealthForm) -> [HealthAnswerSummary.Row] {
        guard let catalog else { return [] }
        let template = HealthFormTemplateRules.template(forVersion: form.formVersion, in: templates)
        let labels = HealthAnswerSummary.Labels(
            yes: text("health.answer.yes"), no: text("health.answer.no"), none: text("health.answer.none"),
            notAnswered: text("health.answer.notAnswered")
        )
        let formatters = formatters
        return HealthAnswerSummary.rows(
            form: form, template: template, catalog: catalog, labels: labels, list: formatters.list
        )
    }

    private func text(_ key: LocalizedStringResource) -> String {
        String(localized: key.localized(in: locale))
    }

    /// "Keep on record" from the answer (CV-RE3): the form's allergies join the record's, written once the vault takes
    /// them. False when it did not; what she saw stays as it was.
    func keepAllergies() async -> Bool {
        guard let repository, var client else { return false }
        let added = allergiesToKeep
        guard !added.isEmpty else { return true }
        client.allergies += added
        do {
            _ = try await repository.save(client)
        } catch {
            return false
        }
        self.client = client
        return true
    }

    // MARK: - Sheets

    func startPatchTest() {
        guard let repository, patchSheet == nil else { return }
        patchSheet = PatchTestViewModel(
            clientID: clientID, repository: repository,
            productSuggestions: PatchTestRules.productSuggestions(products),
            placeSuggestions: PatchTestRules.placeSuggestions(for: professions), toasts: toasts, now: now,
            makeID: makeID
        )
    }

    /// A saved patch test opened to be changed (CLI-05): the result she read later ("See later"), the date, a note.
    func open(_ patchTest: PatchTest) {
        guard let repository, patchSheet == nil else { return }
        patchSheet = PatchTestViewModel(
            clientID: clientID, existing: patchTest, repository: repository,
            productSuggestions: PatchTestRules.productSuggestions(products),
            placeSuggestions: PatchTestRules.placeSuggestions(for: professions), toasts: toasts, now: now,
            makeID: makeID
        )
    }

    // MARK: - Files (D188 H2.5)

    /// "File": an exam, a report or a prescription the client brought.
    func startFile() {
        guard let fileStore, fileSheet == nil else { return }
        fileSheet = ClientFileViewModel(
            clientID: clientID, repository: fileStore, kinds: fileKinds, visits: visits, photos: photos,
            files: files, toasts: toasts, now: now, makeID: makeID
        )
    }

    /// Opens a file. One the client sent is marked seen first, so it leaves To see for Kept.
    func open(_ file: ClientFile) {
        guard fileSheet == nil else { return }
        let opened = markSeen(file)
        guard let fileStore else { return }
        fileSheet = ClientFileViewModel(
            clientID: clientID, existing: opened, repository: fileStore, kinds: fileKinds, visits: visits,
            photos: photos, files: files, toasts: toasts, now: now, makeID: makeID
        )
    }

    /// A file the client sent is seen once she opens it (F4), its detail or its editor; it loses the dot.
    @discardableResult
    func markSeen(_ file: ClientFile) -> ClientFile {
        guard file.isNew, let fileStore else { return file }
        var opened = file
        opened.seenAt = now()
        clientFiles = clientFiles.map { $0.id == file.id ? opened : $0 }
        let seen = opened
        Task { try? await fileStore.save(seen) }
        return opened
    }

    private var professions: [ProfessionID] { profile.profile?.professions ?? [] }

    /// "What is it": the common kinds, then what her professions keep.
    var fileKinds: [ClientFileKind] {
        let catalog = try? ProfessionCatalog.loadBundled(localization: localization)
        let suggestions = professions.flatMap { catalog?.entry(for: $0)?.fileSuggestions ?? [] }
        return ClientFileRules.kinds(suggestions: suggestions, title: commonKindTitle)
    }

    private func commonKindTitle(_ id: String) -> String {
        let key: LocalizedStringResource = switch id {
        case "exam": "clientFile.kind.exam"
        case "report": "clientFile.kind.report"
        case "prescription": "clientFile.kind.prescription"
        default: "clientFile.kind.other"
        }
        return key.resolved(in: locale)
    }

    /// A new record of a paper signed in person (D55, D60): a health form or a consent. The sheet starts signed,
    /// dated today, on the kind she tapped.
    func startConsent(kind: ConsentKind = .treatment) {
        guard let repository, consentSheet == nil else { return }
        consentSheet = ConsentRecordViewModel(
            clientID: clientID, kind: kind, repository: repository, visits: visits, consents: consentForms,
            photos: photos, files: files, toasts: toasts, now: now, makeID: makeID
        )
    }

    func startHealthForm() {
        startConsent(kind: .healthForm)
    }

    /// A health form filled in for someone under 18 (D17): the consent sheet opens on the guardian's kind, so she notes
    /// the parent's or guardian's consent from the answer page itself (D173).
    func startGuardianConsent() {
        startConsent(kind: .guardian)
    }

    /// Opens the sheet another screen asked for (`ClientHealthStart`), once the papers have loaded.
    func start(_ start: ClientHealthStart) {
        switch start {
        case .consent: startConsent()
        case .patchTest: startPatchTest()
        }
    }

    /// Edits an existing consent record in the same sheet.
    func open(_ consent: ConsentRecord) {
        guard let repository, consentSheet == nil else { return }
        consentSheet = ConsentRecordViewModel(
            clientID: clientID, existing: consent, repository: repository, visits: visits, consents: consentForms,
            photos: photos, files: files, toasts: toasts, now: now, makeID: makeID
        )
    }
}
