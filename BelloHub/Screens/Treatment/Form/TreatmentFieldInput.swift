//
//  TreatmentFieldInput.swift
//  BelloHub
//

import SwiftUI

/// The control for one question of the form, chosen by how the field is answered: a note for free text, a number with
/// its unit, one or several of her options, yes or no, or the products row. Her options are chips while they are few
/// and one row that pushes the list past `TreatmentChoiceLayout.chipLimit` (D108); the quick answers under a written
/// field follow the same rule. Used by the manual form and by the review's edit, so a value is always edited the same
/// way. The answer is the stored string (`TreatmentDraft`). On the form, the pushed lists offer Edit and Delete on her
/// own options (`editing`, owner 2026-11-28).
struct TreatmentFieldInput: View {
    let field: TreatmentFormField
    @Binding var value: String
    var suggestions: [String] = []
    var hasError = false
    var idPrefix = "treatmentFlow.form"
    /// The choices a choice field shows, when the caller adds ones used only on this record; nil for the template's.
    var choices: [String]?
    /// Quick answers offered under a written field (her profession's, her template's and the ones she saved), one tap
    /// away.
    var textSuggestions: [String] = []
    /// "+ Add" and "New …": the name and whether to save it for reuse. Nil hides both (the review cards).
    var onAddOption: ((String, Bool) -> Void)?
    /// A saved word tapped again on a text field: takes its line out.
    var onRemoveOption: ((String) -> Void)?
    /// Who keeps her own options, for the pushed lists' Edit and Delete; nil offers neither (the review cards).
    var editing: TreatmentOptionEditing?
    /// False on the visit form, which shows the field's name and "Required" above every field the same way
    /// (`VisitFieldLabel`); the name stays each control's accessibility label.
    var showsTitle = true
    /// Her options stay chips however many they are, with "+ New option" last, as on the record's fields (the
    /// approved prototype, D129b); false keeps the pushed list past `TreatmentChoiceLayout.chipLimit` (D108).
    var alwaysChips = false

    @Environment(\.locale) private var locale
    @State private var isAdding = false
    /// A chip's long-press Rename or Delete (D137), run by the same actions as the pushed list's.
    @State private var editTarget: TreatmentOptionTarget?
    @State private var deleteTarget: TreatmentOptionTarget?

    private var identifier: String { "\(idPrefix).field.\(field.key)" }

    var body: some View {
        content
            .modifier(TreatmentOptionActions(editing: editing, editTarget: $editTarget, deleteTarget: $deleteTarget))
            .belloSheet(isPresented: $isAdding) {
                OptionAddSheet(title: addSheetTitle, existing: existingOptions) { name, save in
                    onAddOption?(name, save)
                }
            }
    }

    @ViewBuilder
    private var content: some View {
        switch field.input {
        case .text: textInput
        case .number(let unit): numberInput(unit: unit)
        case .choice(let options): choiceInput(choices ?? options)
        case .multiChoice(let options): multiChoiceInput(choices ?? options)
        case .yesNo: yesNoInput
        case .products where alwaysChips:
            multiChoiceChips(TreatmentChoiceLayout.options(suggestions, including: TreatmentAnswerFormat.items(value)))
        case .products:
            TreatmentProductsInput(
                title: field.name, value: $value, suggestions: suggestions, idPrefix: identifier, onAdd: onAddOption,
                editing: editing
            )
        }
    }

    /// What "+ Add" suggests as she types: the options this field already offers.
    private var existingOptions: [String] {
        switch field.input {
        case .products: suggestions
        case .choice(let options), .multiChoice(let options): choices ?? options
        default: textSuggestions
        }
    }

    /// "+ New option" on her choice fields: the word goes to `onAddOption`, which keeps it where the visit keeps it.
    private var newOption: OptionChipsPicker.NewOption? {
        onAddOption.map { add in
            OptionChipsPicker.NewOption(
                sheetTitle: addSheetTitle, existing: existingOptions, identifier: "\(identifier).addOption", onAdd: add
            )
        }
    }

    /// The New option sheet labels its field with the list's name, as the prototype does (D126).
    private var addSheetTitle: Text {
        Text(verbatim: field.name)
    }

    /// The field's quick answers, and "+ Add". One answer per line: an answer is on while its line is in the field.
    @ViewBuilder
    private var optionRow: some View {
        if onAddOption != nil {
            switch layout(textSuggestions.count) {
            case .chips: quickAnswerChips
            case .list:
                TreatmentOptionPicker(
                    title: field.name, options: textSuggestions, selection: .multiple(quickAnswerSelection),
                    identifier: "\(identifier).options", listPrefix: "\(identifier).option",
                    addSheetTitle: addSheetTitle, onAdd: onAddOption, editing: editing
                )
            }
        }
    }

    private var quickAnswerChips: some View {
        FlowLayout(spacing: Spacing.sm, lineSpacing: Spacing.sm, wrapsLongChildren: true) {
            ForEach(textSuggestions, id: \.self) { word in
                let isOn = OptionNameRules.match(word, in: TreatmentAnswerFormat.textLines(value)) != nil
                Button { isOn ? onRemoveOption?(word) : onAddOption?(word, false) } label: { Text(verbatim: word) }
                    .buttonStyle(.belloChip(selected: isOn))
                    .accessibilityAddTraits(isOn ? .isSelected : [])
                    .accessibilityIdentifier("\(identifier).option.\(word)")
            }
            AddOptionChip(identifier: "\(identifier).addOption") { isAdding = true }
        }
    }

    /// The list's check marks on the quick answers: a check writes the answer's line, a cleared one takes it out.
    private var quickAnswerSelection: Binding<Set<String>> {
        let options = textSuggestions
        let text = $value
        return Binding(
            get: {
                TreatmentChoiceLayout.checked(options, current: TreatmentAnswerFormat.textLines(text.wrappedValue))
            },
            set: { chosen in
                let before = TreatmentChoiceLayout.checked(
                    options, current: TreatmentAnswerFormat.textLines(text.wrappedValue)
                )
                for word in options where chosen.contains(word) && !before.contains(word) { onAddOption?(word, false) }
                for word in options where before.contains(word) && !chosen.contains(word) { onRemoveOption?(word) }
            }
        )
    }

    private func layout(_ count: Int) -> TreatmentChoiceLayout {
        alwaysChips ? .chips : TreatmentChoiceLayout.make(optionCount: count)
    }

    // MARK: - Inputs

    /// A field with quick answers is a note with its chips under it, so a tap or a few words both fit; a field she
    /// made for a word or two, with no answers yet, is one line.
    @ViewBuilder
    private var textInput: some View {
        if field.role == .generic, textSuggestions.isEmpty {
            BelloTextField(
                titleText: Text(verbatim: field.name), text: $value, isSensitive: true, showsTitle: showsTitle,
                identifier: identifier
            )
        } else {
            VStack(alignment: .leading, spacing: Spacing.sm) {
                BelloNoteField(title: Text(verbatim: field.name), text: $value, showsTitle: showsTitle,
                               isSensitive: true, identifier: identifier)
                optionRow
            }
        }
    }

    private func numberInput(unit: String?) -> some View {
        let name = unit.map { "\(field.name) (\($0))" } ?? field.name
        return BelloTextField(
            titleText: Text(verbatim: name), text: $value,
            errorMessage: hasError ? "treatmentFlow.form.error.number" : nil, showsTitle: showsTitle,
            identifier: identifier
        )
        .keyboardType(.decimalPad)
    }

    @ViewBuilder
    private func choiceInput(_ options: [String]) -> some View {
        switch layout(options.count) {
        case .chips: choiceChips(options)
        case .list:
            TreatmentOptionPicker(
                title: field.name, options: options,
                selection: .single(Binding(
                    get: { value.isEmpty ? nil : value }, set: { value = $0 ?? "" }
                )),
                identifier: identifier, listPrefix: "\(identifier).option", addSheetTitle: addSheetTitle,
                onAdd: onAddOption, editing: editing
            )
        }
    }

    @ViewBuilder
    private func multiChoiceInput(_ options: [String]) -> some View {
        switch layout(options.count) {
        case .chips: multiChoiceChips(options)
        case .list:
            let text = $value
            TreatmentOptionPicker(
                title: field.name, options: options,
                selection: .multiple(Binding(
                    get: {
                        TreatmentChoiceLayout.checked(options, current: TreatmentAnswerFormat.items(text.wrappedValue))
                    },
                    set: { chosen in
                        let picked = TreatmentAnswerFormat.items(text.wrappedValue)
                        text.wrappedValue = TreatmentAnswerFormat.join(
                            TreatmentChoiceLayout.choosing(chosen, current: picked, order: options)
                        )
                    }
                )),
                identifier: identifier, listPrefix: "\(identifier).option", addSheetTitle: addSheetTitle,
                onAdd: onAddOption, editing: editing
            )
        }
    }

    private func choiceChips(_ options: [String]) -> some View {
        OptionChipsPicker(
            title: Text(verbatim: field.name), options: options, isSelected: { $0 == value },
            identifier: { "\(identifier).\($0)" },
            onTap: { value = OptionChipsRules.tappedSingle($0, current: value) ?? "" }, manage: chipManage,
            newOption: newOption, showsTitle: showsTitle
        )
    }

    /// Her own options on a long press (D137): her saved words, her template's answers and her fields' choices. A
    /// product is edited on Products, so its chip offers neither.
    private var chipManage: OptionChipsPicker.Manage? {
        guard let editing else { return nil }
        return OptionChipsPicker.Manage(
            canManage: { name in
                guard let target = editing.target(name) else { return false }
                if case .product = target.owner { return false }
                return true
            },
            onRename: { editTarget = editing.target($0) },
            onDelete: { deleteTarget = editing.target($0) }
        )
    }

    private func multiChoiceChips(_ options: [String]) -> some View {
        let picked = TreatmentAnswerFormat.items(value)
        return OptionChipsPicker(
            title: Text(verbatim: field.name), options: options, isSelected: { picked.contains($0) },
            identifier: { "\(identifier).\($0)" },
            onTap: { value = TreatmentAnswerFormat.join(TreatmentAnswerFormat.toggled($0, in: picked)) },
            manage: chipManage, newOption: newOption, showsTitle: showsTitle
        )
    }

    private var yesNoInput: some View {
        OptionChipsPicker(
            title: Text(verbatim: field.name), options: [RecordFieldEntry.yes, RecordFieldEntry.no],
            isSelected: { $0 == value },
            label: { $0 == RecordFieldEntry.yes ? yesText : noText },
            identifier: { "\(identifier).\($0)" },
            onTap: { value = OptionChipsRules.tappedSingle($0, current: value) ?? "" }, showsTitle: showsTitle
        )
    }

    private var yesText: String {
        LocalizedStringResource("health.answer.yes", defaultValue: "Yes").resolved(in: locale)
    }

    private var noText: String { LocalizedStringResource("health.answer.no", defaultValue: "No").resolved(in: locale) }
}
