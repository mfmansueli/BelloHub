//
//  VisitDaySheet.swift
//  BelloHub
//

import SwiftUI

/// Sets the day the treatment happened. On a locked record the change is a logged correction, so it asks why, like
/// any correction. A day in the future is refused. Save in the corner, dimmed until the day or the reason changed
/// (CV-NT10, D271), on her mist like the correction (CV-DP5).
struct VisitDaySheet: View {
    let viewModel: VisitDetailViewModel

    @State private var day: Date
    @State private var reason = ""
    @State private var triedToSave = false
    private let initialDay: Date
    @Environment(\.dismiss) private var dismiss

    init(viewModel: VisitDetailViewModel) {
        self.viewModel = viewModel
        let day = viewModel.visitDate?.date ?? Date()
        initialDay = day
        _day = State(initialValue: day)
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: Spacing.lg) {
                    ScreenIntro(viewModel.visitDayNeedsReason ? "visitDay.introLocked" : "visitDay.intro")
                    DatePicker(selection: $day, in: ...Date(), displayedComponents: [.date, .hourAndMinute]) {
                        Text("visitDay.picker")
                    }
                    .datePickerStyle(.graphical)
                    .tint(Palette.roseText)
                    .accessibilityIdentifier("visitDay.picker")
                    if viewModel.visitDayNeedsReason {
                        BelloNoteField(
                            title: Text("recordHistory.correction.reason"), text: $reason,
                            prompt: "recordHistory.correction.reasonPrompt", isSensitive: true,
                            identifier: "visitDay.reason"
                        )
                    }
                    if triedToSave { problemText }
                }
                .padding(.horizontal, Spacing.gutter)
                .padding(.vertical, Spacing.md)
            }
            .onClientMist(viewModel.clientID)
            .navigationTitle(Text("visitDay.title"))
            .navigationBarTitleDisplayMode(.inline)
            .editorToolbar(
                hasChanges: day != initialDay || !reason.isEmpty, isSaving: viewModel.isWorking, idPrefix: "visitDay",
                onSave: save
            )
        }
    }

    @ViewBuilder
    private var problemText: some View {
        switch viewModel.visitDayProblem(day: day, reason: reason) {
        case .unchanged: problem("visitDay.unchanged")
        case .inFuture: problem("visitDay.inFuture")
        case .reasonMissing: problem("recordHistory.correction.reasonMissing")
        case nil: EmptyView()
        }
    }

    private func problem(_ text: LocalizedStringKey) -> some View {
        Text(text).font(Typography.meta).foregroundStyle(Palette.coralText)
            .accessibilityIdentifier("visitDay.problem")
    }

    private func save() {
        triedToSave = true
        guard viewModel.visitDayProblem(day: day, reason: reason) == nil else { return }
        Task {
            if await viewModel.saveVisitDay(day, reason: reason) { dismiss() }
        }
    }
}
