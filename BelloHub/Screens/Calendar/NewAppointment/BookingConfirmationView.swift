//
//  BookingConfirmationView.swift
//  BelloHub
//

import SwiftUI

/// What follows Book in New appointment (CV-NA5): the visit in one line, then the live result, the message the client
/// gets in her chat's bubble (MR-R10), which "Edit text" changes for this time only. "Send on WhatsApp" opens this
/// client's chat with the text ready (D220, SMS when there is no WhatsApp); she always reads it before it leaves (D14).
/// A client with no number to open gets the share sheet instead.
struct BookingConfirmationView: View {
    let client: Client
    let serviceName: String
    let startsAt: Date
    let endsAt: Date
    let messageText: String
    let formatters: Formatters

    /// Opens the chat with the text she approved.
    let onSend: (String) -> Void
    let onDone: () -> Void

    /// How the last send ended; nil before she taps.
    var outcome: MessageService.Outcome?
    /// W07: the booking page does not hold this visit yet (waiting to go out, or refused).
    var pageRegistration: NewAppointmentViewModel.PageRegistration?

    /// Her words for this time only; nil keeps the message as written.
    @State private var editedText: String?
    @Environment(\.locale) private var locale

    private let title = LocalizedStringResource("newAppointment.booked.title", defaultValue: "Booked")

    private var text: String { editedText ?? messageText }

    /// A number no link can open offers no dead button; Share stays.
    private var canMessage: Bool { MessageLinks.digits(ofE164: client.phoneE164) != nil }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Spacing.md) {
                header
                pageRegistrationNotice
                message
                outcomeView
            }
            .padding(.horizontal, Spacing.gutter)
            .padding(.bottom, Spacing.lg)
        }
        .safeAreaInset(edge: .bottom, spacing: 0) { bottomBar }
    }

    // MARK: - Parts

    private var header: some View {
        VStack(spacing: Spacing.sm) {
            SuccessSeal(size: 56).padding(.top, Spacing.lg).announcesScreen(title)
            Text(title)
                .font(Typography.title).foregroundStyle(Palette.ink)
                .accessibilityAddTraits(.isHeader)
                .accessibilityIdentifier("newAppointment.booked.title")
            // The range stays whole on the line (FD-74); VoiceOver reads it as before.
            Text(spoken: Formatters.unbroken(summary), locale: locale)
                .font(Typography.body).foregroundStyle(Palette.ink2)
                .multilineTextAlignment(.center)
                .accessibilityIdentifier("newAppointment.booked.schedule")
        }
        .frame(maxWidth: .infinity)
    }

    /// "Ana Costa · Thu, 10 Dec · 14:00–15:00".
    private var summary: String {
        [BidiIsolate.wrap(client.name), formatters.weekdayDayMonth(startsAt),
         formatters.timeSpan(from: startsAt, to: endsAt)].joined(separator: " · ")
    }

    private var message: some View {
        VStack(alignment: .leading, spacing: Spacing.sm) {
            Text(spoken: LocalizedStringResource(
                "newAppointment.message.leadIn", defaultValue: "\(BidiIsolate.wrap(firstName)) gets:"
            ), locale: locale)
            .font(Typography.metaStrong).foregroundStyle(Palette.ink2)
            if editedText != nil {
                BelloNoteField(
                    title: Text("newAppointment.message.editText"),
                    text: Binding(get: { text }, set: { editedText = $0 }), showsTitle: false,
                    identifier: "newAppointment.booked.messageField"
                )
            } else {
                MessageBubble {
                    Text(verbatim: text)
                        .font(Typography.callout)
                        .fixedSize(horizontal: false, vertical: true)
                        .accessibilityIdentifier("newAppointment.booked.messagePreview")
                }
                // The pencil says the bubble's words change here (CV-NA5, FD-34).
                Button { editedText = messageText } label: {
                    Label { Text("newAppointment.message.editText") } icon: { Image(icon: .pencil) }
                }
                    .buttonStyle(.belloLink)
                    .accessibilityIdentifier("newAppointment.booked.editTextButton")
            }
        }
    }

    private var firstName: String {
        client.name.split(separator: " ").first.map(String.init) ?? client.name
    }

    /// "Booked" is true on her calendar; the line says when the booking page does not have it yet. D125:
    /// waiting resolves by itself (a clock line, level 1); a refusal is a line in the failure tone, since this screen
    /// has no retry of its own (the appointment has it).
    @ViewBuilder
    private var pageRegistrationNotice: some View {
        switch pageRegistration {
        case .waiting?:
            StatusLine(text: Text("newAppointment.booked.pageWaiting"), icon: .clock)
                .accessibilityIdentifier("newAppointment.booked.pageWaiting")
        case .failed?:
            StatusLine(text: Text("newAppointment.booked.pageFailed"), icon: .alert, tone: .attention)
                .accessibilityIdentifier("newAppointment.booked.pageFailed")
        case nil:
            EmptyView()
        }
    }

    @ViewBuilder
    private var outcomeView: some View {
        switch outcome {
        case .opened(let channel)?:
            HStack(spacing: Spacing.sm) {
                InlineCheck()
                Text(channel == .whatsapp ? "appointment.opened.whatsapp" : "appointment.opened.sms")
                    .font(Typography.meta).foregroundStyle(Palette.sageText)
            }
            .accessibilityElement(children: .combine)
            .accessibilityIdentifier("newAppointment.booked.opened")
        case .needsShareSheet(let text)?:
            ShareFallbackCard(text: text, identifier: "newAppointment.booked.shareFallback")
        case nil:
            EmptyView()
        }
    }

    // MARK: - Bottom bar

    /// The task's one button (CV-R1): send, or share when no chat can open; "Not now", a plain link under it (CV-NA5,
    /// FD-34), closes without sending.
    private var bottomBar: some View {
        FloatingDock {
            VStack(spacing: Spacing.sm) {
                if canMessage {
                    // The chat glyph every send to one client carries (`ClientSendLabel`, CV-NA5).
                    Button { onSend(text) } label: {
                        Label { Text("newAppointment.message.sendWhatsApp") } icon: { Image(icon: .chat) }
                    }
                        .buttonStyle(.belloPrimary)
                        .accessibilityIdentifier("newAppointment.booked.whatsAppButton")
                } else {
                    ShareLink(item: text) {
                        Label { Text("appointment.share.button") } icon: { Image(icon: .share) }
                    }
                    .buttonStyle(.belloPrimary)
                    .accessibilityIdentifier("newAppointment.booked.shareButton")
                }
                Button(action: onDone) { Text("newAppointment.message.notNow") }
                    .buttonStyle(.belloLink)
                    .accessibilityIdentifier("newAppointment.booked.doneButton")
            }
        }
    }
}
