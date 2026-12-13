//
//  BreakSheet.swift
//  BelloHub
//

import SwiftUI

/// One recurring break: a name, the days it applies to (every day or one weekday) and its hours. New or edited; an
/// existing break can also be deleted here. Save in the corner (MR-H3, D271).
struct BreakSheet: View {
    /// The break's place in her list, or nil for a new one.
    let index: Int?
    let viewModel: AvailabilityViewModel
    let formatters: Formatters
    let weekdays: [Int]

    @State private var label: String
    @State private var weekday: Int?
    @State private var startMinutes: Int
    @State private var endMinutes: Int
    @State private var issue: AvailabilityIssue?
    @State private var isSaving = false
    private let initial: BreakRule
    @Environment(\.dismiss) private var dismiss
    @Environment(\.locale) private var locale

    init(index: Int?, rule: BreakRule?, viewModel: AvailabilityViewModel, formatters: Formatters, weekdays: [Int]) {
        self.index = index
        self.viewModel = viewModel
        self.formatters = formatters
        self.weekdays = weekdays
        _label = State(initialValue: rule?.label ?? "")
        _weekday = State(initialValue: rule?.weekday)
        _startMinutes = State(initialValue: rule?.startMinutes ?? 12 * 60 + 30)
        _endMinutes = State(initialValue: rule?.endMinutes ?? 13 * 60 + 30)
        initial = BreakRule(
            weekday: rule?.weekday, startMinutes: rule?.startMinutes ?? 12 * 60 + 30,
            endMinutes: rule?.endMinutes ?? 13 * 60 + 30, label: rule?.label ?? ""
        )
    }

    /// A new break is valid as it opens, so Save is lit; Cancel asks only once she changed something.
    private var hasChanges: Bool {
        label != initial.label || weekday != initial.weekday || startMinutes != initial.startMinutes
            || endMinutes != initial.endMinutes
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: Spacing.lg) {
                    if let message = viewModel.saveErrorMessage { ErrorNotice(message: message) }
                    BelloTextField(
                        title: "availability.breakSheet.name", text: $label,
                        prompt: "availability.breakSheet.namePrompt", identifier: "availability.breakSheet.nameField"
                    )
                    VStack(spacing: 0) {
                        appliesRow
                        Divider().overlay(Palette.hairline)
                        TimeOfDayRow(
                            title: "availability.stretch.from", minutes: $startMinutes, formatters: formatters,
                            identifier: "availability.breakSheet.from"
                        )
                        Divider().overlay(Palette.hairline)
                        TimeOfDayRow(
                            title: "availability.stretch.to", minutes: $endMinutes, formatters: formatters,
                            identifier: "availability.breakSheet.to"
                        )
                    }
                    .padding(.horizontal, Spacing.md)
                    .background(Palette.surface, in: RoundedRectangle(cornerRadius: Radius.tile, style: .continuous))
                    if issue != nil {
                        Text("availability.breakSheet.error.order")
                            .font(Typography.footnote).foregroundStyle(Palette.coralText)
                            .accessibilityIdentifier("availability.breakSheet.error")
                    }
                    if let index { deleteButton(index) }
                }
                .padding(.horizontal, Spacing.gutter)
                .padding(.vertical, Spacing.md)
            }
            .scrollDismissesKeyboard(.interactively)
            .background(Palette.bg)
            .navigationTitle(Text(
                index == nil ? "availability.breakSheet.addTitle" : "availability.breakSheet.editTitle"
            ))
            .navigationBarTitleDisplayMode(.inline)
            .editorToolbar(
                hasChanges: hasChanges, needsChange: index != nil, isSaving: isSaving,
                idPrefix: "availability.breakSheet", onSave: save
            )
            .onDisappear { viewModel.dismissSaveError() }
        }
        // A failed save keeps the sheet open, so its problem toast is drawn on the sheet, not under it.
        .toastHost(inPresentation: true)
        .presentationDetents([.large])
    }

    // MARK: - Parts

    private var appliesRow: some View {
        MenuRow(
            title: "availability.breakSheet.applies", selection: $weekday,
            value: weekday.map { formatters.weekdayName($0) }
                ?? LocalizedStringResource("availability.breakSheet.everyDay").resolved(in: locale),
            titleFont: Typography.body
        ) {
            Text("availability.breakSheet.everyDay").tag(Int?.none)
            ForEach(weekdays, id: \.self) { day in
                Text(verbatim: formatters.weekdayName(day)).tag(Int?.some(day))
            }
        }
        .accessibilityIdentifier("availability.breakSheet.appliesPicker")
    }

    private func deleteButton(_ index: Int) -> some View {
        Button(role: .destructive) {
            Task {
                await viewModel.deleteBreak(at: index)
                if !viewModel.lastSaveFailed { dismiss() }
            }
        } label: { Text("availability.breakSheet.delete") }
            .buttonStyle(.belloDestructive)
            .accessibilityIdentifier("availability.breakSheet.deleteButton")
    }

    // MARK: - Actions

    private func save() {
        guard !isSaving else { return }
        isSaving = true
        let rule = BreakRule(weekday: weekday, startMinutes: startMinutes, endMinutes: endMinutes, label: label)
        let fallback = LocalizedStringResource("availability.break.defaultLabel", defaultValue: "Break")
            .resolved(in: locale)
        Task {
            issue = await viewModel.saveBreak(rule, at: index, fallbackLabel: fallback)
            isSaving = false
            if issue == nil, !viewModel.lastSaveFailed { dismiss() }
        }
    }
}
