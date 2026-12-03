//
//  TreatmentFieldInput.swift
//  BelloHub
//

import SwiftUI

/// The control for one question of the form, chosen by how the field is answered: words, a number with its unit, one or
/// several of her options, yes or no, or the products. Options are always a list with a check (D163, R3), with "New
/// option" at the end and "All options" when there are many. Used by the open field of the visit's line, a field of the
/// client and what an answer is remembered as, so a value is always edited the same way. The answer is the stored
/// string (`TreatmentDraft`). On the form, her own options offer Edit and Delete (`editing`, owner 2026-11-28).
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
    /// "New option": the name and whether to save it for reuse. Nil hides it.
    var onAddOption: ((String, Bool) -> Void)?
    /// A saved word tapped again on a text field: takes its line out.
    var onRemoveOption: ((String) -> Void)?
    /// Who keeps her own options, for Edit and Delete; nil offers neither.
    var editing: TreatmentOptionEditing?
    /// False where the screen shows the field's name above the control; the name stays its accessibility label.
    var showsTitle = true
    /// The open field of the line (D163): no card of its own, and words are written on the writing page.
    var onWrite: (() -> Void)?

    @Environment(\.locale) private var locale
    /// An option's long-press Rename or Delete (D137), run by the same actions as the pushed list's.
    @State private var editTarget: TreatmentOptionTarget?
    @State private var deleteTarget: TreatmentOptionTarget?

    private var isInLine: Bool { onWrite != nil }
    private var identifier: String { "\(idPrefix).field.\(field.key)" }

    var body: some View {
        content
            .modifier(TreatmentOptionActions(editing: editing, editTarget: $editTarget, deleteTarget: $deleteTarget))
    }

    @ViewBuilder
    private var content: some View {
        switch field.input {
        case .text: textInput
        case .number(let unit): numberInput(unit: unit)
        case .choice(let options): choiceList(choices ?? options)
        case .multiChoice(let options): multiChoiceList(choices ?? options)
        case .yesNo: yesNoInput
        case .products: productList
        }
    }

    /// What "New option" suggests as she types: the options this field already offers.
    private var existingOptions: [String] {
        switch field.input {
        case .products: suggestions
        case .choice(let options), .multiChoice(let options): choices ?? options
        default: textSuggestions
        }
    }

    private var newOption: OptionCheckList.NewOption? {
        onAddOption.map { add in
            OptionCheckList.NewOption(
                sheetTitle: Text(verbatim: field.name), existing: existingOptions,
                identifier: "\(identifier).addOption", onAdd: add
            )
        }
    }

    // MARK: - Inputs

    /// A field with quick answers is its list, with the words she writes herself at the end.
    @ViewBuilder
    private var textInput: some View {
        if let onWrite {
            VStack(alignment: .leading, spacing: Spacing.sm) {
                quickAnswers
                WriteMoreBox(text: value, identifier: identifier, action: onWrite)
            }
        } else if field.role == .generic, textSuggestions.isEmpty {
            BelloTextField(
                titleText: Text(verbatim: field.name), text: $value, isSensitive: true, showsTitle: showsTitle,
                identifier: identifier
            )
        } else {
            VStack(alignment: .leading, spacing: Spacing.sm) {
                BelloNoteField(title: Text(verbatim: field.name), text: $value, showsTitle: showsTitle,
                               isSensitive: true, lines: 1...8, identifier: identifier)
                quickAnswers
            }
        }
    }

    /// One answer per line: an answer is on while its line is in the field.
    @ViewBuilder
    private var quickAnswers: some View {
        if let onAddOption {
            let isOn = { (word: String) in
                OptionNameRules.match(word, in: TreatmentAnswerFormat.textLines(value)) != nil
            }
            list(
                textSuggestions, isSelected: isOn, identifier: { "\(identifier).option.\($0)" },
                onTap: { word in isOn(word) ? onRemoveOption?(word) : onAddOption(word, false) },
                all: .multiple(quickAnswerSelection)
            )
        }
    }

    @ViewBuilder
    private func numberInput(unit: String?) -> some View {
        let name = unit.map { "\(field.name) (\($0))" } ?? field.name
        VStack(alignment: .leading, spacing: Spacing.sm) {
            BelloTextField(
                titleText: Text(verbatim: name), text: $value,
                errorMessage: hasError ? "treatmentFlow.form.error.number" : nil, showsTitle: showsTitle,
                identifier: identifier
            )
            .keyboardType(.decimalPad)
            if isInLine {
                NumberStepper(text: $value, unit: unit, name: field.name, identifier: "\(identifier).stepper")
            }
        }
    }

    private func choiceList(_ options: [String]) -> some View {
        list(
            options, isSelected: { $0 == value }, identifier: { "\(identifier).\($0)" },
            onTap: { value = OptionChipsRules.tappedSingle($0, current: value) ?? "" },
            all: .single(Binding(get: { value.isEmpty ? nil : value }, set: { value = $0 ?? "" }))
        )
    }

    private func multiChoiceList(_ options: [String]) -> some View {
        let picked = TreatmentAnswerFormat.items(value)
        return list(
            options, isSelected: { picked.contains($0) }, identifier: { "\(identifier).\($0)" },
            onTap: { value = TreatmentAnswerFormat.join(TreatmentAnswerFormat.toggled($0, in: picked)) },
            all: .multiple(selection(of: options))
        )
    }

    /// Her products, each with how much once it is chosen (`ProductDose`, inside the product's own words).
    private var productList: some View {
        let items = TreatmentAnswerFormat.items(value)
        let names = ProductDose.names(items, known: suggestions)
        let options = TreatmentChoiceLayout.options(suggestions, including: names)
        return list(
            options, isSelected: { OptionNameRules.match($0, in: names) != nil },
            identifier: { "\(identifier).\($0)" },
            onTap: { value = TreatmentAnswerFormat.join(ProductDose.toggling($0, in: items, known: options)) },
            all: .multiple(productSelection(of: options)),
            detail: isInLine ? { AnyView(doseRow($0, items: items, options: options)) } : nil
        )
    }

    private func doseRow(_ name: String, items: [String], options: [String]) -> some View {
        let dose = items.map { ProductDose.parse($0, known: options) }
            .first { OptionNameRules.match($0.name, in: [name]) != nil } ?? ProductDose(name: name)
        return ProductDoseRow(dose: dose, identifier: "\(identifier).dose.\(name)") { changed in
            value = TreatmentAnswerFormat.join(
                ProductDose.replacing(changed, in: items, known: options, locale: locale)
            )
        }
    }

    private var yesNoInput: some View {
        OptionCheckList(
            title: Text(verbatim: field.name), options: [RecordFieldEntry.yes, RecordFieldEntry.no],
            isSelected: { $0 == value },
            label: { $0 == RecordFieldEntry.yes ? yesText : noText },
            identifier: { "\(identifier).\($0)" },
            onTap: { value = OptionChipsRules.tappedSingle($0, current: value) ?? "" }, showsTitle: showsTitle,
            isCard: !isInLine
        )
    }

    // MARK: - The list

    /// The options in place, and the whole list behind "All options" when there are many.
    private func list(
        _ options: [String], isSelected: @escaping (String) -> Bool, identifier id: @escaping (String) -> String,
        onTap: @escaping (String) -> Void, all: ChoiceSelection<String>, detail: ((String) -> AnyView?)? = nil
    ) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            OptionCheckList(
                title: Text(verbatim: field.name),
                options: TreatmentChoiceLayout.inPlace(options, isChosen: isSelected), isSelected: isSelected,
                identifier: id, onTap: onTap, manage: manage, newOption: newOption, showsTitle: showsTitle,
                isCard: !isInLine, detail: detail
            )
            if options.count > TreatmentChoiceLayout.inPlaceLimit { allOptions(options, selection: all) }
        }
    }

    private func allOptions(_ options: [String], selection: ChoiceSelection<String>) -> some View {
        NavigationLink {
            TreatmentOptionList(
                title: field.name, options: options, selection: selection, idPrefix: "\(identifier).all",
                addSheetTitle: Text(verbatim: field.name), onAdd: onAddOption, editing: editing
            )
        } label: {
            AllOptionsLabel(count: options.count)
        }
        .buttonStyle(.belloRow)
        .accessibilityIdentifier("\(identifier).options")
    }

    /// Her own options on a long press (D137): her saved words, her template's answers, her fields' choices and her
    /// products.
    private var manage: OptionCheckList.Manage? {
        guard let editing else { return nil }
        return OptionCheckList.Manage(
            canManage: { editing.target($0) != nil },
            onRename: { editTarget = editing.target($0) },
            onDelete: { deleteTarget = editing.target($0) }
        )
    }

    // MARK: - Selections of the pushed list

    /// A check writes the answer's line, a cleared one takes it out.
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

    private func selection(of options: [String]) -> Binding<Set<String>> {
        let text = $value
        return Binding(
            get: { TreatmentChoiceLayout.checked(options, current: TreatmentAnswerFormat.items(text.wrappedValue)) },
            set: { chosen in
                let picked = TreatmentAnswerFormat.items(text.wrappedValue)
                text.wrappedValue = TreatmentAnswerFormat.join(
                    TreatmentChoiceLayout.choosing(chosen, current: picked, order: options)
                )
            }
        )
    }

    /// A product keeps its amount while its check changes around it.
    private func productSelection(of options: [String]) -> Binding<Set<String>> {
        let text = $value
        return Binding(
            get: {
                let names = ProductDose.names(TreatmentAnswerFormat.items(text.wrappedValue), known: options)
                return TreatmentChoiceLayout.checked(options, current: names)
            },
            set: { chosen in
                let items = TreatmentAnswerFormat.items(text.wrappedValue)
                let names = ProductDose.names(items, known: options)
                let before = TreatmentChoiceLayout.checked(options, current: names)
                let changed = chosen.symmetricDifference(before)
                text.wrappedValue = TreatmentAnswerFormat.join(options.filter(changed.contains).reduce(items) {
                    ProductDose.toggling($1, in: $0, known: options)
                })
            }
        )
    }

    private var yesText: String {
        LocalizedStringResource("health.answer.yes", defaultValue: "Yes").resolved(in: locale)
    }

    private var noText: String { LocalizedStringResource("health.answer.no", defaultValue: "No").resolved(in: locale) }
}

#Preview {
    @Previewable @State var value = ""
    TreatmentFieldInput(
        field: TreatmentFormField(key: "skin", name: "Skin type", input: .choice(["Dry", "Oily"]), role: .generic),
        value: $value
    )
    .padding()
}
