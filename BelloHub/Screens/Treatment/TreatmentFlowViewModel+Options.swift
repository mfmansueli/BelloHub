//
//  TreatmentFlowViewModel+Options.swift
//  BelloHub
//

import Foundation

/// Quick answers and "+ Add" on the visit form: the answers her profession uses (from the catalog, or her template once
/// she added her own) one tap away on every written field, and a technique, a product, a reaction, an aftercare line or
/// a choice of one of her fields created without leaving the visit. "Use only this time" writes it into this record;
/// "Save to reuse" also keeps it in its own list (techniques, reactions and aftercare in her saved options, products in
/// her product list, a field's answers and choices in her template). The same name with other spaces or letter case is
/// the existing one, never a second (`OptionNameRules`). A save for reuse that fails says so (`Failure.reuse`,
/// WORK-19): the answer stays in this visit, only the list did not keep it.
extension TreatmentFlowViewModel {
    /// The quick answers a written field offers: one list per thing (D292). A field of her template offers its own
    /// (`field.tags`); the reaction and the aftercare offer her saved words, plus her profession's until she changed
    /// that list in What to record (`ThingSuggestionRules`).
    /// Words she added for this visit only lead the list (D297).
    func quickTags(for field: TreatmentFormField) -> [String] {
        let suggested = suggestedTags(for: field)
        let mine = (newWords.words[field.key] ?? []).filter { OptionNameRules.match($0, in: suggested) == nil }
        return mine + suggested
    }

    /// The field's one list of suggestions, without this visit's own words.
    private func suggestedTags(for field: TreatmentFormField) -> [String] {
        guard let context = savedContext(for: field) else { return field.tags }
        let saved = options?.options(in: context, includingArchived: true) ?? []
        return ThingSuggestionRules.active(
            saved: saved, professionWords: field.tags, isOwned: profile.template?.owns(context) ?? false
        )
    }

    /// Her product list first, then the products and actives her profession uses most.
    func productSuggestions(for field: TreatmentFormField) -> [String] {
        OptionNameRules.unique(productNames + field.tags)
    }

    /// A quick answer tapped, or one she typed with "+ Add": written on its own line, after what is there. "Save to
    /// reuse" keeps it for next time: in her saved techniques, reactions or aftercare, or in the field's own answers
    /// in her template (starting from the profession's, so none of those is lost).
    func addTag(_ name: String, save: Bool, field: TreatmentFormField) {
        let current = draft.value(for: field.key)
        if OptionNameRules.match(name, in: TreatmentAnswerFormat.textLines(current)) == nil {
            set(current.isEmpty ? name : current + "\n" + name, for: field.key)
        }
        guard save else {
            if OptionNameRules.match(name, in: quickTags(for: field)) == nil {
                newWords.words[field.key, default: []].append(name)
            }
            offer(name, field: field, among: suggestedTags(for: field))
            return
        }
        if let context = savedContext(for: field) {
            guard let options else {
                // W46: her saved options are not reachable here; this used to do nothing.
                toasts.show(TreatmentToast.reuseFailed, kind: .problem)
                return
            }
            Task {
                do {
                    try await options.add(name, to: context)
                    toasts.show(TreatmentToast.savedForNextTime)
                } catch {
                    failure = .reuse(name)
                }
            }
        } else {
            saveTagInTemplate(name, field: field)
        }
    }

    /// "Save to suggestions" under a new word (MR-C16): the word joins the thing's one list, then the offer goes.
    func saveOfferedSuggestion() {
        guard let offer = newWords.offer,
              let field = fields.first(where: { $0.key == offer.fieldKey }) else { return }
        newWords.offer = nil
        switch field.input {
        case .products: addProduct(offer.word, save: true, fieldKey: field.key)
        case .choice, .multiChoice: addChoice(offer.word, save: true, field: field)
        default: addTag(offer.word, save: true, field: field)
        }
    }

    /// Offers a word that the field does not suggest yet; one offer at a time, the newest.
    private func offer(_ name: String, field: TreatmentFormField, among suggestions: [String]) {
        guard OptionNameRules.match(name, in: suggestions) == nil else { return }
        newWords.offer = VisitNewWords.Offer(fieldKey: field.key, word: name)
    }

    /// A quick answer tapped again: its line leaves the field; what she typed around it stays.
    func removeTag(_ name: String, field: TreatmentFormField) {
        set(TreatmentOptionEdits.removing(name, from: draft.value(for: field.key), input: .text), for: field.key)
    }

    /// Adds a product to the products field, and to her product list when she saves it.
    func addProduct(_ name: String, save: Bool, fieldKey: String) {
        set(TreatmentAnswerFormat.join(TreatmentAnswerFormat.adding(name, to: draft.lines(for: fieldKey))),
            for: fieldKey)
        if !save, let field = fields.first(where: { $0.key == fieldKey }) {
            offer(name, field: field, among: productSuggestions(for: field))
        }
        guard save, OptionNameRules.match(name, in: productNames) == nil, let repository else { return }
        productNames.append(name)
        Task {
            do {
                let existing = try await repository.products()
                let product = Product(name: name, position: PositionRules.next(after: existing))
                try await repository.save(product)
                products.append(product)
                toasts.show(TreatmentToast.savedForNextTime)
            } catch {
                productNames.removeAll { $0 == name }
                failure = .reuse(name)
            }
        }
    }

    /// Picks a choice she typed for one of her fields; saving adds it to the field's options in her template.
    func addChoice(_ name: String, save: Bool, field: TreatmentFormField) {
        switch field.input {
        case .multiChoice:
            let picked = TreatmentAnswerFormat.items(draft.value(for: field.key))
            set(TreatmentAnswerFormat.join(TreatmentAnswerFormat.adding(name, to: picked)), for: field.key)
        default:
            set(name, for: field.key)
        }
        if !save, case .choice(let own) = field.input { offer(name, field: field, among: own) }
        if !save, case .multiChoice(let own) = field.input { offer(name, field: field, among: own) }
        guard save, var template = profile.template,
              let index = template.fields.firstIndex(where: { $0.key == field.key }),
              OptionNameRules.match(name, in: template.fields[index].options) == nil else { return }
        template.fields[index].options.append(name)
        template.updatedAt = now()
        saveTemplate(template, keeping: name)
    }

    /// Where a saved answer of this field lives when it is not her template's: the reaction and aftercare every visit
    /// has. The technique is a field of her template, so its words live there (item 19, D292).
    func savedContext(for field: TreatmentFormField) -> OptionContext? {
        switch field.role {
        case .reaction: .reaction
        case .aftercare where field.key == TreatmentFormField.aftercareKey: .aftercare
        default: nil
        }
    }

    private func saveTagInTemplate(_ name: String, field: TreatmentFormField) {
        guard var template = profile.template,
              let index = template.fields.firstIndex(where: { $0.key == field.key }) else { return }
        let current = template.fields[index].options.isEmpty ? field.tags : template.fields[index].options
        guard OptionNameRules.match(name, in: current) == nil else { return }
        template.fields[index].options = current + [name]
        template.updatedAt = now()
        saveTemplate(template, keeping: name)
    }

    private func saveTemplate(_ template: RecordTemplate, keeping name: String) {
        Task {
            do {
                try await profile.saveTemplate(template)
                buildFieldsKeepingAnswers()
                toasts.show(TreatmentToast.savedForNextTime)
            } catch {
                failure = .reuse(name)
            }
        }
    }

    /// The choices a field offers: her template's, plus a value written on this record that is not among them (one
    /// she used only this time), so the chip shows as chosen.
    func choices(for field: TreatmentFormField) -> [String] {
        let base: [String] = switch field.input {
        case .choice(let options), .multiChoice(let options): options
        default: []
        }
        let used = TreatmentAnswerFormat.items(draft.value(for: field.key))
        // A word new on this visit leads the list, so what she just added is in sight, not behind "All options".
        return used.filter { OptionNameRules.match($0, in: base) == nil } + base
    }
}
