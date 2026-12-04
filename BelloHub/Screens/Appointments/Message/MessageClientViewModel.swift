//
//  MessageClientViewModel.swift
//  BelloHub
//

import Foundation
import Observation

/// State and actions of the message sheet (3.6): her quick replies, the one she picked filled in for this visit, and
/// the button that opens the chat. The app never sends by itself (D14): it opens WhatsApp (or Messages, or the share
/// sheet) with the text ready, and she presses send.
///
/// `{link}` is the client's own link to change or cancel when the visit came from her booking page (`ClientLinkService`
/// asks the server when the sheet opens, and again on Open if that failed), otherwise her booking page; `linkChoice`
/// says which, for the quiet line under the preview.
@MainActor
@Observable
final class MessageClientViewModel {
    let appointmentID: UUID
    /// The reply to pick first ("Send aftercare" after the visit); nil lets the visit choose.
    let suggested: BuiltInQuickReply?
    private(set) var visit: VisitContext?
    private(set) var business: AgendaBusinessContext
    private(set) var replies: [QuickReply] = []
    private(set) var selectedID: UUID?
    private(set) var isLoading = true
    private(set) var isMissing = false
    private(set) var errorMessage: String?
    private(set) var isWorking = false
    /// How the last "Open" ended; nil before she presses it.
    private(set) var outcome: MessageService.Outcome?
    /// The link `{link}` carries and why; nil until it is prepared.
    private(set) var linkChoice: ClientLinkChoice?
    /// The server is preparing the client's own link: Open waits for it.
    private(set) var isPreparingLink = false
    /// The standard aftercare text of the visit's service, for `{aftercare}`; nil when it has none.
    private(set) var serviceAftercare: String?
    /// D177: the client already has a photo, so her link tells the page not to ask for one.
    private var clientHasPhoto = false

    private let appointments: AppointmentService
    private let vault: VaultService
    private let profile: ProfileService
    private let setup: BookingSetupService
    private let messages: MessageService
    private let links: ClientLinkService
    private let toasts: ToastService
    private let now: @Sendable () -> Date

    init(
        appointmentID: UUID, suggested: BuiltInQuickReply? = nil, appointments: AppointmentService,
        vault: VaultService, profile: ProfileService, setup: BookingSetupService, messages: MessageService,
        links: ClientLinkService, toasts: ToastService = ToastService(),
        now: @escaping @Sendable () -> Date = { Date() }
    ) {
        self.appointmentID = appointmentID
        self.suggested = suggested
        self.appointments = appointments
        self.vault = vault
        self.profile = profile
        self.setup = setup
        self.messages = messages
        self.links = links
        self.toasts = toasts
        self.now = now
        business = AgendaBusinessContext(profile: profile.profile)
    }

    // MARK: - Derived

    var selectedReply: QuickReply? {
        replies.first { $0.id == selectedID }
    }

    /// The client has a number WhatsApp or Messages can open. Without one only the share sheet is left.
    var hasNumber: Bool {
        MessageLinks.digits(ofE164: visit?.client.phoneE164) != nil
    }

    /// The selected message has a link in it, so the sheet says which one.
    var showsLinkLine: Bool {
        selectedReply?.text.contains(QuickReplyVariable.link.token) == true
    }

    /// The text as it will open, filled in for this visit. Until the client's own link is ready it shows her booking
    /// page; Open waits for the link.
    var text: String? {
        guard let visit, let selected = selectedReply else { return nil }
        let opensCheckIn = linkChoice.map {
            ClientLinkPlan.linksToCheckIn($0, endsAt: visit.appointment.endsAt, now: now())
        } ?? false
        let reply = AppointmentMessageComposer.template(of: selected, hasCheckInLink: opensCheckIn)
        let link = ClientPhotoLink.marked(linkChoice.flatMap {
            ClientLinkPlan.messageLink($0, builtInKey: reply.builtInKey, endsAt: visit.appointment.endsAt, now: now())
        } ?? bookingPage?.messageText, clientHasPhoto: clientHasPhoto)
        var values = AppointmentMessageComposer.values(
            client: visit.client, appointment: visit.appointment, link: link, location: setup.setup.location,
            businessName: effectiveBusinessName
        )
        values.aftercare = AppointmentMessageComposer.aftercare(service: serviceAftercare)
        return AppointmentMessageComposer.text(
            for: .quickReply(reply), values: values,
            localization: business.localization, formatters: business.messageFormatters
        )
    }

    /// JOURNEY-13: the Aftercare reply is chosen before the booked end, so the client's own link cannot open the
    /// check-in yet and the message goes without that line: the sheet says when the link can go. Nil otherwise.
    var checkInLinkFrom: Date? {
        guard selectedReply?.builtIn == .aftercare, let visit, let choice = linkChoice, choice.source == .manageLink,
              choice.link != nil, visit.appointment.endsAt > now() else { return nil }
        return visit.appointment.endsAt
    }

    /// The Aftercare reply is chosen and the service has no aftercare text of hers: the sheet tells her (for her eyes
    /// only) that the message carries no care tips, and where to add them.
    var lacksServiceAftercare: Bool {
        selectedReply?.builtIn == .aftercare && AppointmentMessageComposer.aftercare(service: serviceAftercare) == nil
    }

    private var effectiveBusinessName: String? {
        guard let currentProfile = profile.profile else { return nil }
        let name = currentProfile.businessName.trimmingCharacters(in: .whitespacesAndNewlines)
        if !name.isEmpty { return name }
        let display = currentProfile.displayName.trimmingCharacters(in: .whitespacesAndNewlines)
        return display.isEmpty ? nil : display
    }

    private var bookingPage: BookingLink? {
        setup.messageLink
    }

    /// D116: "Ask for the address" for a home visit still ahead (`AddressRequestReply`); nil otherwise.
    private var addressRequest: QuickReply? {
        visit.flatMap { AddressRequestReply.reply(for: $0.appointment, in: business.localization, now: now()) }
    }

    /// Her replies, after the visit's own "Ask for the address" when there is one.
    private var offeredReplies: [QuickReply] {
        (addressRequest.map { [$0] } ?? []) + setup.quickReplies
    }

    // MARK: - Actions

    func load() {
        Task { await loadAsync() }
    }

    func loadAsync() async {
        business = AgendaBusinessContext(profile: profile.profile)
        do {
            guard let loaded = try await VisitReader(appointments: appointments, vault: vault).visit(id: appointmentID)
            else {
                isMissing = true
                isLoading = false
                return
            }
            try await setup.loadQuickReplies(localization: business.localization)
            if !setup.hasLoaded { try? await setup.load(timeZoneID: business.timeZone.identifier) }
            visit = loaded
            clientHasPhoto = await vault.repository?.hasAvatarPhoto(ownerID: loaded.client.id) ?? false
            replies = offeredReplies
            serviceAftercare = await aftercareText(of: loaded.appointment)
            if selectedID == nil || selectedReply == nil {
                // D116: before a home visit, asking for the address comes first.
                let picked = suggested.flatMap { builtIn in replies.first { $0.builtIn == builtIn } }
                    ?? addressRequest
                    ?? MessageSuggestion.reply(for: loaded.appointment, among: replies, now: now())
                selectedID = picked?.id
            }
            errorMessage = nil
            isLoading = false
            await prepareLink(for: loaded.appointment)
        } catch {
            isLoading = false
            errorMessage = String(interface: LocalizedStringResource("messageClient.error.load"))
        }
    }

    func select(_ reply: QuickReply) {
        selectedID = reply.id
        outcome = nil
    }

    /// The Quick replies editor opened from the list closed: her replies are read again, and the one she just saved
    /// (not among `before`) is chosen. Nothing changes when she closed it without saving; a reply she deleted in it
    /// leaves the choice.
    func adoptNewReply(since before: Set<UUID>) {
        replies = offeredReplies
        if let added = QuickReplyChoice.newReply(in: replies, before: before) {
            select(added)
        } else if let selectedID, selectedReply == nil {
            replyDeleted(selectedID)
        }
    }

    /// One of her replies was deleted from the list (owner, 2026-11-28): it leaves the list and, if it was the one
    /// chosen, the choice, so Open waits for another.
    func replyDeleted(_ id: UUID) {
        replies = offeredReplies.filter { $0.id != id }
        if selectedID == id {
            selectedID = nil
            outcome = nil
        }
    }

    func open() {
        Task { await openAsync() }
    }

    func openAsync() async {
        guard !isWorking, !isPreparingLink, let visit, let reply = selectedReply else { return }
        isWorking = true
        defer { isWorking = false }
        // The sheet opened offline or the server did not answer: one more try now that she is sending.
        if showsLinkLine, linkChoice?.canRetry == true { await prepareLink(for: visit.appointment) }
        guard let text else {
            // W32: the message could not be written (the reply or the visit went): it used to do nothing.
            toasts.show(AgendaToast.chatFailed, kind: .problem)
            return
        }
        outcome = await messages.send(
            text: text, to: visit.client.id, phoneE164: visit.client.phoneE164,
            template: AppointmentMessageKind.quickReply(reply).logTemplate, preferred: business.preferredChannel,
            now: now()
        )
        // W32: the screen says the chat is open in place; VoiceOver hears it.
        if case .opened? = outcome { toasts.announce(AgendaToast.chatOpened, haptic: true) }
        // The reminder (the "Confirm appointment" message) was opened: "Reminders ready" now shows it as opened (D31).
        if case .opened? = outcome, reply.builtInKey == BuiltInQuickReply.confirm.rawValue,
           visit.appointment.status.holdsTime {
            _ = try? await appointments.markReminderSent(id: visit.appointment.id, now: now())
        }
    }

    /// Asks for the client's own link (or settles on her booking page) for this visit.
    func prepareLink(for appointment: Appointment) async {
        guard !isPreparingLink else { return }
        isPreparingLink = true
        defer { isPreparingLink = false }
        linkChoice = await links.choice(for: appointment, bookingPage: bookingPage)
    }

    /// A service list that cannot be read only costs the service's own words: the message then has no care tips.
    private func aftercareText(of appointment: Appointment) async -> String? {
        guard let serviceID = appointment.serviceID, let repository = vault.repository else { return nil }
        return (try? await repository.services())?.first { $0.id == serviceID }?.aftercareTemplate
    }

    func dismissShare() {
        if case .needsShareSheet = outcome { outcome = nil }
    }
}
