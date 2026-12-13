//
//  VisitLineField.swift
//  BelloHub
//

import SwiftUI

/// One of her fields on the visit's line: what the row says closed, and its answer open (`TreatmentFieldInput`), with
/// what the last visit offers above it (R4). A field of only words opens the writing page at once.
struct VisitLineField: View {
    @Bindable var viewModel: TreatmentFlowViewModel
    let entry: VisitLine.Entry
    let field: TreatmentFormField
    let isOpen: Bool
    let isLast: Bool
    let onTap: () -> Void
    let onWrite: () -> Void
    /// Edit and Delete of a field she made (R6); nil for one that is not hers.
    var onEdit: (() -> Void)?
    /// O9: "Edit what to record" in the long press of every field.
    var onEditTemplate: (() -> Void)?

    @Environment(\.locale) private var locale

    var body: some View {
        VisitLineRow(
            name: VisitFieldText.name(field), value: shownValue, hint: hint, note: note,
            isRequired: field.isRequired && !viewModel.isFinalized, isMissing: entry.isMissing,
            isRepeated: isRepeated, isNew: viewModel.newFieldKey == field.key, isOpen: isOpen,
            isReadOnly: viewModel.isLocked, isLast: isLast,
            identifier: "visitForm.row.\(field.key)", markIdentifier: "visitForm.required.missing.\(field.key)",
            onTap: onTap
        ) {
            VStack(alignment: .leading, spacing: Spacing.sm) {
                if let last = viewModel.lastTime(field) {
                    LastTimeOffer(
                        value: VisitFieldText.value(last, of: field, locale: locale),
                        identifier: "visitForm.lastTime.\(field.key).useButton"
                    ) { viewModel.useLastTime(field) }
                }
                input
                SaveToSuggestionsLink(viewModel: viewModel, field: field)
            }
        }
        .contextMenu {
            if let onEdit, !viewModel.isLocked {
                Button(action: onEdit) { Label { Text("choice.action.edit") } icon: { Image(icon: .pencil) } }
                    .accessibilityIdentifier("visitForm.field.editButton")
            }
            if let onEditTemplate, !viewModel.isLocked {
                Button(action: onEditTemplate) {
                    Label { Text("visitForm.editWhatToRecord") } icon: { Image(icon: .sliders) }
                }
                .accessibilityIdentifier("visitForm.field.editWhatToRecord")
            }
        }
        .id(field.key)
    }

    private var input: some View {
        TreatmentFieldInput(
            field: field, value: binding, suggestions: viewModel.productSuggestions(for: field),
            hasError: viewModel.showsValidation && viewModel.issue(forNumberField: field.key),
            choices: viewModel.choices(for: field), textSuggestions: viewModel.quickTags(for: field),
            onAddOption: addOption, onRemoveOption: removeOption,
            editing: TreatmentOptionEditing(form: viewModel, field: field), showsTitle: false, onWrite: onWrite
        )
    }

    // MARK: - Words

    private var shownValue: String? {
        let value = viewModel.draft.value(for: field.key)
        return value.isEmpty ? nil : VisitFieldText.value(value, of: field, locale: locale)
    }

    private var hint: String {
        if viewModel.newFieldKey == field.key {
            return LocalizedStringResource("visitForm.row.new").resolved(in: locale)
        }
        return VisitFieldText.hint(
            field,
            offers: VisitFieldText.Offers(
                options: viewModel.choices(for: field), tags: viewModel.quickTags(for: field),
                products: viewModel.productSuggestions(for: field)
            ),
            formatters: viewModel.formatters, locale: locale
        )
    }

    private var isRepeated: Bool { viewModel.extras.isRepeated(field.key, in: viewModel.draft) }

    /// "Repeated from 1 Dec".
    /// "✦ from dictation" until she changes it (CV-DT9), or where a repeated answer came from.
    private var note: String? {
        if viewModel.extras.dictatedKeys.contains(field.key) {
            return LocalizedStringResource("visitForm.field.fromDictation").resolved(in: locale)
        }
        guard isRepeated, let date = viewModel.extras.repeatedFrom else { return nil }
        let day = viewModel.formatters.dayMonth(date)
        return LocalizedStringResource("visitForm.row.repeated", defaultValue: "Repeated from \(day)")
            .resolved(in: locale)
    }

    // MARK: - Answering

    private var binding: Binding<String> {
        Binding(get: { viewModel.draft.value(for: field.key) }, set: { viewModel.set($0, for: field.key) })
    }

    /// Quick answers and "New option" for every list: a written field's answers (one line each), products and her
    /// fields' choices. Fixed answers (yes or no, a number), the notes and what to remember next time get none.
    private var addOption: ((String, Bool) -> Void)? {
        guard !viewModel.isLocked else { return nil }
        switch (field.role, field.input) {
        case (.notes, _), (.nextVisitReminder, _), (_, .number), (_, .yesNo): return nil
        case (_, .products): return { viewModel.addProduct($0, save: $1, fieldKey: field.key) }
        case (_, .choice), (_, .multiChoice): return { viewModel.addChoice($0, save: $1, field: field) }
        case (_, .text): return { viewModel.addTag($0, save: $1, field: field) }
        }
    }

    /// A quick answer tapped again takes its line out of a written field.
    private var removeOption: ((String) -> Void)? {
        guard !viewModel.isLocked, case .text = field.input, field.role != .notes, field.role != .nextVisitReminder
        else { return nil }
        return { viewModel.removeTag($0, field: field) }
    }
}
