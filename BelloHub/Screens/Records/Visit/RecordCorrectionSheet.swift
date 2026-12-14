//
//  RecordCorrectionSheet.swift
//  BelloHub
//

import SwiftUI

/// "Add correction" (and, while a record is still open, "Edit"), on the kit's change sheet (D126, the approved
/// prototype's "Correct"): the field as a list with a check, what it should say, the before → after block with
/// "Nothing changes until you confirm", and for a locked record the reason, with three quick reasons as a list under
/// it. Once a record is locked the original never changes: the new text is saved as a correction with the reason,
/// logged with date and time. While it is open the text is replaced.
struct RecordCorrectionSheet<Model: RecordCorrecting>: View {
    let viewModel: Model
    /// The field she tapped while the text of another was typed and not saved.
    @State private var pendingField: RecordEditableField?
    @Environment(\.locale) private var locale

    /// The prototype's reasons, one tap each; she can still write her own.
    private static var quickReasons: [LocalizedStringResource] {
        [
            "recordHistory.correction.reason.typo", "recordHistory.correction.reason.forgot",
            "recordHistory.correction.reason.clientRemembered"
        ]
    }

    var body: some View {
        Group {
            if let draft = viewModel.draft { sheet(draft) } else { Color.clear }
        }
        .presentationDetents([.large])
    }

    private var isCorrection: Bool { viewModel.draftPath == .addCorrection }

    private func sheet(_ draft: RecordCorrectionDraft) -> some View {
        ChangeConfirmSheet(
            title: isCorrection ? "recordHistory.correction.title" : "recordHistory.edit.title",
            intro: Text(isCorrection ? "recordHistory.correction.intro" : "recordHistory.edit.intro"),
            label: draft.field.title(in: locale), before: viewModel.draftCurrentValue, after: draft.newValue,
            reason: isCorrection ? Binding(get: { draft.reason }, set: { viewModel.draft?.reason = $0 }) : nil,
            reasonChoices: Self.quickReasons.map { $0.resolved(in: locale) },
            // The corner holds one short word, as on every editor (CV-DP5): "Save correction" cut the title.
            confirmTitle: Text("common.save"),
            idPrefix: "recordHistory.correction", isSaving: viewModel.isWorking,
            canConfirm: viewModel.draftProblem == nil, note: note, allowsEmpty: true,
            ground: .clientMist(viewModel.clientID),
            onConfirm: { viewModel.saveCorrection() }, onClose: { viewModel.cancelCorrection() },
            content: { content(draft) }
        )
        // Contain, then name: an identifier on a plain group replaces the ones inside it (close, save).
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("recordHistory.correction.form")
    }

    @ViewBuilder
    private func content(_ draft: RecordCorrectionDraft) -> some View {
        if let message = viewModel.actionErrorMessage {
            ErrorNotice(
                message: message, actionTitle: "recordHistory.error.dismiss", action: viewModel.dismissActionError
            )
            .accessibilityIdentifier("recordHistory.correction.saveError")
        }
        fieldList(draft)
        BelloNoteField(
            title: Text("recordHistory.correction.newValue"),
            text: Binding(get: { draft.newValue }, set: { viewModel.draft?.newValue = $0 }),
            isSensitive: true, identifier: "recordHistory.correction.newValueField"
        )
    }

    /// Which field, as a list with a check (D163, V3): every field the record can correct, one tap each.
    private func fieldList(_ draft: RecordCorrectionDraft) -> some View {
        let fields = viewModel.editableFields
        return OptionCheckList(
            title: Text("recordHistory.correction.field"),
            options: fields.map { $0.title(in: locale) },
            isSelected: { $0 == draft.field.title(in: locale) },
            identifier: { title in
                let index = fields.firstIndex { $0.title(in: locale) == title } ?? 0
                return "recordHistory.correction.field.\(index)"
            },
            onTap: { title in
                if let field = fields.first(where: { $0.title(in: locale) == title }) { choose(field, from: draft) }
            }
        )
        .discardChangesDialog(
            isPresented: Binding(get: { pendingField != nil }, set: { if !$0 { pendingField = nil } }),
            identifier: "recordHistory.correction.discardField",
            onDiscard: { pendingField.map(viewModel.selectField) }
        )
        // Contain, then name: without it the chips lose their own identifiers.
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("recordHistory.correction.fieldPicker")
    }

    /// Another field starts from what it says now: the text typed for this one goes, so it asks first.
    private func choose(_ field: RecordEditableField, from draft: RecordCorrectionDraft) {
        guard field != draft.field else { return }
        if viewModel.hasTypedValue { pendingField = field } else { viewModel.selectField(field) }
    }

    /// What is missing, at the end of the sheet while Save waits for it: it used to wait for a tap on a Save that was
    /// off (FC-24).
    private var note: SheetPrimaryBar.Note? {
        let text: Text? = switch viewModel.draftProblem {
        case .unchanged: Text("recordHistory.correction.unchanged")
        case .reasonMissing: Text("recordHistory.correction.reasonMissing")
        case nil: nil
        }
        return text.map { SheetPrimaryBar.Note(text: $0, identifier: "recordHistory.correction.problem") }
    }
}
