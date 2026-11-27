//
//  ClientEditBookingSection.swift
//  BelloHub
//

import SwiftUI

/// "Online booking" and "Reminders and follow-ups" on the edit screen: whether the client can book through the link and
/// whether the app may remind her. Stopping online booking takes a private reason (sealed in the vault) and never
/// touches her existing appointments. The words are neutral: no "she", so they read right for every client term.
struct ClientEditBookingSection: View {
    @Bindable var viewModel: ClientFormViewModel
    /// The professional's first name, who the booking page tells the client to message.
    let professionalName: String
    @Environment(\.locale) private var locale
    @Environment(BookingSyncService.self) private var inbox: BookingSyncService?
    @Environment(ToastService.self) private var toasts: ToastService?

    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.sm) {
            Text("clientEdit.booking.title")
                .font(Typography.metaStrong)
                .foregroundStyle(Palette.ink2)
                .accessibilityAddTraits(.isHeader)
            ListCard(dividerInset: Spacing.md) {
                ToggleRow(
                    title: text(LocalizedStringResource(
                        "clientEdit.stop.title", defaultValue: "Stop online booking for \(clientName)"
                    )),
                    subtitle: text(LocalizedStringResource("clientEdit.stop.subtitle")),
                    isOn: $viewModel.draft.onlineBookingStopped, identifier: "clientEdit.stopBookingToggle"
                )
            }
            if viewModel.draft.onlineBookingStopped {
                BelloTextField(
                    title: "clientEdit.stop.reason", text: $viewModel.draft.stopReason,
                    prompt: "clientEdit.stop.reasonPrompt", isSensitive: true, identifier: "clientEdit.stopReasonField"
                )
                .padding(.top, Spacing.sm)
                Text(text(LocalizedStringResource(
                    "clientEdit.stop.hint",
                    defaultValue: """
                    On your booking page the message reads: Please message \(BidiIsolate.wrap(professionalName)) \
                    to book. Existing appointments are not touched.
                    """
                )))
                    .font(Typography.footnote)
                    .foregroundStyle(Palette.ink2)
            }
            if let state = onlineBookingState {
                OnlineBookingStatusNote(state: state, onRetry: retryOnlineBooking)
                    .accessibilityElement(children: .contain)
                    .accessibilityIdentifier("clientEdit.onlineBookingStatus")
            }
            ListCard(dividerInset: Spacing.md) {
                ToggleRow(
                    title: text(LocalizedStringResource("clientEdit.reminders.title")),
                    subtitle: text(LocalizedStringResource("clientEdit.reminders.subtitle")),
                    isOn: $viewModel.draft.remindersEnabled, identifier: "clientEdit.remindersToggle"
                )
            }
            .padding(.top, Spacing.md)
        }
    }

    /// The booking page's side of the switch: for the saved client (waiting or failed), or that a client with no
    /// phone cannot be stopped there. Nil when there is nothing to say or no booking server.
    private var onlineBookingState: OnlineBookingSendState? {
        guard let inbox else { return nil }
        let saved = viewModel.original.map { inbox.onlineBookingState(phone: $0.phoneE164) }
        return OnlineBookingSendState.shownOnEdit(
            draftStopped: viewModel.draft.onlineBookingStopped, draftPhone: viewModel.draft.phone, saved: saved
        )
    }

    /// The booking page knows clients by phone: with none saved, Try again has nothing to send, and says so (C11).
    private func retryOnlineBooking() {
        guard let inbox, let saved = viewModel.original else { return }
        guard let phone = saved.phoneE164 else {
            toasts?.show(.needsPhone)
            return
        }
        inbox.setOnlineBookingStopped(phone: phone, stopped: saved.onlineBookingStopped)
    }

    private var clientName: String {
        BidiIsolate.wrap(viewModel.firstName)
    }

    private func text(_ resource: LocalizedStringResource) -> String {
        String(localized: resource.localized(in: locale))
    }
}
