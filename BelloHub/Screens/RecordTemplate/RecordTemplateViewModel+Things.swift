//
//  RecordTemplateViewModel+Things.swift
//  BelloHub
//

import Foundation

// MARK: - What to record: one row per thing (More canvas items 19 to 26, D292-D296)

extension RecordTemplateViewModel {
    /// The things of one moment that the record asks, in the order the record and Register visit show them. About
    /// the client: the app's four lists, her fields, the important note. After the visit: the profession's fields and
    /// hers, then observations, reaction, aftercare (unless her profession has its own) and when to come back.
    func rows(for place: RecordFieldPlace, profession: ProfessionID) -> [RecordThing] {
        let fields = fieldsOf(place, profession: profession).filter(\.isOn).map(RecordThing.field)
        let builtIns = BuiltInThing.things(in: place)
            .filter { shows($0, profession: profession) && template.asksThing($0.rawValue) }
        switch place {
        case .client:
            let lists = builtIns.filter { $0 != .importantNote }.map(RecordThing.builtIn)
            return lists + fields + (builtIns.contains(.importantNote) ? [.builtIn(.importantNote)] : [])
        case .visit:
            return fields + builtIns.map(RecordThing.builtIn)
        }
    }

    /// The fields and the app's own things of one moment she switched off ("Off", at the end): what records hold for
    /// them stays.
    func switchedOffRows(for place: RecordFieldPlace, profession: ProfessionID) -> [RecordThing] {
        let things = BuiltInThing.things(in: place)
            .filter { shows($0, profession: profession) && !template.asksThing($0.rawValue) }
        return fieldsOf(place, profession: profession).filter { !$0.isOn }.map(RecordThing.field)
            + things.map(RecordThing.builtIn)
    }
    /// One of the app's own things of the visit switched off or on again (D336): the visit form follows at once; what
    /// records hold stays.
    func setThing(_ thing: BuiltInThing, on: Bool) {
        guard thing.canSwitchOff else { return }
        change(saying: (on ? RecordTemplateToast.fieldOn : .fieldOff).message) { [now] in
            RecordTemplateEditor.settingThing(thing.rawValue, on: on, in: $0, now: now())
        }
    }

    /// The name of a row, in the interface language.
    func name(of thing: RecordThing) -> String {
        switch thing {
        case .field(let field): name(of: field)
        case .builtIn(let builtIn): builtIn.name.resolved(in: InterfaceLocale.current)
        }
    }

    /// The parts of a row's status line.
    func details(of thing: RecordThing) -> [FieldDetail] {
        switch thing {
        case .field(let field): details(of: field)
        case .builtIn(let builtIn): FieldDetail.parts(of: builtIn, suggestionCount: suggestions(of: builtIn).count)
        }
    }

    /// The products she keeps, listed first in the products field's suggestions (MR-S1).
    var productCount: Int { products?.products.count ?? 0 }

    /// Whether a field is the products field of its profession (`TreatmentFormFields.role`).
    func isProducts(_ field: RecordFieldSetting) -> Bool {
        TreatmentFormFields.role(forKey: field.key) == .products
    }

    // MARK: - The app's own lists

    /// The words a built-in thing offers now (`ThingSuggestionRules.active`).
    func suggestions(of thing: BuiltInThing) -> [String] {
        guard let list = thing.list else { return [] }
        return ThingSuggestionRules.active(
            saved: options?.options(in: list, includingArchived: true) ?? [],
            professionWords: professionWords(of: thing),
            isOwned: template.owns(list)
        )
    }

    /// Its archived words, at the end of its sheet.
    func archivedSuggestions(of thing: BuiltInThing) -> [String] {
        guard let list = thing.list else { return [] }
        return ThingSuggestionRules.archived(saved: options?.options(in: list, includingArchived: true) ?? [])
    }

    /// Her professions' words for the reaction or the aftercare, each once.
    func professionWords(of thing: BuiltInThing) -> [String] {
        let tags = TreatmentFormFields.visitTags(professions: professions, catalog: catalog)
        switch thing {
        case .reaction: return tags.reaction
        case .aftercare: return tags.aftercare
        default: return []
        }
    }

    /// Whether the sheet offers "Restore your profession's suggestions": a list of hers that started from them.
    func canRestore(_ thing: BuiltInThing) -> Bool {
        guard thing.hasProfessionWords, let list = thing.list else { return false }
        return template.owns(list) && !professionWords(of: thing).isEmpty
    }

    /// "Salvar" in a built-in thing's sheet: the list becomes `active` then `archived`, and a list that started
    /// from the profession's words is hers from now on. Returns whether the vault has it; on a failure the sheet stays
    /// open and says so (MR-C14, recordField.error.save: it saves on this iPhone, so the line never blames the
    /// connection).
    func saveSuggestions(of thing: BuiltInThing, active: [String], archived: [String]) async -> Bool {
        guard let list = thing.list, let options else { return false }
        do {
            try await options.replaceList(list, active: active, archived: archived)
        } catch {
            return false
        }
        if thing.hasProfessionWords, !(await setOwned(list, true)) { return false }
        toasts?.showOnReturn(RecordTemplateToast.answersSaved.message)
        return true
    }

    /// "Restore your profession's suggestions" on the reaction or the aftercare: her words go, the profession's come
    /// back. Records keep the words they were written with.
    func restoreSuggestions(of thing: BuiltInThing) async -> Bool {
        guard let list = thing.list, let options else { return false }
        do {
            try await options.replaceList(list, active: [], archived: [])
        } catch {
            return false
        }
        guard await setOwned(list, false) else { return false }
        toasts?.showOnReturn(RecordTemplateToast.answersRestored.message)
        return true
    }

    // MARK: - Usage

    /// How many records (or clients) use each word, for "Used on N records"; empty while not known. Her clients and
    /// records are read once per screen.
    func usage(of words: [String], in source: SuggestionUsage.Source) async -> [String: Int] {
        if usageData == nil, let usageSource {
            do {
                let clients = try await usageSource.allClients()
                var records: [TreatmentRecord] = []
                for client in clients { records += try await usageSource.records(for: client.id) }
                usageData = (records, clients)
            } catch {
                return [:]
            }
        }
        guard let usageData else { return [:] }
        return SuggestionUsage.counts(of: words, in: source, records: usageData.records, clients: usageData.clients)
    }

    // MARK: - First time

    /// The one line on the first visit (MR-C12): her template is still what her profession brings.
    var isFirstTime: Bool {
        RecordTemplateEditor.isUntouched(template, professions: professions, catalog: catalog)
            && (options?.options.isEmpty ?? true)
    }

    // MARK: - Private

    private func fieldsOf(_ place: RecordFieldPlace, profession: ProfessionID) -> [RecordFieldSetting] {
        place == .visit ? template.visitFields(for: profession) : template.clientFields(for: profession)
    }

    /// The aftercare the app adds is left out when her profession has an aftercare field of its own, as the visit
    /// form does (`TreatmentFormFields.withVisitFields`).
    private func shows(_ thing: BuiltInThing, profession: ProfessionID) -> Bool {
        guard thing == .aftercare else { return true }
        return !template.visitFields(for: profession).contains {
            $0.isOn && TreatmentFormFields.role(forKey: $0.key) == .aftercare
        }
    }
}
