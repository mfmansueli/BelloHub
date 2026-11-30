//
//  RecordCorrectionSheet.swift
//  BelloHub
//

import SwiftUI

/// "Add correction" (and, while a record is still open, "Edit"), on the kit's change sheet (D126, the approved
/// prototype's "Correct"): the field as chips, what it should say, the before → after block with "Nothing changes until
/// you confirm", and for a locked record the reason, with three quick reasons as chips. Once a record is locked the
/// original never changes: the new text is saved as a correction with the reason, logged with date and time. While it
/// is open the text is replaced.
struct RecordCorrectionSheet<Model: RecordCorrecting>: View {
    let viewModel: Model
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
        .interactiveDismissDisabled(viewModel.isWorking)
    }

    private var isCorrection: Bool { viewModel.draftPath == .addCorrection }

    private func sheet(_ draft: RecordCorrectionDraft) -> some View {
        ChangeConfirmSheet(
            title: isCorrection ? "recordHistory.correction.title" : "recordHistory.edit.title",
            intro: Text(isCorrection ? "recordHistory.correction.intro" : "recordHistory.edit.intro"),
            label: draft.field.title(in: locale), before: viewModel.draftCurrentValue, after: draft.newValue,
            reason: isCorrection ? Binding(get: { draft.reason }, set: { viewModel.draft?.reason = $0 }) : nil,
            confirmTitle: Text(isCorrection ? "recordHistory.correction.save" : "recordHistory.edit.save"),
            confirmIdentifier: "recordHistory.correction.saveButton", isSaving: viewModel.isWorking,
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
        fieldChips(draft)
        BelloNoteField(
            title: Text("recordHistory.correction.newValue"),
            text: Binding(get: { draft.newValue }, set: { viewModel.draft?.newValue = $0 }),
            isSensitive: true, identifier: "recordHistory.correction.newValueField"
        )
        if isCorrection { reasonChips(draft) }
        problem
    }

    /// Which field, as chips (the prototype): every field the record can correct, one tap each.
    private func fieldChips(_ draft: RecordCorrectionDraft) -> some View {
        let fields = viewModel.editableFields
        return OptionChipsPicker(
            title: Text("recordHistory.correction.field"),
            options: fields.map { $0.title(in: locale) },
            isSelected: { $0 == draft.field.title(in: locale) },
            identifier: { title in
                let index = fields.firstIndex { $0.title(in: locale) == title } ?? 0
                return "recordHistory.correction.field.\(index)"
            },
            onTap: { title in
                if let field = fields.first(where: { $0.title(in: locale) == title }) { viewModel.selectField(field) }
            }
        )
        .accessibilityIdentifier("recordHistory.correction.fieldPicker")
    }

    /// The quick reasons fill the reason field; the field above them stays hers to write in.
    private func reasonChips(_ draft: RecordCorrectionDraft) -> some View {
        let reasons = Self.quickReasons.map { $0.resolved(in: locale) }
        return OptionChipsPicker(
            title: Text("recordHistory.correction.reason"), options: reasons,
            isSelected: { $0 == draft.reason },
            identifier: { reason in "recordHistory.correction.reason.\(reasons.firstIndex(of: reason) ?? 0)" },
            onTap: { viewModel.draft?.reason = $0 }, showsTitle: false
        )
    }

    @ViewBuilder
    private var problem: some View {
        switch viewModel.draftProblem {
        case .unchanged:
            Text("recordHistory.correction.unchanged").font(Typography.meta).foregroundStyle(Palette.coralText)
                .accessibilityIdentifier("recordHistory.correction.problem")
        case .reasonMissing:
            Text("recordHistory.correction.reasonMissing").font(Typography.meta).foregroundStyle(Palette.coralText)
                .accessibilityIdentifier("recordHistory.correction.problem")
        case nil:
            EmptyView()
        }
    }
}
