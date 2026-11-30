//
//  ClientFieldFillSheet.swift
//  BelloHub
//

import SwiftUI

/// "Fill in" one of her client fields for this client (D128): the same control the visit form uses for that kind of
/// answer (`TreatmentFieldInput`), so a choice, a number or yes/no is answered the same way everywhere. Save keeps
/// the answer on the client in the vault; an emptied answer removes it.
struct ClientFieldFillSheet: View {
    let row: ClientFieldRows.Row
    let onSave: (RecordFieldEntry) -> Void

    @State private var value: String
    @Environment(\.dismiss) private var dismiss

    init(row: ClientFieldRows.Row, onSave: @escaping (RecordFieldEntry) -> Void) {
        self.row = row
        self.onSave = onSave
        _value = State(initialValue: row.entry?.value ?? "")
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: Spacing.md) {
                    Text(verbatim: row.name)
                        .font(Typography.section)
                        .foregroundStyle(Palette.ink)
                        .fixedSize(horizontal: false, vertical: true)
                        .accessibilityAddTraits(.isHeader)
                    TreatmentFieldInput(field: ClientFieldRows.formField(for: row), value: $value,
                                        idPrefix: "clientRecord.fillField")
                    FooterNote(text: "clientRecord.remember.footnote", icon: .lock)
                }
                .padding(.horizontal, Spacing.gutter)
                .padding(.vertical, Spacing.md)
            }
            .background(Palette.bg)
            .navigationTitle(Text("clientRecord.fillField.title"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(role: .cancel) { dismiss() }
                        .accessibilityIdentifier("clientRecord.fillField.cancel")
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button { save() } label: { Text("clientRecord.fillField.save") }
                        .accessibilityIdentifier("clientRecord.fillField.save")
                }
            }
        }
        .presentationDetents([.medium, .large])
    }

    private func save() {
        onSave(ClientFieldRows.entry(for: row, value: value))
        dismiss()
    }
}
