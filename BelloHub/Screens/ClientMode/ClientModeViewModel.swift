//
//  ClientModeViewModel.swift
//  BelloHub
//

import Foundation
import Observation

/// Client mode (P4, D240): her iPhone in the client's hands, showing only the form or consent she chose, for one client.
/// The client answers one question at a time (F9b to F9d) or reads and signs (F9e), with the signature on its own
/// landscape screen (F9e-assinar) and then the selfie (F9e-selfie). The last step files it in the client's record on
/// this iPhone (no server), and "Hand back" asks for her Face ID or passcode before her app shows again (F9f). Two
/// minutes without a touch lock it, keeping what was done (F9h).
@MainActor
@Observable
final class ClientModeViewModel {
    enum Stage: Hashable {
        case question(Int)
        case consent
        case signature(ClientModeSignatureTarget)
        case selfie
        /// Filed: "All set, Ana" and Hand back (F9f).
        case done
    }

    enum SaveState: Equatable {
        case idle
        case saving
        case failed
    }

    let request: ClientModeRequest
    let page: PublicForm
    /// The questions, one per screen (the section headings name the parts).
    let steps: [PublicForm.Question]
    private(set) var stage: Stage
    var answers = ClientModeAnswers()
    var consentState = ClientModeConsentState()
    /// Why "Continue" stayed on this question; answering clears it.
    private(set) var problem: ClientModeProblem?
    /// Locked for idleness (F9h): the screen under it keeps what was done.
    private(set) var isLocked = false
    private(set) var saveState = SaveState.idle
    /// A photo or a file is being prepared (the pipeline takes a moment).
    private(set) var isPreparing = false
    /// A photo or file that could not be used says so once, under the request.
    private(set) var itemFailed = false
    /// The camera or the file picker is on screen: the client is busy, so idleness does not count.
    var isCapturing = false
    /// Face ID did not let her back: the screen says so and stays.
    private(set) var ownerCheckFailed = false
    /// She handed back with Face ID: the screen closes. `didSave` says whether something was filed.
    private(set) var hasEnded = false
    private(set) var didSave = false

    @ObservationIgnored private var lastActivity: Date
    @ObservationIgnored private var beforeSignature: Stage?
    @ObservationIgnored private let saver: any ClientModeSaving
    @ObservationIgnored private let confirmOwner: @MainActor () async -> Bool
    @ObservationIgnored private let now: @Sendable () -> Date
    @ObservationIgnored private let idleLimit: TimeInterval
    @ObservationIgnored private let locale: Locale

    init(
        request: ClientModeRequest,
        saver: any ClientModeSaving,
        confirmOwner: @escaping @MainActor () async -> Bool,
        locale: Locale = .current,
        idleLimit: TimeInterval = ClientModeRules.idleLimit,
        now: @escaping @Sendable () -> Date = { Date() }
    ) {
        self.request = request
        page = PublicForm(request.form)
        steps = ClientModeRules.steps(of: page)
        stage = request.isConsent ? .consent : .question(0)
        self.saver = saver
        self.confirmOwner = confirmOwner
        self.locale = locale
        self.idleLimit = idleLimit
        self.now = now
        lastActivity = now()
    }

    // MARK: - What the screens show

    var firstName: String { ClientModeRules.firstName(of: request.clientName) }

    var consent: FormConsentText? { request.form.consent }

    var question: PublicForm.Question? {
        guard case .question(let index) = stage, steps.indices.contains(index) else { return nil }
        return steps[index]
    }

    var questionIndex: Int {
        if case .question(let index) = stage { index } else { 0 }
    }

    var isFirstQuestion: Bool { questionIndex == 0 }

    var missing: [ClientModeMissing] {
        consent.map { ClientModeRules.missing(consentState, consent: $0) } ?? []
    }

    var canSign: Bool { missing.isEmpty && saveState != .saving }

    /// Whether the screen on now is the signature's own, the one that turns to landscape.
    var isSigning: Bool {
        if case .signature = stage { true } else { false }
    }

    // MARK: - Idle (F9h)

    /// Any touch, typing or scroll: the two minutes start again.
    func noteActivity() {
        lastActivity = now()
    }

    /// Asked every second while client mode is open. Nothing locks once it is filed, while a camera or picker is open,
    /// or while Face ID is on screen.
    func checkIdle() {
        guard !isLocked, !isCapturing, stage != .done, saveState != .saving else { return }
        if ClientModeRules.isIdle(lastActivity: lastActivity, now: now(), limit: idleLimit) {
            isLocked = true
        }
    }

    /// "Continue with Face ID": only she opens it again.
    func continueAfterLock() async {
        guard isLocked else { return }
        guard await confirmOwner() else {
            ownerCheckFailed = true
            return
        }
        ownerCheckFailed = false
        isLocked = false
        noteActivity()
    }

    /// "Start over": what was done is forgotten and the first screen shows again, for the client.
    func startOver() {
        answers = ClientModeAnswers()
        consentState = ClientModeConsentState()
        problem = nil
        stage = request.isConsent ? .consent : .question(0)
        isLocked = false
        ownerCheckFailed = false
        noteActivity()
    }

    // MARK: - Questions

    func write(_ text: String, for question: PublicForm.Question) {
        let limit = question.kind == .number ? FormPageRules.numberLimit : FormPageRules.textLimit(page)
        answers.texts[question.id] = FormPageRules.limited(text, to: limit)
        answered()
    }

    func pick(_ optionID: UUID, in question: PublicForm.Question) {
        answers.pick(optionID, in: question)
        answered()
    }

    func writeSignerName(_ name: String, for question: PublicForm.Question) {
        answers.signatures[question.id, default: ClientModeSignature()].name =
            String(name.prefix(FormSignatureAnswer.maxNameCharacters))
        answered()
    }

    /// The next question, or the end after the last one; stays and says why when the answer is missing.
    func goOn() {
        guard let question else { return }
        noteActivity()
        problem = ClientModeRules.problem(of: question, in: answers, locale: locale)
        guard problem == nil else { return }
        if questionIndex + 1 < steps.count {
            stage = .question(questionIndex + 1)
        } else {
            Task { await finishForm() }
        }
    }

    func goBack() {
        noteActivity()
        problem = nil
        if case .question(let index) = stage, index > 0 { stage = .question(index - 1) }
    }

    // MARK: - Photos and files (F9c, F9d)

    /// A photo the camera took for place `place` of a photo request (Redo takes it again).
    func takePhoto(_ source: Data, at place: Int, for question: PublicForm.Question) async {
        await prepare {
            let prepared = try await saver.preparePhoto(source)
            answers.photos[question.id, default: [:]][place] = prepared
        }
    }

    func removePhoto(at place: Int, for question: PublicForm.Question) {
        answers.photos[question.id]?[place] = nil
        answered()
    }

    /// A photo of a paper for a file request.
    func addPaperPhoto(_ source: Data, for question: PublicForm.Question) async {
        await prepare {
            let document = try await saver.preparePaperPhoto(source)
            addFile(document, for: question)
        }
    }

    /// A file she chose for a file request.
    func addFile(at url: URL, for question: PublicForm.Question) async {
        await prepare {
            let document = try await saver.prepareFile(at: url)
            addFile(document, for: question)
        }
    }

    func removeFile(at index: Int, for question: PublicForm.Question) {
        guard answers.files[question.id]?.indices.contains(index) == true else { return }
        answers.files[question.id]?.remove(at: index)
        answered()
    }

    // MARK: - Signature and selfie (F9e)

    func openSignature(_ target: ClientModeSignatureTarget) {
        noteActivity()
        if !isSigning { beforeSignature = stage }
        stage = .signature(target)
    }

    /// "Cancel" on the signature: back where it was opened, nothing changed.
    func cancelSignature() {
        noteActivity()
        stage = beforeSignature ?? (request.isConsent ? .consent : .question(0))
        beforeSignature = nil
    }

    /// "Done" on the signature: kept, then the selfie when the consent asks for one, else back.
    func finishSignature(_ drawing: Data) {
        noteActivity()
        guard case .signature(let target) = stage else { return }
        let back = beforeSignature
        beforeSignature = nil
        switch target {
        case .consent:
            consentState.drawing = drawing
            if let consent, ClientModeRules.goesToSelfie(consentState, consent: consent) {
                stage = .selfie
            } else {
                stage = .consent
            }
        case .question(let id):
            answers.signatures[id, default: ClientModeSignature()].drawing = drawing
            problem = nil
            stage = back ?? .question(0)
        }
    }

    /// The selfie's Redo, from the consent.
    func redoSelfie() {
        noteActivity()
        stage = .selfie
    }

    func takeSelfie(_ source: Data) async {
        await prepare {
            consentState.selfie = try await saver.prepareSelfie(source)
            stage = .consent
        }
    }

    func setAgrees(_ value: Bool) {
        consentState.agrees = value
        answered()
    }

    func setAllowsImageUse(_ value: Bool) {
        consentState.allowsImageUse = value
        answered()
    }

    func setName(_ name: String) {
        consentState.name = String(name.prefix(FormSignatureAnswer.maxNameCharacters))
        answered()
    }

    /// A page of her document, for the consent screen.
    func pageImage(sha256: String) async -> Data? {
        await saver.consentPage(sha256: sha256)
    }

    /// "Initial" under a page of her document (D227).
    func initial(page: Int) {
        consentState.initialled[page] = now()
        answered()
    }

    // MARK: - Filing

    /// "Sign": the consent goes into the client's record, signed now.
    func sign() async {
        guard canSign, let record = ClientModeFiling.consent(
            of: request.form, clientID: request.clientID, state: consentState, id: UUID(), now: now()
        ) else { return }
        await file { try await saver.save(record) }
    }

    /// After the last question: the answer, its photos and its files go into the client's record.
    func finishForm() async {
        guard saveState != .saving else { return }
        let filing = ClientModeFiling.form(
            request.form, clientID: request.clientID, answers: answers, locale: locale, now: now()
        )
        await file { try await saver.save(filing) }
    }

    /// "Try again" after a filing that failed.
    func retrySave() async {
        if request.isConsent { await sign() } else { await finishForm() }
    }

    // MARK: - Hand back (F9f)

    /// Face ID or the passcode, then her app again. Before the end nothing is kept (the screen asked first).
    func handBack() async {
        guard await confirmOwner() else {
            ownerCheckFailed = true
            return
        }
        ownerCheckFailed = false
        hasEnded = true
    }

    // MARK: - Private

    private func answered() {
        problem = nil
        noteActivity()
    }

    private func addFile(_ document: ConsentDocument, for question: PublicForm.Question) {
        let limit = FormRequestRules.clamped(question.file?.count ?? 1, to: FormRequestRules.fileCounts)
        guard answers.files[question.id, default: []].count < limit else { return }
        answers.files[question.id, default: []].append(document)
    }

    private func prepare(_ work: () async throws -> Void) async {
        isPreparing = true
        itemFailed = false
        defer {
            isPreparing = false
            answered()
        }
        do {
            try await work()
        } catch {
            itemFailed = true
        }
    }

    private func file(_ work: () async throws -> Void) async {
        saveState = .saving
        do {
            try await work()
            saveState = .idle
            didSave = true
            stage = .done
        } catch {
            saveState = .failed
        }
        noteActivity()
    }
}
