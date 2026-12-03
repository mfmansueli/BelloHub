//
//  VisitFormFieldView.swift
//  BelloHub
//

import SwiftUI

/// One field of the visit form: its name with "Required" when her template needs it to finalize (`VisitFieldLabel`),
/// the input as the record's fields draw it (her options as chips, with "+ New option" saving to Saved answers), and
/// what is missing once she tried to finalize.
struct VisitFormFieldView: View {
    @Bindable var viewModel: TreatmentFlowViewModel
    let field: TreatmentFormField

    var body: some View {
        let missing = viewModel.showsValidation && viewModel.issues.contains(.missingRequired(key: field.key))
        return VStack(alignment: .leading, spacing: Spacing.sm) {
            VisitFieldLabel(
                name: labelName(field), isRequired: field.isRequired && !viewModel.isFinalized, isMissing: missing,
                identifier: "visitForm.required.missing.\(field.key)"
            )
            TreatmentFieldInput(
                field: field, value: binding(for: field.key), suggestions: viewModel.productSuggestions(for: field),
                hasError: viewModel.showsValidation && viewModel.issue(forNumberField: field.key),
                choices: viewModel.choices(for: field), textSuggestions: viewModel.quickTags(for: field),
                onAddOption: addOption(for: field), onRemoveOption: removeOption(for: field),
                editing: TreatmentOptionEditing(form: viewModel, field: field), showsTitle: false, alwaysChips: true
            )
        }
        .disabled(viewModel.isLocked)
        .background {
            if viewModel.newFieldKey == field.key {
                RoundedRectangle(cornerRadius: Radius.tile, style: .continuous)
                    .fill(Palette.peachWash)
                    .padding(-Spacing.sm)
                    .accessibilityHidden(true)
            }
        }
        .id(field.key)
    }

    /// "Concentration (%)" for a number with its unit.
    private func labelName(_ field: TreatmentFormField) -> String {
        if case .number(let unit?) = field.input { return "\(field.name) (\(unit))" }
        return field.name
    }

    /// Quick answers and "+ New option" for every list: a written field's answers (one line each), products and her
    /// fields' choices. Fixed answers (yes or no, a number), the notes and what to remember next time get none.
    private func addOption(for field: TreatmentFormField) -> ((String, Bool) -> Void)? {
        guard !viewModel.isLocked else { return nil }
        switch (field.role, field.input) {
        case (.notes, _), (.nextVisitReminder, _), (_, .number), (_, .yesNo): return nil
        case (_, .products): return { viewModel.addProduct($0, save: $1, fieldKey: field.key) }
        case (_, .choice), (_, .multiChoice): return { viewModel.addChoice($0, save: $1, field: field) }
        case (_, .text): return { viewModel.addTag($0, save: $1, field: field) }
        }
    }

    /// A quick answer tapped again takes its line out of a written field.
    private func removeOption(for field: TreatmentFormField) -> ((String) -> Void)? {
        guard !viewModel.isLocked, case .text = field.input, field.role != .notes, field.role != .nextVisitReminder
        else { return nil }
        return { viewModel.removeTag($0, field: field) }
    }

    private func binding(for key: String) -> Binding<String> {
        Binding(get: { viewModel.draft.value(for: key) }, set: { viewModel.set($0, for: key) })
    }
}
