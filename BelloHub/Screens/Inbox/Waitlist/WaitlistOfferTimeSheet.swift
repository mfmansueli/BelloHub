//
//  WaitlistOfferTimeSheet.swift
//  BelloHub
//

import SwiftUI

/// HOME-08: no cancelled time fits a person's days, so she offers a time of her choice for the service they asked
/// for. The server holds it only when it is free by her own rules; otherwise the sheet says so and stays open.
struct WaitlistOfferTimeSheet: View {
    @Bindable var viewModel: WaitlistViewModel
    let entry: WaitlistRequest

    @Environment(\.dismiss) private var dismiss
    @Environment(\.locale) private var locale

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: Spacing.lg) {
                    Text(message).font(Typography.body).foregroundStyle(Palette.ink2)
                    picker
                    if let error = viewModel.errorMessage {
                        ErrorNotice(message: error).accessibilityIdentifier("waitlist.chooseTime.error")
                    }
                }
                .padding(Spacing.gutter)
            }
            .background(Palette.bg)
            .navigationTitle(Text("waitlist.chooseTime.title"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button { dismiss() } label: { Text("common.close") }
                        .accessibilityIdentifier("waitlist.chooseTime.closeButton")
                        .keyboardShortcut(.cancelAction)
                }
            }
            .safeAreaInset(edge: .bottom) {
                Button(action: viewModel.offerChosenTime) { Text("waitlist.offer") }
                    .buttonStyle(.belloPrimary)
                    .disabled(viewModel.offering.contains(entry.id))
                    .accessibilityIdentifier("waitlist.chooseTime.offerButton")
                    .padding(.horizontal, Spacing.gutter)
                    .padding(.vertical, Spacing.md)
                    .background(Palette.bg)
            }
        }
        // The offer's toast waits for this sheet to close (showOnReturn), so it lands on 2.9.
        .toastHost(inPresentation: true)
    }

    /// "For Paula, Glow Facial. The time is held for them for 3 hours once you offer it."
    private var message: LocalizedStringResource {
        let first = entry.name.split(separator: " ").first.map(String.init) ?? entry.name
        return LocalizedStringResource(
            "waitlist.chooseTime.message",
            defaultValue: """
            \(BidiIsolate.wrap(first)) asked for \(BidiIsolate.wrap(entry.serviceName ?? "")). Choose a time: it is \
            held for them for 3 hours once you offer it.
            """
        ).localized(in: locale)
    }

    private var picker: some View {
        DatePicker(
            selection: $viewModel.chosenStart, in: Date()..., displayedComponents: [.date, .hourAndMinute]
        ) {
            Text("bookingRequest.suggest.when")
        }
        .datePickerStyle(.graphical)
        // Both, so the days of the grid and the time are read in the business zone, never the phone's.
        .environment(\.timeZone, viewModel.timeZone)
        .environment(\.calendar, businessCalendar)
        .padding(Spacing.md)
        .belloCard(cornerRadius: Radius.tile)
        .accessibilityIdentifier("waitlist.chooseTime.picker")
    }

    private var businessCalendar: Calendar {
        var calendar = Calendar(identifier: .gregorian)
        calendar.locale = locale
        calendar.timeZone = viewModel.timeZone
        return calendar
    }
}
