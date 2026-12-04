//
//  SendOneByOneViewModel.swift
//  BelloHub
//

import Foundation
import Observation

/// State and actions of "Send one by one" (D176): one message at a time, "1 of 5", its text written now from her quick
/// replies (she can edit it), and what she can do with it: open WhatsApp (or Messages), another way (SMS, call, copy),
/// later, or don't send. The app never sends by itself (D14): it opens the chat with the text ready and she presses
/// send there. Once the chat opened, the message is done for today and the next one is ready when she comes back.
@MainActor
@Observable
final class SendOneByOneViewModel {
    let items: [SendQueueItem]
    private(set) var index = 0
    /// The current message's words, as she will send them.
    var draft = ""
    var isEditing = false
    private(set) var isPreparing = false
    private(set) var isWorking = false
    /// Neither WhatsApp nor Messages opened: the share sheet shows this text.
    var shareText: String?
    private(set) var business: AgendaBusinessContext

    private let queue: SendQueueService
    private let messages: MessageService
    private let setup: BookingSetupService
    private let profile: ProfileService
    private let appointments: AppointmentService
    private let digest: AgendaDigestService
    private let links: ClientLinkService?
    private let phone: any PhoneLaunching
    private let clipboard: any ClipboardWriting
    private let toasts: ToastService?
    let now: @Sendable () -> Date

    init(
        items: [SendQueueItem], queue: SendQueueService, messages: MessageService, setup: BookingSetupService,
        profile: ProfileService, appointments: AppointmentService, digest: AgendaDigestService,
        links: ClientLinkService? = nil, phone: any PhoneLaunching = PhoneLauncher(),
        clipboard: any ClipboardWriting = SystemClipboard(), toasts: ToastService? = nil,
        now: @escaping @Sendable () -> Date = { Date() }
    ) {
        self.items = items
        self.queue = queue
        self.messages = messages
        self.setup = setup
        self.profile = profile
        self.appointments = appointments
        self.digest = digest
        self.links = links
        self.phone = phone
        self.clipboard = clipboard
        self.toasts = toasts
        self.now = now
        business = AgendaBusinessContext(profile: profile.profile)
    }

    // MARK: - Reading

    var current: SendQueueItem? { items.indices.contains(index) ? items[index] : nil }
    var isFinished: Bool { current == nil }
    var position: Int { index + 1 }

    /// The app the main button opens: the one she used with this client last, else her region's.
    var channel: MessagingChannel {
        SendQueueChannel.preferred(
            remembered: current.flatMap { queue.channel(for: $0.client.id) }, region: business.preferredChannel
        )
    }

    var canSend: Bool {
        !isWorking && !isPreparing && !draft.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    func laterOptions() -> [SendQueueLater] {
        SendQueueLater.options(now: now(), calendar: business.calendar)
    }

    // MARK: - Preparing

    /// Writes the current message: her quick replies, the client's own link for a visit (else her booking page).
    func prepare() async {
        guard let item = current else { return }
        isPreparing = true
        defer { isPreparing = false }
        business = AgendaBusinessContext(profile: profile.profile)
        try? await setup.loadQuickReplies(localization: business.localization)
        let context = await context(for: item)
        guard current?.id == item.id else { return }
        draft = SendQueueMessage.text(for: item, context: context)
        isEditing = false
    }

    // MARK: - Sending

    /// The main button: WhatsApp or Messages, whichever `channel` says, with the other as the fallback.
    func send() {
        Task { await sendAsync(preferred: channel) }
    }

    /// "Another way": Messages first.
    func sendBySMS() {
        Task { await sendAsync(preferred: .messages) }
    }

    func sendAsync(preferred: MessagingChannel) async {
        guard canSend, let item = current else { return }
        isWorking = true
        defer { isWorking = false }
        let outcome = await messages.send(
            text: draft, to: item.client.id, phoneE164: item.client.phoneE164, template: item.kind.logTemplate,
            preferred: preferred, now: now()
        )
        switch outcome {
        case .opened(let opened):
            await settle(item, channel: opened)
        case .needsShareSheet(let text):
            shareText = text
        }
    }

    /// The share sheet closed: the text went some other way (or not); she can say "I didn't send it" later.
    func shareFinished() {
        guard shareText != nil, let item = current else { return }
        shareText = nil
        Task { await settle(item, channel: .share) }
    }

    func call() {
        guard let number = current?.client.phoneE164 else { return }
        Task { _ = await phone.call(number) }
    }

    func copy() {
        clipboard.write(draft)
        toasts?.show(String(interface: LocalizedStringResource("sendQueue.toast.copied", defaultValue: "Text copied")))
    }

    // MARK: - Deciding

    func later(_ option: SendQueueLater) {
        guard let item = current, let until = option.until(now: now(), calendar: business.calendar) else { return }
        let before = queue.decisions
        queue.snooze(item.occurrences, until: until)
        toasts?.show(
            String(interface: LocalizedStringResource("sendQueue.toast.later", defaultValue: "Moved to later")),
            action: undo(item, before: before)
        )
        advance()
    }

    /// "Don't send": it leaves the queue (Undo brings it back).
    func dontSend() {
        guard let item = current else { return }
        let before = queue.decisions
        queue.dismiss(item.occurrences)
        toasts?.show(
            String(interface: LocalizedStringResource(
                "sendQueue.toast.dismissed", defaultValue: "Not sending this one"
            )),
            action: undo(item, before: before)
        )
        advance()
    }

    /// "Don't send this to her again": this kind never comes back for this client.
    func neverAgain() {
        guard let item = current else { return }
        queue.neverSend(item.kind, to: item.client.id)
        queue.dismiss(item.occurrences)
        toasts?.show(String(interface: LocalizedStringResource(
            "sendQueue.toast.neverAgain", defaultValue: "You won't see this message for this client again"
        )))
        advance()
    }

    // MARK: - Private

    /// The chat opened: done for today, the channel remembered, a reminder marked on its visit (Home and the visit
    /// say so too), and the next one.
    private func settle(_ item: SendQueueItem, channel: MessageChannel) async {
        queue.markOpened(item.occurrences, clientID: item.client.id, channel: channel)
        if item.kind == .reminder, let visitID = item.appointmentID {
            _ = try? await appointments.markReminderSent(id: visitID, now: now())
        }
        advance()
    }

    private func advance() {
        index += 1
        draft = ""
        isEditing = false
        guard current != nil else { return }
        Task { await prepare() }
    }

    private func undo(_ item: SendQueueItem, before: [String: SendQueueDecision]) -> ToastAction {
        let queue = queue
        return ToastAction(.undo) { queue.restore(item.occurrences, to: before) }
    }

    private func context(for item: SendQueueItem) async -> SendQueueMessage.Context {
        let visit = item.appointmentID.flatMap { id in digest.appointments.first { $0.id == id } }
        let history = digest.appointments.filter { $0.clientID == item.client.id }
        var context = SendQueueMessage.Context(
            replies: setup.quickReplies, link: setup.messageLink?.messageText, location: setup.setup.location,
            business: businessName, lastServiceName: ClientMessageComposer.lastServiceName(in: history),
            localization: business.localization, formatters: business.messageFormatters, now: now()
        )
        if let visit {
            context.aftercare = visit.serviceID.flatMap { id in digest.services.first { $0.id == id } }?
                .aftercareTemplate
            if let links {
                let choice = await links.choice(for: visit, bookingPage: setup.messageLink)
                // The kind's own reply key: aftercare and check-in go straight to the check-in page after the visit.
                context.link = ClientLinkPlan.messageLink(
                    choice, builtInKey: item.kind.logTemplate, endsAt: visit.endsAt, now: now()
                ) ?? context.link
                context.hasCheckInLink = ClientLinkPlan.linksToCheckIn(choice, endsAt: visit.endsAt, now: now())
            }
        }
        return context
    }

    private var businessName: String? {
        guard let current = profile.profile else { return nil }
        let name = current.businessName.trimmingCharacters(in: .whitespacesAndNewlines)
        if !name.isEmpty { return name }
        let display = current.displayName.trimmingCharacters(in: .whitespacesAndNewlines)
        return display.isEmpty ? nil : display
    }
}
