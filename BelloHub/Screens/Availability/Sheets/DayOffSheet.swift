//
//  DayOffSheet.swift
//  BelloHub
//

import SwiftUI

/// Days she is closed: a kind (day off, vacation, blocked) and the first and last day. Visits already booked on those
/// days are not moved (the note says so); the calendar's "block days" with its cancel-or-invite choice is S6. Save in
/// the corner (MR-H4, D271).
struct DayOffSheet: View {
    let dayOff: DayOff?
    let viewModel: AvailabilityViewModel
    let formatters: Formatters
    let today: Date

    @State private var kind: DayOffKind
    @State private var firstDay: Date
    @State private var lastDay: Date
    @State private var issue: AvailabilityIssue?
    @State private var isSaving = false
    @Environment(\.dismiss) private var dismiss
    @Environment(\.locale) private var locale

    init(dayOff: DayOff?, viewModel: AvailabilityViewModel, formatters: Formatters, today: Date) {
        self.dayOff = dayOff
        self.viewModel = viewModel
        self.formatters = formatters
        self.today = today
        _kind = State(initialValue: dayOff?.kind ?? .dayOff)
        _firstDay = State(initialValue: dayOff?.startDate ?? today)
        _lastDay = State(initialValue: dayOff?.endDate ?? today)
    }

    /// A new day off is valid as it opens (today), so Save is lit; Cancel asks only once she changed something.
    private var hasChanges: Bool {
        kind != (dayOff?.kind ?? .dayOff) || firstDay != (dayOff?.startDate ?? today)
            || lastDay != (dayOff?.endDate ?? today)
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: Spacing.md) {
                    if let message = viewModel.saveErrorMessage { ErrorNotice(message: message) }
                    VStack(spacing: 0) {
                        kindRow
                        Divider().overlay(Palette.hairline)
                        dayRow("availability.dayOffSheet.from", $firstDay, identifier: "availability.dayOffSheet.from")
                        Divider().overlay(Palette.hairline)
                        dayRow("availability.dayOffSheet.to", $lastDay, identifier: "availability.dayOffSheet.to")
                    }
                    .padding(.horizontal, Spacing.md)
                    .background(Palette.surface, in: RoundedRectangle(cornerRadius: Radius.tile, style: .continuous))
                    if issue != nil {
                        Text("availability.dayOffSheet.error.order")
                            .font(Typography.footnote).foregroundStyle(Palette.coralText)
                            .accessibilityIdentifier("availability.dayOffSheet.error")
                    }
                    FooterNote(text: "availability.dayOffSheet.note", icon: .info)
                    if let dayOff { deleteButton(dayOff) }
                }
                .padding(.horizontal, Spacing.gutter)
                .padding(.vertical, Spacing.md)
            }
            .background(Palette.bg)
            .navigationTitle(Text(
                dayOff == nil ? "availability.dayOffSheet.addTitle" : "availability.dayOffSheet.editTitle"
            ))
            .navigationBarTitleDisplayMode(.inline)
            .editorToolbar(
                hasChanges: hasChanges, needsChange: dayOff != nil, isSaving: isSaving,
                idPrefix: "availability.dayOffSheet", onSave: save
            )
            .onChange(of: firstDay) { _, new in if lastDay < new { lastDay = new } }
            .onDisappear { viewModel.dismissSaveError() }
        }
        // A failed save keeps the sheet open, so its problem toast is drawn on the sheet, not under it.
        .toastHost(inPresentation: true)
        .presentationDetents([.large])
    }

    // MARK: - Parts

    private var kindRow: some View {
        MenuRow(
            title: "availability.dayOffSheet.kind", selection: $kind, value: kind.name.resolved(in: locale),
            titleFont: Typography.body
        ) {
            ForEach(DayOffKind.allCases, id: \.self) { option in
                Text(spoken: option.name, locale: locale).tag(option)
            }
        }
        .accessibilityIdentifier("availability.dayOffSheet.kindPicker")
    }

    private func dayRow(_ title: LocalizedStringKey, _ date: Binding<Date>, identifier: String) -> some View {
        DateFieldRow(
            title: Text(title).font(Typography.body).foregroundStyle(Palette.ink), selection: date,
            range: min(today, dayOff?.startDate ?? today)...Date.distantFuture, identifier: identifier
        )
        .environment(\.timeZone, formatters.timeZone)
        .environment(\.calendar, formatters.calendar)
    }

    private func deleteButton(_ dayOff: DayOff) -> some View {
        Button(role: .destructive) {
            Task {
                await viewModel.deleteDayOff(id: dayOff.id, offersUndo: true)
                if !viewModel.lastSaveFailed { dismiss() }
            }
        } label: { Text("availability.dayOffSheet.delete") }
            .buttonStyle(.belloDestructive)
            .accessibilityIdentifier("availability.dayOffSheet.deleteButton")
    }

    // MARK: - Actions

    private func save() {
        guard !isSaving else { return }
        isSaving = true
        let value = DayOff(id: dayOff?.id ?? UUID(), startDate: firstDay, endDate: lastDay, kind: kind)
        Task {
            issue = await viewModel.saveDayOff(value)
            isSaving = false
            if issue == nil, !viewModel.lastSaveFailed { dismiss() }
        }
    }
}
