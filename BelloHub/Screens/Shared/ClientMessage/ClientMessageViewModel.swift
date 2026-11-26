//
//  ClientMessageViewModel.swift
//  BelloHub
//

import Foundation
import Observation

/// State and actions of the client message sheet (follow-up, win back, birthday): the client, the text ready for her to
/// read and edit, and the button that opens the chat. The app never sends by itself (D14): it opens WhatsApp (or
/// Messages, or the share sheet) with the text, and she presses send.
@MainActor
@Observable
final class ClientMessageViewModel {
    let request: ClientMessageRequest
    private(set) var client: Client?
    private(set) var business: AgendaBusinessContext
    /// The message as she will send it. Filled once from the wording; what she types replaces it.
    var draft = ""
    private(set) var isLoading = true
    private(set) var isMissing = false
    private(set) var errorMessage: String?
    private(set) var isWorking = false
    /// How the last "Open" ended; nil before she presses it.
    private(set) var outcome: MessageService.Outcome?
    /// "Send health form" and the server could not give the client's own link (no visit from the booking page,
    /// offline): the sheet says so instead of sending her booking page (D62-6).
    private(set) var hasNoFormLink = false
    /// "Message" from the record (CLI-21): her quick replies that need no visit, to start from one.
    private(set) var replies: [QuickReply] = []
    private(set) var selectedReplyID: UUID?
    /// What fills a reply's words for this client: her name, last service, booking link, address, business.
    private var values = QuickReplyValues()

    private let appointments: AppointmentService
    private let vault: VaultService
    private let profile: ProfileService
    private let setup: BookingSetupService
    private let messages: MessageService
    private let links: ClientLinkService?
    private let now: @Sendable () -> Date

    init(
        request: ClientMessageRequest, appointments: AppointmentService, vault: VaultService, profile: ProfileService,
        setup: BookingSetupService, messages: MessageService, links: ClientLinkService? = nil,
        now: @escaping @Sendable () -> Date = { Date() }
    ) {
        self.links = links
        self.request = request
        self.appointments = appointments
        self.vault = vault
        self.profile = profile
        self.setup = setup
        self.messages = messages
        self.now = now
        business = AgendaBusinessContext(profile: profile.profile)
    }

    // MARK: - Derived

    /// The client has a number WhatsApp or Messages can open. Without one only the share sheet is left.
    var hasNumber: Bool {
        MessageLinks.digits(ofE164: client?.phoneE164) != nil
    }

    var canOpen: Bool {
        !isWorking && !draft.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    // MARK: - Actions

    func load() {
        Task { await loadAsync() }
    }

    func loadAsync() async {
        business = AgendaBusinessContext(profile: profile.profile)
        guard let repository = vault.repository else {
            errorMessage = String(interface: LocalizedStringResource("messageClient.error.load"))
            isLoading = false
            return
        }
        do {
            guard let loaded = try await repository.client(id: request.clientID) else {
                isMissing = true
                isLoading = false
                return
            }
            try await setup.loadQuickReplies(localization: business.localization)
            if !setup.hasLoaded { try? await setup.load(timeZoneID: business.timeZone.identifier) }
            let history = (try? await appointments.appointments(for: loaded.id)) ?? []
            var link = setup.setup.slug.map { BookingLink(slug: $0).messageText }
            if case .healthForm(let appointmentID) = request.kind {
                link = await formLink(appointmentID: appointmentID, history: history)
                hasNoFormLink = link == nil
            }
            client = loaded
            if case .general = request.kind {
                replies = ClientMessageComposer.repliesWithoutVisit(setup.quickReplies)
                values = ClientMessageComposer.values(
                    for: request.kind, client: loaded,
                    lastServiceName: ClientMessageComposer.lastServiceName(in: history),
                    link: link, location: setup.setup.location
                )
                values.business = businessName
            }
            if draft.isEmpty, !hasNoFormLink { draft = text(for: loaded, history: history, link: link) }
            errorMessage = nil
            isLoading = false
        } catch {
            isLoading = false
            errorMessage = String(interface: LocalizedStringResource("messageClient.error.load"))
        }
    }

    /// She picked a quick reply: the text becomes that reply, filled in for this client; she can still edit it.
    func select(_ reply: QuickReply) {
        selectedReplyID = reply.id
        draft = ClientMessageComposer.text(
            of: reply, values: values, localization: business.localization, formatters: business.messageFormatters
        )
    }

    func open() {
        Task { await openAsync() }
    }

    func openAsync() async {
        guard canOpen, let client else { return }
        isWorking = true
        defer { isWorking = false }
        outcome = await messages.send(
            text: draft, to: client.id, phoneE164: client.phoneE164, template: request.logTemplate,
            preferred: business.preferredChannel, now: now()
        )
    }

    // MARK: - Private

    private var businessName: String? {
        guard let current = profile.profile else { return nil }
        let name = current.businessName.trimmingCharacters(in: .whitespacesAndNewlines)
        if !name.isEmpty { return name }
        let display = current.displayName.trimmingCharacters(in: .whitespacesAndNewlines)
        return display.isEmpty ? nil : display
    }

    /// The client's own link on the health form: from the visit she sent it from, else the client's next visit from
    /// the booking page. Nil when the server can make none.
    private func formLink(appointmentID: UUID?, history: [Appointment]) async -> String? {
        guard let links else { return nil }
        if let appointmentID, let visit = history.first(where: { $0.id == appointmentID }),
           let link = await links.formLink(for: visit) {
            return link
        }
        return await links.formLink(forVisits: history)
    }

    private func text(for client: Client, history: [Appointment], link: String?) -> String {
        let comeBack = setup.quickReplies.first { $0.builtInKey == BuiltInQuickReply.comeBack.rawValue }
        let values = ClientMessageComposer.values(
            for: request.kind, client: client, lastServiceName: ClientMessageComposer.lastServiceName(in: history),
            link: link, location: setup.setup.location
        )
        return ClientMessageComposer.text(
            for: request.kind, comeBack: comeBack, values: values, localization: business.localization,
            formatters: business.messageFormatters
        )
    }
}
