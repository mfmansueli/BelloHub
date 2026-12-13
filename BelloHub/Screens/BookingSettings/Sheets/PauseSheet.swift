//
//  PauseSheet.swift
//  BelloHub
//

import SwiftUI

/// Pausing the booking page (MR-B5, D271, D274): what a pause does, "Back on" as a checked list (Not sure yet, or Choose
/// a date with the date right under it), and Pause in the corner, the action of this sheet in place of Save. The switch
/// on the settings screen only flips when she confirms here, so a stray tap never closes her page. Without a date the
/// pause lasts until she opens bookings again. The live line quotes what her page will say (D291).
struct PauseSheet: View {
    let viewModel: BookingSettingsViewModel
    let formatters: Formatters

    @State private var backOn = BackOn.notSure
    @State private var returnDate: Date
    @State private var isSaving = false
    @Environment(\.dismiss) private var dismiss
    @Environment(\.locale) private var locale

    /// When her page opens again: the two answers of "Back on".
    private enum BackOn: String, CaseIterable, Identifiable {
        case notSure
        case date

        var id: String { rawValue }

        var title: LocalizedStringKey {
            switch self {
            case .notSure: "bookingSettings.backOn.none"
            case .date: "bookingSettings.pause.chooseDate"
            }
        }
    }

    init(viewModel: BookingSettingsViewModel, formatters: Formatters) {
        self.viewModel = viewModel
        self.formatters = formatters
        let earliest = viewModel.earliestReturnDate
        let week = formatters.calendar.date(byAdding: .day, value: 7, to: earliest) ?? earliest
        _returnDate = State(initialValue: week)
    }

    private var chosenDate: Date? { backOn == .date ? returnDate : nil }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: Spacing.lg) {
                    Text("bookingSettings.pauseSheet.message").font(Typography.body).foregroundStyle(Palette.ink2)
                    if let message = viewModel.saveErrorMessage { ErrorNotice(message: message) }
                    VStack(alignment: .leading, spacing: Spacing.sm) {
                        SectionHeader(title: Text("bookingSettings.backOn"), placement: .inline)
                        InlineChoiceList(
                            options: BackOn.allCases, isSelected: { $0 == backOn }, title: { Text($0.title) },
                            identifier: { "bookingSettings.pauseSheet.backOn.\($0.rawValue)" },
                            onSelect: { backOn = $0 }
                        )
                        if backOn == .date { dateCard }
                    }
                    LiveResultLine(text: liveLine, identifier: "bookingSettings.pauseSheet.live")
                }
                .padding(.horizontal, Spacing.gutter)
                .padding(.vertical, Spacing.md)
            }
            .background(Palette.bg)
            .navigationTitle(Text("bookingSettings.pauseSheet.title"))
            .navigationBarTitleDisplayMode(.inline)
            .editorToolbar(
                Text("bookingSettings.pause.button"), hasChanges: false, needsChange: false, isSaving: isSaving,
                idPrefix: "bookingSettings.pauseSheet", onSave: pause
            )
            .onDisappear { viewModel.dismissSaveError() }
        }
        .presentationDetents([.large])
    }

    private var dateCard: some View {
        DatePicker(selection: $returnDate, in: viewModel.earliestReturnDate..., displayedComponents: .date) {
            Text("bookingSettings.backOn").font(Typography.body).foregroundStyle(Palette.ink)
        }
        .environment(\.timeZone, formatters.timeZone)
        .environment(\.calendar, formatters.calendar)
        .frame(minHeight: Spacing.touchTarget)
        .padding(.horizontal, Spacing.md)
        .background(Palette.surface, in: RoundedRectangle(cornerRadius: Radius.tile, style: .continuous))
        .accessibilityIdentifier("bookingSettings.pauseSheet.datePicker")
    }

    /// The page's paused notice, word for word, with the return date she picked: the same `PolicyRuleText` the page's
    /// text comes from, in her page's language.
    private var liveLine: Text {
        let notice = PolicyRuleText(localization: viewModel.localization, professionalName: viewModel.professionalName)
            .pausedNotice(until: chosenDate, timeZone: formatters.timeZone)
            .joined(separator: " ")
        return Text(spoken: LocalizedStringResource(
            "bookingSettings.live.quote", defaultValue: "Clients see: “\(notice)”"
        ), locale: locale)
    }

    private func pause() {
        guard !isSaving else { return }
        isSaving = true
        Task {
            let paused = await viewModel.pause(until: chosenDate)
            isSaving = false
            if paused { dismiss() }
        }
    }
}
