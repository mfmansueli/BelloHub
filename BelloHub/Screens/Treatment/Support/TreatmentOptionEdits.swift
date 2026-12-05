//
//  TreatmentOptionEdits.swift
//  BelloHub
//

import Foundation

/// The rules of Edit and Delete on the visit form's lists (owner, 2026-11-28): who keeps each of her options, and what
/// happens to this visit's answer when one changes where it is kept. A deleted option leaves the answer (the item of a
/// list, the single choice, the line of a written field); a renamed one is renamed in it. The same option is the same
/// name with other spaces or letter case (`OptionNameRules`). Pure.
enum TreatmentOptionEdits {
    // MARK: - Owners

    /// Who keeps each option a list of `field` can show, by `OptionNameRules.key`: her products on the products row,
    /// the choices of one of her own fields, and on a written field her template's answers (when the field is in her
    /// template) and then her saved words of that kind. The first owner of a name wins, as the list shows it once.
    static func owners(
        of field: TreatmentFormField, products: [Product], setting: RecordFieldSetting?, saved: [SavedOption]
    ) -> [String: TreatmentOptionOwner] {
        var owners: [String: TreatmentOptionOwner] = [:]
        func claim(_ name: String, _ owner: TreatmentOptionOwner) {
            let key = OptionNameRules.key(name)
            if !key.isEmpty, owners[key] == nil { owners[key] = owner }
        }
        switch field.input {
        case .products:
            products.forEach { claim($0.name, .product($0)) }
        case .choice, .multiChoice:
            if let setting, setting.isCustom { setting.options.forEach { claim($0, .choice(setting)) } }
        case .text:
            if let setting, setting.kind == .text { field.tags.forEach { claim($0, .answer(setting)) } }
            saved.forEach { claim($0.name, .saved($0)) }
        case .number, .yesNo:
            break
        }
        return owners
    }

    // MARK: - The answer

    /// `value` without `name`: the item of a products or multi-choice answer, the single choice, or the line of a
    /// written field. What she typed around it stays.
    static func removing(_ name: String, from value: String, input: TreatmentFormField.Input) -> String {
        switch input {
        case .products:
            TreatmentAnswerFormat.join(TreatmentAnswerFormat.items(value).filter { item in
                OptionNameRules.match(ProductDose.parse(item, known: [name]).name, in: [name]) == nil
            })
        case .multiChoice:
            TreatmentAnswerFormat.join(removing(name, from: TreatmentAnswerFormat.items(value)))
        case .choice:
            OptionNameRules.match(name, in: [value]) == nil ? value : ""
        case .text, .number, .yesNo:
            removing(name, from: value.components(separatedBy: .newlines)).joined(separator: "\n")
        }
    }

    /// `value` with `old` written as `new` where it stands.
    static func renaming(_ old: String, to new: String, in value: String, input: TreatmentFormField.Input) -> String {
        switch input {
        case .products:
            TreatmentAnswerFormat.join(renamingProduct(old, to: new, in: TreatmentAnswerFormat.items(value)))
        case .multiChoice:
            TreatmentAnswerFormat.join(renaming(old, to: new, in: TreatmentAnswerFormat.items(value)))
        case .choice:
            OptionNameRules.match(old, in: [value]) == nil ? value : new
        case .text, .number, .yesNo:
            renaming(old, to: new, in: value.components(separatedBy: .newlines)).joined(separator: "\n")
        }
    }

    /// The products answer after her product list changed from `before` to `after` (the product sheet saved or
    /// deleted one, or a product was deleted from the list): a product that is gone leaves it, a renamed one is renamed
    /// in it. Products are told apart by id, so a rename is never read as a delete.
    static func following(products before: [Product], to after: [Product], in value: String) -> String {
        let current = Dictionary(after.map { ($0.id, $0.name) }, uniquingKeysWith: { first, _ in first })
        var result = value
        for product in before {
            if let name = current[product.id] {
                if name != product.name { result = renaming(product.name, to: name, in: result, input: .products) }
            } else {
                result = removing(product.name, from: result, input: .products)
            }
        }
        return result
    }

    // MARK: - Lists

    /// `renaming` that keeps how much was used ("Serum, 2 ml" to "Night serum, 2 ml").
    private static func renamingProduct(_ old: String, to new: String, in items: [String]) -> [String] {
        let doses = items.map { ProductDose.parse($0, known: [old, new]) }
        let hasNew = OptionNameRules.key(old) != OptionNameRules.key(new)
            && OptionNameRules.match(new, in: doses.map(\.name)) != nil
        return zip(items, doses).compactMap { item, dose in
            guard OptionNameRules.match(old, in: [dose.name]) != nil else { return item }
            if hasNew { return nil }
            guard dose.amount != nil, let end = item.range(of: ", ", options: .backwards) else { return new }
            return new + item[end.lowerBound...]
        }
    }

    /// `items` without `name`, the others in their order.
    static func removing(_ name: String, from items: [String]) -> [String] {
        items.filter { OptionNameRules.match(name, in: [$0]) == nil }
    }

    /// `items` with `old` written as `new` in its place; when `new` is already there, `old` just goes.
    static func renaming(_ old: String, to new: String, in items: [String]) -> [String] {
        let hasNew = OptionNameRules.key(old) != OptionNameRules.key(new)
            && OptionNameRules.match(new, in: items) != nil
        return items.compactMap { item in
            guard OptionNameRules.match(old, in: [item]) != nil else { return item }
            return hasNew ? nil : new
        }
    }
}
