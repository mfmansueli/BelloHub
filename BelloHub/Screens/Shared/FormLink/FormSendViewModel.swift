//
//  FormSendViewModel.swift
//  BelloHub
//

import Foundation
import Observation

/// "Send form" (FORMS-B, D132): the client and the form, checked together, then the link and its honest states. Opened
/// from a client's record (the client is filled in), from a form's page (the form is) or on a link already made. The
/// client and the form stay chosen through every failure, so trying again is one tap.
@MainActor
@Observable
final class FormSendViewModel {
    private(set) var clientID: UUID?
    private(set) var phase = Phase.loading
    private(set) var client: Client?
    private(set) var choices: [FormSendChoice] = []
    private(set) var selectedID: String?
    /// The form she came with, or had chosen, is not offered any more: it is said and she chooses, never another one
    /// in its place.
    private(set) var unofferedID: String?
    /// Her own forms could not be read: said with Try again, never as if she had none.
    private(set) var formsFailed = false
    var isWorking = false
    /// What she is looking for among the forms.
    var query = ""
    var problem: Problem?
    /// What went wrong on a link's status, shown in place (never a client's name).
    var errorMessage: String?
    /// The link's address, asked of the server when the status shows (never stored).
    var address: FormLinkAddress?
    /// The link whose address was asked for and has not come yet.
    var addressAskedFor: UUID?
    /// The status shows a link that was already open: nothing new was made.
    private(set) var reusedOpenLink = false
    /// The form she just made from here: first in the list, with "New".
    var newFormID: UUID?
    /// Opened with the form already chosen: only that one shows until she asks for the others.
    var showsOnlySelected: Bool
    /// Her own form needs Pro to send (D121): the Pro sheet.
    var showsPro = false
    /// "Or create one now" (Pro): Blank or From a template, then the builder, which comes back with the new form
    /// chosen.
    var creating: FormSendCreateStart?
    /// The answer she opened from the status.
    var answer: FormLinkAnswer?
    /// "Link copied", for the toast and VoiceOver.
    var copiedAt: Date?
    /// A form to answer, or a consent to sign ("Ask for a signature", D188 G).
    let purpose: FormSendPurpose
    /// From the record (only "what") or from Forms ("Who is it for?", then her chat at once), D220.
    let context: FormSendContext
    /// Her chat opened with the link, or she shared it: the sheet closes, there is no "link ready" screen (D220).
    private(set) var hasSent = false
    /// The link just made, on its way to her chat: the list stays on screen until the chat opens (D220).
    var sendingLinkID: UUID?
    /// The client's visits still to come (D188, H2.2), soonest first.
    var visits: [Appointment] = []
    /// The visit the link goes to; nil for none. Starts on the next one.
    var visitID: UUID?
    /// From the record with nothing chosen: she ticks several and one message takes them all (F8a, D250).
    let isBatch: Bool
    /// What she ticked, by choice id (`FormSendBatchRules`).
    var ticked: Set<String> = []
    /// What started ticked: it shows alone until "Other" (`FormSendBatchRules.shown`), so a row she unticks stays.
    var startTicked: Set<String> = []
    /// "Other" opened the rest of the list.
    var showsEveryChoice = false
    /// What "Before you start" would ask for, which decides the first ticks; nil until read.
    var batchCare: BeforeVisitCare?
    /// She changed the ticks: a later read (another visit) never undoes them.
    var ticksChanged = false
    /// The links the last batch message carried, marked shared once her chat opened.
    var batchLinks: [FormLink] = []
    /// Reads what decides the first ticks: the client's health forms and consents, her forms and the service.
    let careReader: @MainActor (VaultService, UUID, UUID?) async -> BeforeVisitCare?

    /// The form she tapped that needs Pro: chosen for her when Pro comes back (12E).
    var wantedID: String?

    private let initialLinkID: UUID?
    let links: FormLinkService
    /// Opens the client's chat with the link, or the share sheet (D179); how it left is kept on the link.
    let sender: ClientSendViewModel
    let vault: VaultService
    private let forms: (any FormVersionProviding)?
    let clipboard: any ClipboardWriting
    private let professions: [ProfessionID]
    private let localization: AppLocalization
    /// Who the link's message is from, and the language her messages are in.
    let professionalName: String
    let messageLocalization: AppLocalization
    let now: @Sendable () -> Date
    private let clientReader: @MainActor (VaultService, UUID) async throws -> Client?
    let visitsReader: @MainActor (VaultService, UUID) async throws -> [Appointment]
    /// Her time zone: every time in the agenda is hers.
    let timeZoneID: String

    init(
        clientID: UUID?, linkID: UUID? = nil, formID: UUID? = nil, links: FormLinkService, vault: VaultService,
        forms: (any FormVersionProviding)?, profile: ProfessionalProfile? = nil,
        locale: Locale = InterfaceLocale.current, clipboard: any ClipboardWriting = SystemClipboard(),
        sender: ClientSendViewModel? = nil, now: @escaping @Sendable () -> Date = { Date() },
        purpose: FormSendPurpose = .forms, healthChosen: Bool = false,
        clientReader: @escaping @MainActor (VaultService, UUID) async throws -> Client? = { vault, id in
            guard let repository = vault.repository else { throw VaultRepositoryError.unavailable }
            return try await repository.client(id: id)
        },
        visitsReader: @escaping @MainActor (VaultService, UUID) async throws -> [Appointment] = { vault, id in
            guard let repository = vault.repository else { throw VaultRepositoryError.unavailable }
            return try await repository.appointments(for: id)
        },
        careReader: @escaping @MainActor (VaultService, UUID, UUID?) async -> BeforeVisitCare? = { vault, id, service in
            await FormSendViewModel.readCare(vault: vault, clientID: id, serviceID: service, now: Date())
        }
    ) {
        self.purpose = purpose
        context = FormSendContext.make(clientID: clientID, linkID: linkID)
        isBatch = FormSendBatchRules.isBatch(
            context: context, purpose: purpose, linkID: linkID, formID: formID, healthChosen: healthChosen
        )
        self.careReader = careReader
        self.visitsReader = visitsReader
        timeZoneID = profile?.timeZoneID ?? TimeZone.current.identifier
        self.clientID = clientID
        self.links = links
        self.vault = vault
        self.forms = forms
        professions = profile?.professions ?? []
        localization = AppLocalization(locale: locale)
        professionalName = profile?.displayName ?? ""
        messageLocalization = profile.flatMap { AppLocalization(rawValue: $0.appLocaleID) } ?? localization
        self.clipboard = clipboard
        self.now = now
        self.clientReader = clientReader
        initialLinkID = linkID
        selectedID = healthChosen ? FormSendChoice.healthID : formID?.uuidString
        showsOnlySelected = healthChosen || formID != nil
        // Without the app's services (a preview, a test) the share sheet is the only way.
        self.sender = sender ?? ClientSendViewModel(messages: nil, memory: nil, template: Self.messageTemplate)
        if let linkID { phase = .link(linkID) }
        self.sender.onSent = { [weak self] sent in self?.didSend(sent) }
    }
    // MARK: - Derived

    var selected: FormSendChoice? {
        choices.first { $0.id == selectedID }
    }

    /// Her plan lets her make new forms and send them (D121).
    var canCreateForms: Bool {
        forms?.currentAccess.canCreate ?? false
    }

    // MARK: - Loading

    func load() {
        Task { await loadAsync() }
    }

    func loadAsync() async {
        if phase == .failed { phase = initialLinkID.map(Phase.link) ?? .loading }
        guard vault.repository != nil else {
            phase = .failed
            return
        }
        if !links.hasLoaded { await links.load() }
        if clientID == nil, let initialLinkID { clientID = links.link(id: initialLinkID)?.clientID }
        await readForms()
        guard let clientID else {
            if phase == .loading { phase = .choosingClient }
            return
        }
        do {
            guard let loaded = try await clientReader(vault, clientID) else {
                phase = .missing
                return
            }
            client = loaded
        } catch {
            phase = .failed
            return
        }
        await finishLoading(of: clientID)
    }

    /// Her visits, the first ticks (F8a) and the status's address, once she is read.
    private func finishLoading(of clientID: UUID) async {
        await loadVisits(of: clientID)
        if isBatch { await loadTicks() }
        if phase == .loading { phase = .choosing }
        if case .link = phase { await loadAddressAsync() }
    }

    // MARK: - Choosing

    func select(_ choice: FormSendChoice) {
        guard !isWorking else { return }
        // A form that needs Pro explains itself at once instead of at the last button (12D).
        guard !choice.needsPro else {
            wantedID = choice.id
            showsPro = true
            return
        }
        wantedID = nil
        unofferedID = nil
        selectedID = choice.id
        problem = nil
    }

    func showAllForms() {
        guard !isWorking else { return }
        showsOnlySelected = false
    }

    /// Not while a link is being made: it is for the client on screen, and would come back shown for another.
    func changeClient() {
        guard !isWorking else { return }
        phase = .choosingClient
    }

    /// Back from the client list without choosing (only when there is a client to go back to).
    func keepClient() {
        guard client != nil else { return }
        phase = .choosing
    }

    /// The client she picked; the form stays chosen. One with this form's link already open shows that link.
    func pick(_ picked: Client) {
        guard !isWorking else { return }
        clientID = picked.id
        client = picked
        problem = nil
        phase = .choosing
        visits = []
        visitID = nil
        Task { await loadVisits(of: picked.id) }
        if let target = selected?.target, let open = links.openLink(for: picked.id, target: target) {
            // Sending again could send her the same message twice: the open link shows instead.
            show(open, reused: true)
            return
        }
        // From Forms the form is already chosen: picking her makes the link and opens her chat (F6-para).
        if context == .forms, selected != nil { createLink() }
    }

    // MARK: - Creating the link

    func createLink() {
        Task { await createLinkAsync() }
    }

    /// Makes the link and opens the client's chat with it, in one touch (D163, F4, D179); the share sheet when she has
    /// no number. A link that was already open is only shown: sending at once could send the client the same message
    /// twice.
    func createLinkAsync() async {
        guard !isWorking, let clientID, let choice = selected else { return }
        if choice.needsPro {
            showsPro = true
            return
        }
        isWorking = true
        defer { isWorking = false }
        let wasOpen = await links.hasOpenLink(for: clientID, target: choice.target)
        do {
            let made = try await links.create(for: clientID, target: choice.target, visit: chosenVisit)
            problem = nil
            // A new link with a chat to open goes there from the list. One already open is only shown; with no
            // number the share sheet is shown from the status, which stays on the link until she shares (D220).
            guard !wasOpen, case .chat = sender.main(for: recipient) else {
                show(made, reused: wasOpen)
                await loadAddressAsync()
                if !wasOpen, let message { await sender.sendAsync(message.text, to: recipient) }
                return
            }
            reusedOpenLink = false
            address = nil
            errorMessage = nil
            await openChat(with: made)
        } catch {
            if error == .needsPro { showsPro = true } else { problem = Self.problem(for: error) }
        }
    }

    /// The link left this iPhone: the sheet closes.
    func markSent() {
        hasSent = true
    }

    /// Shows the status of a link that was on its way to her chat and did not get there (no chat app opened, its
    /// address did not come, or the share was not kept), keeping its address and what went wrong.
    func reveal(_ link: FormLink) {
        sendingLinkID = nil
        phase = .link(link.id)
    }

    /// Back from a link to the list (to send another form).
    func chooseAnother() {
        phase = .choosing
        address = nil
        errorMessage = nil
        reusedOpenLink = false
        showsOnlySelected = false
    }

    // MARK: - Private

    private func show(_ link: FormLink, reused: Bool) {
        sendingLinkID = nil
        reusedOpenLink = reused
        address = nil
        errorMessage = nil
        phase = .link(link.id)
        if reused { loadAddress() }
    }

    private func readForms() async {
        do {
            try await forms?.load()
            formsFailed = false
        } catch {
            formsFailed = true
        }
        await reloadChoices(preferredID: selectedID)
    }

    func reloadChoices(preferredID: String?) async {
        let health = await links.currentHealthTemplate(professions: professions, localization: localization)
        choices = FormSendChoices.make(
            health: health, forms: forms?.forms ?? [],
            access: forms?.currentAccess ?? FormsAccess(hasPro: false), newFormID: newFormID,
            lastSent: FormSendChoices.lastSent(links.links), purpose: purpose, includesConsents: isBatch
        )
        let wanted = preferredID ?? unofferedID
        selectedID = FormSendChoices.preselected(in: choices, preferredID: wanted)?.id
        unofferedID = selectedID == nil ? wanted : nil
        if unofferedID != nil { showsOnlySelected = false }
    }
}
