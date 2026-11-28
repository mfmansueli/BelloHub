//
//  FieldAnswersSheet.swift
//  BelloHub
//

import SwiftUI

/// The quick answers one of the profession's written fields offers on the visit form (SET-23): she swipes away the
/// ones she never uses, and can put the suggested ones back. What saved records hold is never touched; only the chips
/// of the next visits change. Saving and dropping work like the other editors (`discardChangesDialog`).
struct FieldAnswersSheet: View {
    let fieldName: String
    let suggested: [String]
    let onSave: ([String]) -> Void
    let onRestore: () -> Void
    private let initial: [String]
    private let isOwn: Bool
    @State private var answers: [String]
    @State private var asksDiscard = false
    @Environment(\.dismiss) private var dismiss

    init(
        fieldName: String, answers: [String], suggested: [String], isOwn: Bool,
        onSave: @escaping ([String]) -> Void, onRestore: @escaping () -> Void
    ) {
        self.fieldName = fieldName
        self.suggested = suggested
        self.onSave = onSave
        self.onRestore = onRestore
        self.isOwn = isOwn
        initial = answers
        _answers = State(initialValue: answers)
    }

    private var hasChanges: Bool { answers != initial }

    var body: some View {
        NavigationStack {
            List {
                Section {
                    ForEach(Array(answers.enumerated()), id: \.element) { index, answer in
                        Text(verbatim: answer)
                            .font(Typography.body).foregroundStyle(Palette.ink)
                            .frame(minHeight: Spacing.touchTarget, alignment: .leading)
                            .listRowBackground(Palette.surface)
                            .swipeActions(edge: .trailing, allowsFullSwipe: false) {
                                Button(role: .destructive) { answers.remove(at: index) } label: {
                                    Text("common.remove")
                                }
                                .tint(SwipePalette.destructive)
                                .accessibilityIdentifier("recordTemplate.answers.removeAction.\(answer)")
                            }
                            // Remove (the swipe's twin) and Move up / down in the long-press menu (AX-M).
                            .reorderActions(
                                index: index, count: answers.count,
                                move: { answers.move(fromOffsets: $0, toOffset: $1) },
                                rowActions: {
                                    Button(role: .destructive) { answers.remove(at: index) } label: {
                                        Text("common.remove")
                                    }
                                }
                            )
                            .accessibilityIdentifier("recordTemplate.answers.row.\(answer)")
                    }
                    .onDelete { offsets in answers.remove(atOffsets: offsets) }
                    .onMove { source, destination in answers.move(fromOffsets: source, toOffset: destination) }
                    if answers.isEmpty {
                        Text("recordTemplate.answers.empty")
                            .font(Typography.meta).foregroundStyle(Palette.ink2)
                            .frame(minHeight: Spacing.touchTarget, alignment: .leading)
                            .listRowBackground(Palette.surface)
                            .accessibilityIdentifier("recordTemplate.answers.empty")
                    }
                } header: {
                    Text(verbatim: fieldName).font(Typography.section).foregroundStyle(Palette.ink).textCase(nil)
                } footer: {
                    Text("recordTemplate.answers.footer").font(Typography.footnote).foregroundStyle(Palette.ink2)
                }
                if isOwn || answers != suggested, !suggested.isEmpty {
                    Section {
                        Button {
                            onRestore()
                            dismiss()
                        } label: { Text("recordTemplate.answers.restore") }
                            .foregroundStyle(Palette.roseText)
                            .frame(minHeight: Spacing.touchTarget)
                            .listRowBackground(Palette.surface)
                            .accessibilityIdentifier("recordTemplate.answers.restore")
                    }
                }
            }
            .listStyle(.insetGrouped)
            .scrollContentBackground(.hidden)
            .background(Palette.bg)
            .navigationTitle(Text("recordTemplate.answers.title"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(role: .cancel) { if hasChanges { asksDiscard = true } else { dismiss() } }
                        .accessibilityIdentifier("recordTemplate.answers.cancel")
                        .keyboardShortcut(.cancelAction)
                        .discardChangesDialog(
                            isPresented: $asksDiscard, identifier: "recordTemplate.answers.discard",
                            onDiscard: { dismiss() }
                        )
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button(role: .confirm) {
                        onSave(answers)
                        dismiss()
                    }
                        .disabled(!hasChanges)
                        .accessibilityIdentifier("recordTemplate.answers.save")
                        .keyboardShortcut(.defaultAction)
                }
                if answers.count > 1 {
                    ToolbarItem(placement: .bottomBar) {
                        EditButton().accessibilityIdentifier("recordTemplate.answers.editButton")
                    }
                }
            }
        }
        .presentationDetents([.medium, .large])
        .presentationBackground(Palette.bg)
        .interactiveDismissDisabled(hasChanges)
    }
}
