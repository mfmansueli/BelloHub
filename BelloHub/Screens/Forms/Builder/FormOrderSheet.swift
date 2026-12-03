//
//  FormOrderSheet.swift
//  BelloHub
//

import SwiftUI

/// The order of a form's questions, or of a question's answers: a native list to drag, with the same steps as named
/// actions for VoiceOver, Switch Control and Voice Control. Each move counts at once, and ids never change.
struct FormOrderSheet: View {
    struct Row: Identifiable, Hashable {
        let id: UUID
        let title: String
    }

    let title: LocalizedStringKey
    let rows: [Row]
    let move: (IndexSet, Int) -> Void
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            List {
                ForEach(Array(rows.enumerated()), id: \.element.id) { index, row in
                    Text(verbatim: row.title)
                        .font(Typography.body)
                        .foregroundStyle(Palette.ink)
                        .fixedSize(horizontal: false, vertical: true)
                        .frame(maxWidth: .infinity, minHeight: Spacing.touchTarget, alignment: .leading)
                        .listRowBackground(Palette.surface)
                        .reorderActions(index: index, count: rows.count, move: move)
                        .accessibilityIdentifier("formOrder.row.\(index + 1)")
                }
                .onMove(perform: move)
            }
            .environment(\.editMode, .constant(.active))
            .listStyle(.insetGrouped)
            .scrollContentBackground(.hidden)
            .background(Palette.bg)
            .navigationTitle(Text(title))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button(role: .confirm) { dismiss() } label: { Text("common.done") }
                        .accessibilityIdentifier("formOrder.done")
                        .keyboardShortcut(.defaultAction)
                }
            }
        }
        .presentationDetents([.medium, .large])
        .presentationDragIndicator(.visible)
    }
}
