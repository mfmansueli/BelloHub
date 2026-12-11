//
//  TreatmentFlowViewModel.swift
//  BelloHub
//

import Foundation
import Observation

/// The state of the whole visit flow: who the visit is for, the questions of her template, what she has answered,
/// the photos, the visit day, the draft's automatic save, the transcript and proposals of the voice path, and the
/// finalized record. The draft, voice, review, photo and next-session parts are in extensions of this class (one file
/// each); the rules they apply are pure types in `Support/`. Nothing here reaches the network: the vault is the only
/// store.
///
/// Properties the extensions change are plain `var`s with an internal setter, because `private(set)` would stop an
/// extension in another file from writing them; screens only read them.
@MainActor
@Observable
final class TreatmentFlowViewModel {
    enum LoadState: Equatable {
        case loading
        case ready
        /// The client was deleted or merged away while the flow was opening.
        case clientMissing
        case failed
    }

    let request: TreatmentFlowRequest
    var path: [TreatmentFlowStep] = []
    /// The camera, full screen over the form, for a photo of this kind; nil while it is closed.
    var cameraKind: PhotoKind?
    var loadState = LoadState.loading
    var client: Client?
    var service: Service?
    /// The options of the chosen service she ticked (D183); empty for a plain service.
    var serviceOptionIDs: [UUID] = []
    var appointment: Appointment?
    /// Her services, for a visit with no appointment: she picks what was done.
    var services: [Service] = []
    /// Every service she has, on or off: a switched-off service still narrows a record field (FT-03).
    var knownServiceIDs: Set<UUID> = []
    var fields: [TreatmentFormField] = []
    /// The form's fields plus the recommendation, which only the voice path proposes.
    var reviewFields: [TreatmentFormField] = []
    var draft = TreatmentDraft()
    /// What the form holds only while it is open (`TreatmentFlowViewModel+Line`).
    var extras = VisitFormExtras()
    var locale = Locale.current
    /// The day and time the treatment happened; the appointment's start or now, and she can change it.
    var performedAt = Date()

    // Voice path.
    var voiceAvailability: VoiceAvailability?
    var structuringAvailable = false
    var transcript = ""
    var isListening = false
    var elapsed: TimeInterval = 0
    var heardNothing = false
    var proposals: [ReviewProposal] = []
    var rejectedCount = 0
    var usedTranscript = false
    var aiAssisted = false

    // Saving.
    var isSaving = false
    var failure: Failure?
    var showsValidation = false
    /// The record as stored now: the draft while she works, the finalized record after.
    var savedRecord: TreatmentRecord?
    var autosave = AutosaveState.idle
    var autosaveTask: Task<Void, Never>?
    /// Her "Finalize" is writing: the button shows its spinner and takes no second tap.
    var isFinalizing = false
    /// The write in progress (`persist`), so the next one waits for it instead of racing it or being dropped.
    @ObservationIgnored var runningSave: Task<Bool, Never>?

    // Photos and next visit.
    var photos: [FlowPhoto] = []
    /// A signed photo consent is on record (D55): shown under the photos, it decides nothing (D143m).
    var hasPhotoConsent = false
    /// The client's consents on record, for "Sign here" on her consents not signed yet (P4, D243).
    var consents: [ConsentRecord] = []
    /// What "Before you start" reads besides the consents and the service (P8, F13): her forms, the client's health
    /// forms and "Ask again every" (`careInput`, `care`).
    var careSource = BeforeVisitCare.Input()
    var careHealthForms: [HealthForm] = []
    var isProcessingPhoto = false
    var nextWeeks = NextSessionRules.fallbackWeeks
    /// The names in her product list, offered while she fills in the products used.
    var productNames: [String] = []
    /// Her product list itself, for Edit and Delete on "Products used" (`TreatmentFlowViewModel+OptionEditing`).
    var products: [Product] = []
    /// The profession catalog the fields were last built from, for the template rules of Edit and Delete.
    var formCatalog: ProfessionCatalog?
    /// How far the closing of an older visit went (routine-a item 7); only resumed, never started any more.
    var closing: VisitClosing?
    /// Her latest record of this client and service, for "Same as last visit" (routine-a item 8).
    var lastVisit: TreatmentRecord?
    /// The client's last finalized visit of any service, for "Use as base" when this service has none.
    var latestVisit: TreatmentRecord?
    /// The visits before this one, for what to read at the top of the form (`TreatmentFlowViewModel+BeforeVisit`).
    var visitsBefore = BeforeVisitSummary.Visits()
    /// The field she just made from the form, marked on screen (`TreatmentFlowViewModel+NewField`).
    var newFieldKey: String?
    /// A word she wrote that is not among the field's suggestions yet: the field offers "Save to suggestions" under
    /// it, once (MR-C16, D297). Never saved on its own.
    var offeredSuggestion: OfferedSuggestion?
    /// Words she added with "New option" on this visit only, per field: they stay in the field's list as chips for
    /// this visit, first, so what she just added is in sight (D297).
    var visitWords: [String: [String]] = [:]
    /// The parts copied from a past visit she used as the base, kept until the first save carries them.
    var carriedFromBase: TreatmentRecord?
    /// The client's treatment plans this visit can count for, and the one it does (D62-9,
    /// `TreatmentFlowViewModel+Plan`). `planChosenByHer` stops the flow from changing her choice by itself.
    var planChoices: [SessionPlanChoice] = []
    var sessionPlanID: UUID?
    var planChosenByHer = false
    /// What the flow wrote in the form by itself, by field key. A form holding only these is still empty: nothing is
    /// stored until she changes something.
    var startingValues: [String: String] = [:]

    let repository: (any ClientRecordRepository)?
    let profile: ProfileService
    let voice: any VoiceCapturing
    let structuring: any RecordStructuring
    let photoProcessing: any PhotoProcessing
    /// Where the closing progress of older visits is kept (per user, on this iPhone); nil in tests that do not look.
    let closings: FollowUpQueueService?
    /// Her saved options (techniques), for "+ Add"; nil in tests that do not look.
    let options: OptionCatalogService?
    /// The calendar, to close the visit's booking from the Saved step (`TreatmentFlowViewModel+Booking`); nil in
    /// tests that do not look.
    let appointments: AppointmentService?
    /// The app's toasts: what the form does that its screen does not show (docs/plans/toasts.md rows W41 to W49).
    let toasts: ToastService
    var bookingCompletion = BookingCompletion.idle
    /// What was done since the visit was saved (`TreatmentFlowViewModel+Saved`).
    var savedProgress = SavedProgress()
    /// The booking this visit was linked to by itself, or the ones she is asked to choose from
    /// (`TreatmentFlowViewModel+BookingLink`).
    var bookingAutoLinked = false
    /// The service she had chosen before the booking brought its own; nil when the booking replaced none.
    var replacedService: Service?
    var bookingChoices: [Appointment] = []
    /// The check-in reminder of a reaction to follow up; nil when notifications are off.
    let remind: (@MainActor (UUID, UUID) async -> Void)?
    let now: @Sendable () -> Date
    /// The iPhone's own time zone, for the moments that happen on it (`phoneClock`).
    let phoneZone: @Sendable () -> TimeZone
    let makeID: @Sendable () -> UUID
    let names: FieldNames
    /// How long the draft waits after a change before it is written, so typing is not a save per letter.
    let autosaveDelay: Duration
    /// Fixed when the flow opens, so every save (automatic or not) writes the same record and a retry never adds a
    /// second one. Replaced at load by the record already made for the appointment, if there is one.
    var recordID: UUID
    var listenTask: Task<Void, Never>?
    var tickTask: Task<Void, Never>?
    var organizeTask: Task<Void, Never>?
    var startedAt: Date?

    init(
        request: TreatmentFlowRequest,
        repository: (any ClientRecordRepository)?,
        profile: ProfileService,
        voice: any VoiceCapturing = UnavailableVoiceCapture(),
        structuring: any RecordStructuring = UnavailableRecordStructuring(),
        photoProcessing: any PhotoProcessing = ImageIOPhotoProcessing(),
        closings: FollowUpQueueService? = nil,
        options: OptionCatalogService? = nil,
        appointments: AppointmentService? = nil,
        toasts: ToastService = ToastService(),
        remind: (@MainActor (UUID, UUID) async -> Void)? = nil,
        names: FieldNames,
        autosaveDelay: Duration = .milliseconds(800),
        now: @escaping @Sendable () -> Date = { Date() },
        phoneZone: @escaping @Sendable () -> TimeZone = { TimeZone.current },
        makeID: @escaping @Sendable () -> UUID = { UUID() }
    ) {
        self.request = request
        self.repository = repository
        self.profile = profile
        self.voice = voice
        self.structuring = structuring
        self.photoProcessing = photoProcessing
        self.closings = closings
        self.options = options
        self.appointments = appointments
        self.toasts = toasts
        self.remind = remind
        self.names = names
        self.autosaveDelay = autosaveDelay
        self.now = now
        self.phoneZone = phoneZone
        self.makeID = makeID
        // A record she is continuing (or an older visit she is resuming) keeps its own id.
        self.recordID = request.recordID ?? request.resumeRecordID ?? makeID()
    }

    // MARK: - Derived

    var clientID: UUID { request.clientID }

    /// The day the visit happened (or is happening), as set on the form.
    var visitDate: Date { performedAt }

    /// The record is finalized and its 24 hours are over: its fields read only, photos can still be added.
    var isLocked: Bool {
        guard let record = savedRecord, !record.isDraft else { return false }
        return RecordLockPolicy.isLocked(lockedAt: record.lockedAt, now: now())
    }

    var isFinalized: Bool { savedRecord.map { !$0.isDraft } ?? false }

    /// Something worth keeping: an answer or a result she gave, or a photo. An empty draft is never stored.
    var hasContent: Bool { draft.hasAnswers(besides: startingValues) || !photos.isEmpty }

    var issues: [TreatmentRecordBuilder.Issue] {
        var found = TreatmentRecordBuilder.issues(of: draft, fields: fields, locale: locale)
            .filter { $0 != .nothingToSave }
        // A visit documented only with photos is a complete record too, and so is a past visit repeated as it was.
        // Only the service's standard aftercare text is not.
        if !hasContent, carriedFromBase == nil { found.insert(.nothingToSave, at: 0) }
        return found
    }

    var canFinalize: Bool { !isSaving && issues.isEmpty && !isLocked }

    // MARK: - Loading

    /// Reads the client, the visit, her services, the photo consent and her template; then opens the record she is
    /// continuing (or the one already made for this appointment), or starts from a past visit she chose as the base.
    /// Safe to call again after a failure.
    func load() async {
        guard loadState != .ready else { return }
        guard let repository else {
            loadState = .failed
            return
        }
        do {
            guard let loaded = try await repository.client(id: request.clientID) else {
                loadState = .clientMissing
                return
            }
            client = loaded
            if let appointmentID = request.appointmentID {
                appointment = try await repository.appointment(id: appointmentID)
            }
            let allServices = try await loadServices(from: repository)
            let records = try await repository.records(for: loaded.id)
            let existing = existingRecord(in: records)
            if existing == nil {
                let bookings = (try? await repository.appointments(for: loaded.id)) ?? []
                suggestBooking(appointments: bookings, records: records)
            }
            let serviceID = existing?.serviceID ?? request.serviceID ?? appointment?.serviceID
            if let serviceID { service = allServices.first { $0.id == serviceID } }
            takeServiceOfAutoLink()
            consents = try await repository.consents(for: loaded.id)
            hasPhotoConsent = PhotoConsentRules.latestPhotoConsent(consents) != nil
            await loadCare(from: repository, clientID: loaded.id)
            products = (try? await repository.products()) ?? []
            productNames = products.map(\.name)
            rememberPastVisits(records, serviceID: service?.id ?? serviceID)
            if profile.template == nil { await profile.load() }
            await options?.loadIfNeeded()
            buildFields()
            // A visit opened before its appointment starts is still today, never a day to come.
            performedAt = min(appointment?.startsAt ?? now(), now())
            nextWeeks = NextSessionRules.suggestedWeeks(serviceFollowUpWeeks: service?.followUpWeeks)
            if let existing {
                await open(existing)
            } else if let base = request.base, let source = records.first(where: { $0.id == base.recordID }) {
                applyBase(source, parts: base.parts)
            }
            await loadPlans(records: records)
            await loadVisitsBefore()
            await refreshVoiceAvailability()
            loadState = .ready
            resumeClosingIfRequested()
        } catch {
            loadState = .failed
        }
    }

    /// She changed the interface language while the flow is open: the field names follow; what she typed stays.
    func useLocale(_ new: Locale) {
        locale = new
        if loadState == .ready { buildFields() }
    }

    func reload() {
        loadState = .loading
        Task { await load() }
    }

    /// The record this flow continues: the one the request names, else the one already made for the appointment
    /// (`RecordForAppointment`), so opening "Register visit" twice for one appointment never makes two records.
    private func existingRecord(in records: [TreatmentRecord]) -> TreatmentRecord? {
        if let named = request.recordID ?? request.resumeRecordID {
            return records.first { $0.id == named }
        }
        guard let found = RecordForAppointment.existing(in: records, appointmentID: request.appointmentID) else {
            return nil
        }
        recordID = found.id
        return found
    }

    /// Rebuilds the fields after her template changed (a choice saved from the form); what she wrote stays.
    func buildFieldsKeepingAnswers() {
        let answers = draft
        buildFields()
        draft = answers
    }

    private func buildFields() {
        // Field names are interface text (she reads them), so they come in the interface language.
        let localization = AppLocalization(resolving: locale)
        let catalog = (try? ProfessionCatalog.loadBundled(localization: localization))
            ?? ProfessionCatalog(localization: localization.rawValue, status: "needs_review", entries: [])
        formCatalog = catalog
        let template = TreatmentFormFields.resolve(
            template: profile.template, professions: profile.profile?.professions ?? [], catalog: catalog,
            notesName: names.notes, serviceID: service?.id, existingServiceIDs: knownServiceIDs
        )
        let professions = profile.profile?.professions ?? []
        fields = TreatmentFormFields.withVisitFields(
            template, aftercareName: names.aftercare, reactionName: names.reaction, reminderName: names.reminder,
            tags: TreatmentFormFields.visitTags(professions: professions, catalog: catalog)
        )
        reviewFields = TreatmentFormFields.withRecommendation(fields, name: names.recommendation)
        prefillAftercare()
    }

    /// The service's own aftercare text starts the aftercare field of a new visit, ready to edit: a convenience she
    /// can clear. A record she is continuing keeps what it says.
    func prefillAftercare() {
        guard savedRecord == nil, let template = service?.aftercareTemplate,
              !template.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty,
              let field = fields.first(where: { $0.role == .aftercare }), draft.value(for: field.key).isEmpty
        else { return }
        draft.set(template, for: field.key)
        startingValues[field.key] = draft.value(for: field.key)
    }

    // MARK: - Navigation

    /// Replaces the screen on top of the stack, so Back never returns to a step that is over (listening, organizing).
    func replaceTop(with step: TreatmentFlowStep) {
        if !path.isEmpty { path.removeLast() }
        path.append(step)
    }

    /// Back to the visit form, the root of the flow (after the voice path, or after reviewing proposals).
    func returnToForm() {
        path = []
    }

    /// Her dictated words become the notes field, once, so nothing she said is lost when the technology cannot
    /// organize it (or when she would rather not wait). The record then says it came from voice.
    func applyTranscriptAsNotes() {
        guard VoiceFlowRules.hasContent(transcript) else { return }
        let existing = draft.value(for: TreatmentFormField.notesKey)
        guard !existing.contains(transcript) else { return }
        draft.set(existing.isEmpty ? transcript : existing + "\n" + transcript, for: TreatmentFormField.notesKey)
        usedTranscript = true
        draftChanged()
    }
}

// MARK: - Closing

extension TreatmentFlowViewModel {
    /// Stops everything that is running. Called when the flow closes.
    func tearDown() {
        listenTask?.cancel()
        tickTask?.cancel()
        organizeTask?.cancel()
        if isListening {
            isListening = false
            Task { _ = await voice.stop() }
        }
    }
}

// MARK: - Services

extension TreatmentFlowViewModel {
    /// Her services: the active ones to pick from, and every id (on or off) for the record fields they narrow (FT-03).
    func loadServices(from repository: any ClientRecordRepository) async throws -> [Service] {
        let all = try await repository.services()
        services = all.filter { $0.isActive && !$0.isPackage }
        knownServiceIDs = Set(all.map(\.id))
        return all
    }
}
