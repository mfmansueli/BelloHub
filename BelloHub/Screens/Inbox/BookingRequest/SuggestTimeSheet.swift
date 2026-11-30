//
//  SuggestTimeSheet.swift
//  BelloHub
//

import SwiftUI

/// "Suggest another time" (2.10): she picks a day and time; the server declines the request and holds that time for
/// the client; then she sends the link with the system share sheet (WhatsApp is one tap there). Before the server
/// answered nothing changed; offline it says so.
struct SuggestTimeSheet: View {
    @Bindable var viewModel: BookingRequestViewModel
    let clientName: String
    let timeZone: TimeZone

    @Environment(\.dismiss) private var dismiss
    @Environment(\.locale) private var locale

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: Spacing.lg) {
                    Text("bookingRequest.suggest.message").font(Typography.body).foregroundStyle(Palette.ink2)
                    if viewModel.isSuggested { sent } else { picker }
                    if let message = viewModel.suggestionErrorMessage {
                        ErrorNotice(message: message).accessibilityIdentifier("bookingRequest.suggest.error")
                    }
                }
                .padding(Spacing.gutter)
            }
            .background(Palette.bg)
            .navigationTitle(Text("bookingRequest.suggest.title"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(role: .close) { dismiss() }
                        .accessibilityIdentifier("bookingRequest.suggest.closeButton")
                        .keyboardShortcut(.cancelAction)
                }
            }
            .safeAreaInset(edge: .bottom) {
                if !viewModel.isSuggested {
                    Button(action: viewModel.suggest) { Text("bookingRequest.suggest.send") }
                        .buttonStyle(.belloPrimary)
                        .buttonLoading(viewModel.isSuggesting)
                        .accessibilityIdentifier("bookingRequest.suggest.sendButton")
                        .padding(.horizontal, Spacing.gutter)
                        .padding(.vertical, Spacing.md)
                        .background(Palette.bg)
                }
            }
        }
    }

    private var picker: some View {
        DatePicker(
            selection: $viewModel.suggestedStart, in: Date()...,
            displayedComponents: [.date, .hourAndMinute]
        ) {
            Text("bookingRequest.suggest.when")
        }
        .datePickerStyle(.graphical)
        // Both, so the days of the grid and the time are read in the business zone, never the phone's.
        .environment(\.timeZone, timeZone)
        .environment(\.calendar, businessCalendar)
        .padding(Spacing.md)
        .belloCard(cornerRadius: Radius.tile)
        .accessibilityIdentifier("bookingRequest.suggest.picker")
    }

    private var businessCalendar: Calendar {
        var calendar = Calendar(identifier: .gregorian)
        calendar.locale = locale
        calendar.timeZone = timeZone
        return calendar
    }

    @ViewBuilder
    private var sent: some View {
        // D125: a confirmation with the share button under it, so a status line, not a card.
        StatusLine(
            title: Text("bookingRequest.suggest.held.title"), text: Text("bookingRequest.suggest.held.message"),
            icon: .check
        )
        .accessibilityIdentifier("bookingRequest.suggest.held")
        if let url = viewModel.suggestionURL {
            SuggestionShareButton(
                url: url, clientName: clientName, title: "bookingRequest.suggest.share",
                identifier: "bookingRequest.suggest.shareButton"
            )
        }
    }
}
