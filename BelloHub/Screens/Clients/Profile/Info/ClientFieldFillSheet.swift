//
//  ClientFieldFillSheet.swift
//  BelloHub
//

import SwiftUI

/// One client field answered or corrected (boards 14I-14M). The sheet closes only when the vault holds the answer:
/// until then it keeps what she chose and says it is saving, a failure stays here with the way to try again, and
/// leaving with something typed asks first (R01: it used to close at once and lose the answer).
struct ClientFieldFillSheet: View {
    let row: ClientFieldRows.Row
    /// Keeps the answer; true once the vault holds it.
    let onSave: (RecordFieldEntry) async -> Bool

    @State private var value: String
    @State private var isSaving = false
    @State private var hasFailed = false
    @State private var asksDiscard = false
    @Environment(\.dismiss) private var dismiss
    @Environment(\.locale) private var locale

    init(row: ClientFieldRows.Row, onSave: @escaping (RecordFieldEntry) async -> Bool) {
        self.row = row
        self.onSave = onSave
        _value = State(initialValue: row.entry?.value ?? "")
    }

    /// Held while it saves, without dimming what she chose (14J).
    private var answer: Binding<String> {
        Binding(get: { value }, set: { if !isSaving { value = $0 } })
    }

    private var isChanged: Bool { value != (row.entry?.value ?? "") }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: Spacing.md) {
                    TreatmentFieldInput(field: ClientFieldRows.formField(for: row), value: answer,
                                        idPrefix: "clientRecord.fillField")
                    if hasFailed {
                        InlineNotice(
                            style: .warning, title: "clientRecord.fillField.error.title",
                            message: "clientRecord.fillField.error.message"
                        )
                        .accessibilityIdentifier("clientRecord.fillField.error")
                    }
                    FooterNote(text: "clientRecord.about.subtitle", icon: nil)
                }
                .padding(.horizontal, Spacing.gutter)
                .padding(.vertical, Spacing.md)
            }
            .fitsSheetToContent()
            .background(Palette.bg)
            .navigationTitle(Text("clientRecord.fillField.title"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar { toolbar }
        }
        .interactiveDismissDisabled(isChanged || isSaving)
    }

    @ToolbarContentBuilder
    private var toolbar: some ToolbarContent {
        ToolbarItem(placement: .cancellationAction) {
            Button(role: .cancel) { if isChanged { asksDiscard = true } else { dismiss() } }
                .disabled(isSaving)
                .accessibilityIdentifier("clientRecord.fillField.cancel")
                .keyboardShortcut(.cancelAction)
                .discardChangesDialog(
                    isPresented: $asksDiscard, identifier: "clientRecord.fillField.discard", onDiscard: { dismiss() }
                )
        }
        ToolbarItem(placement: .confirmationAction) {
            SheetConfirmButton(
                title: Text("clientRecord.fillField.save"),
                busyTitle: Text("clientRecord.fillField.saving"), isBusy: isSaving,
                identifier: "clientRecord.fillField.save", action: save
            )
        }
    }

    private func save() {
        guard !isSaving else { return }
        guard isChanged else { return dismiss() }
        isSaving = true
        hasFailed = false
        Task {
            let saved = await onSave(ClientFieldRows.entry(for: row, value: value))
            isSaving = false
            if saved {
                dismiss()
            } else {
                hasFailed = true
                ToastService.postAnnouncement(
                    LocalizedStringResource("clientRecord.fillField.error.title").resolved(in: locale)
                )
            }
        }
    }
}
