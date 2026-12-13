//
//  PauseSheet.swift
//  BelloHub
//

import SwiftUI

/// Pausing the booking page: what a pause does, an optional return date and the button that pauses. The switch on the
/// settings screen only flips when she confirms here, so a stray tap never closes her page. Without a date the pause
/// lasts until she opens bookings again. The live line quotes what her page will say (MR-B5, D291).
struct PauseSheet: View {
    let viewModel: BookingSettingsViewModel
    let formatters: Formatters

    @State private var choosesDate = false
    @State private var returnDate: Date
    @State private var isSaving = false
    @Environment(\.dismiss) private var dismiss
    @Environment(\.locale) private var locale

    init(viewModel: BookingSettingsViewModel, formatters: Formatters) {
        self.viewModel = viewModel
        self.formatters = formatters
        let earliest = viewModel.earliestReturnDate
        let week = formatters.calendar.date(byAdding: .day, value: 7, to: earliest) ?? earliest
        _returnDate = State(initialValue: week)
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: Spacing.lg) {
                    Text("bookingSettings.pauseSheet.message").font(Typography.body).foregroundStyle(Palette.ink2)
                    if let message = viewModel.saveErrorMessage { ErrorNotice(message: message) }
                    VStack(spacing: 0) {
                        ToggleRow(
                            title: LocalizedStringResource("bookingSettings.pauseSheet.chooseDate")
                                .resolved(in: locale),
                            isOn: $choosesDate, identifier: "bookingSettings.pauseSheet.dateSwitch",
                            insetsContent: false
                        )
                        .frame(minHeight: 56)
                        if choosesDate {
                            Divider().overlay(Palette.hairline)
                            DatePicker(
                                selection: $returnDate, in: viewModel.earliestReturnDate..., displayedComponents: .date
                            ) {
                                Text("bookingSettings.backOn").font(Typography.body).foregroundStyle(Palette.ink)
                            }
                            .environment(\.timeZone, formatters.timeZone)
                            .environment(\.calendar, formatters.calendar)
                            .frame(minHeight: Spacing.touchTarget)
                            .accessibilityIdentifier("bookingSettings.pauseSheet.datePicker")
                        }
                    }
                    .padding(.horizontal, Spacing.md)
                    .background(Palette.surface, in: RoundedRectangle(cornerRadius: Radius.tile, style: .continuous))
                    LiveResultLine(text: liveLine, identifier: "bookingSettings.pauseSheet.live")
                }
                .padding(.horizontal, Spacing.gutter)
                .padding(.vertical, Spacing.md)
            }
            .background(Palette.bg)
            .navigationTitle(Text("bookingSettings.pauseSheet.title"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(role: .cancel) { dismiss() }
                        .accessibilityIdentifier("bookingSettings.pauseSheet.cancelButton")
                        .keyboardShortcut(.cancelAction)
                }
            }
            .safeAreaInset(edge: .bottom) { confirmButton.motionBar() }
            .onDisappear { viewModel.dismissSaveError() }
        }
        .presentationDetents([.large])
    }

    /// The page's paused notice, word for word, with the return date she picked: the same `PolicyRuleText` the page's
    /// text comes from, in her page's language.
    private var liveLine: Text {
        let notice = PolicyRuleText(localization: viewModel.localization, professionalName: viewModel.professionalName)
            .pausedNotice(until: choosesDate ? returnDate : nil, timeZone: formatters.timeZone)
            .joined(separator: " ")
        return Text(spoken: LocalizedStringResource(
            "bookingSettings.live.quote", defaultValue: "Clients see: “\(notice)”"
        ), locale: locale)
    }

    private var confirmButton: some View {
        Button {
            guard !isSaving else { return }
            isSaving = true
            Task {
                let paused = await viewModel.pause(until: choosesDate ? returnDate : nil)
                isSaving = false
                if paused { dismiss() }
            }
        } label: {
            Text("bookingSettings.pause.button")
        }
        .buttonStyle(.belloPrimary)
        .buttonLoading(isSaving)
        .padding(.horizontal, Spacing.gutter)
        .padding(.vertical, Spacing.md)
        .background(Palette.bg)
        .accessibilityIdentifier("bookingSettings.pauseSheet.confirmButton")
    }
}
