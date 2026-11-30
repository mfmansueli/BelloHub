//
//  SavedAnswersViewModel.swift
//  BelloHub
//

import Foundation
import Observation

/// State and actions of "Respostas salvas" (D130): the lists, and inside one list add, rename, reorder, archive,
/// restore and delete, with how many records use each answer. A field's answers live in her record template
/// (`FieldAnswerRules`, saved through `ProfileService`); the saved-word lists live in `OptionCatalogService`. Records
/// and clients keep their words whatever happens here. A change that could not be saved is said in one alert.
@MainActor
@Observable
final class SavedAnswersViewModel {
    /// A change that could not be saved (a duplicate, an empty name, the vault), shown in an alert.
    var errorMessage: String?
    /// How many records (or clients) use each answer of the list last counted; nil while not known.
    private(set) var usage: [String: Int]?
    private(set) var isLoading = false

    private let profile: ProfileService
    private let options: OptionCatalogService
    private let records: (any ClientRepository & TreatmentRepository)?
    private let toasts: ToastService?
    private(set) var catalog: ProfessionCatalog
    private let now: @Sendable () -> Date

    init(
        profile: ProfileService, options: OptionCatalogService, catalog: ProfessionCatalog,
        records: (any ClientRepository & TreatmentRepository)? = nil, toasts: ToastService? = nil,
        now: @escaping @Sendable () -> Date = { Date() }
    ) {
        self.profile = profile
        self.options = options
        self.catalog = catalog
        self.records = records
        self.toasts = toasts
        self.now = now
    }

    // MARK: - Reading

    /// The template with what the catalog adds, so the profession's fields and their answers are all there.
    var template: RecordTemplate {
        RecordTemplate.completed(profile.template, professions: professions, catalog: catalog, now: now())
    }

    var professions: [ProfessionID] { profile.profile?.professions ?? [] }

    func lists(in group: SavedAnswerList.Group) -> [SavedAnswerList] {
        let template = template
        return SavedAnswerGroups.lists(in: group, template: template, professions: professions) { [catalog] field in
            FieldAnswerRules.active(field, catalogTags: Self.tags(of: field, in: catalog))
        }
    }

    /// The list's name: the field's (hers or the catalog's) or the saved-word list's.
    func name(of list: SavedAnswerList) -> String {
        switch list {
        case .saved(let context): String(interface: context.title)
        case .field(let profession, let key):
            field(profession, key).map(fieldName) ?? key
        }
    }

    /// The profession's name, shown under a field's list when she has more than one profession.
    func professionName(of list: SavedAnswerList) -> String? {
        guard professions.count > 1, case .field(let profession, _) = list else { return nil }
        return catalog.entry(for: profession)?.name
    }

    func active(in list: SavedAnswerList) -> [String] {
        switch list {
        case .saved(let context): options.options(in: context).map(\.name)
        case .field(let profession, let key):
            field(profession, key).map { FieldAnswerRules.active($0, catalogTags: Self.tags(of: $0, in: catalog)) }
                ?? []
        }
    }

    func archived(in list: SavedAnswerList) -> [String] {
        switch list {
        case .saved(let context):
            options.options(in: context, includingArchived: true).filter(\.isArchived).map(\.name)
        case .field(let profession, let key): field(profession, key)?.archivedOptions ?? []
        }
    }

    /// Whether an answer can leave the list: a choice field keeps at least two to pick from.
    func canRemove(from list: SavedAnswerList) -> Bool {
        guard case .field(let profession, let key) = list, let field = field(profession, key),
              field.kind.hasOptions else { return true }
        return active(in: list).count > RecordTemplateEditor.minimumOptions
    }

    // MARK: - Loading

    func load() async {
        await options.loadIfNeeded()
        try? await profile.reloadTemplate()
    }

    /// Counts how many records use each answer of `list` (one read of her clients and their records).
    func loadUsage(of list: SavedAnswerList) async {
        guard let records, !isLoading else { return }
        isLoading = true
        defer { isLoading = false }
        do {
            let clients = try await records.allClients()
            var all: [TreatmentRecord] = []
            if !list.countsClients {
                for client in clients { all += try await records.records(for: client.id) }
            }
            let answers = active(in: list) + archived(in: list)
            usage = AnswerUsage.counts(of: answers, in: list, records: all, clients: clients)
        } catch {
            usage = nil
        }
    }

    func uses(of answer: String) -> Int? { usage?[answer] }

    // MARK: - Changes

    @discardableResult
    func add(_ name: String, to list: SavedAnswerList) async -> Bool {
        switch list {
        case .saved(let context):
            return await perform { [options] in _ = try await options.add(name, to: context) }
        case .field(let profession, let key):
            return await changeField(profession, key) { template, tags, now in
                FieldAnswerRules.adding(
                    name, to: .init(profession: profession, key: key, catalogTags: tags), in: template, now: now
                )
            }
        }
    }

    @discardableResult
    func rename(_ old: String, to name: String, in list: SavedAnswerList) async -> Bool {
        switch list {
        case .saved(let context):
            guard let option = option(old, in: context) else { return false }
            return await perform { [options] in try await options.rename(option.id, to: name) }
        case .field(let profession, let key):
            let saved = await changeField(profession, key) { template, tags, now in
                FieldAnswerRules.renaming(
                    old, to: name, of: .init(profession: profession, key: key, catalogTags: tags), in: template,
                    now: now
                )
            }
            if saved { toasts?.show(Self.savedText) }
            return saved
        }
    }

    func move(in list: SavedAnswerList, from source: IndexSet, to destination: Int) {
        Task {
            switch list {
            case .saved(let context):
                await perform { [options] in try await options.move(in: context, from: source, to: destination) }
            case .field(let profession, let key):
                await changeField(profession, key) { template, tags, now in
                    FieldAnswerRules.moving(
                        in: .init(profession: profession, key: key, catalogTags: tags), from: source,
                        to: destination, template: template, now: now
                    )
                }
            }
        }
    }

    /// The answer stops being offered and waits under "Arquivadas". Confirmed first, so no Undo.
    @discardableResult
    func archive(_ answer: String, in list: SavedAnswerList) async -> Bool {
        let done: Bool
        switch list {
        case .saved(let context):
            guard let option = option(answer, in: context) else { return false }
            done = await perform { [options] in try await options.setArchived(option.id, true) }
        case .field(let profession, let key):
            done = await changeField(profession, key) { template, tags, now in
                FieldAnswerRules.archiving(
                    answer, of: .init(profession: profession, key: key, catalogTags: tags), in: template, now: now
                )
            }
        }
        if done { toasts?.show(PersonalizationViewModel.archivedText) }
        return done
    }

    @discardableResult
    func restore(_ answer: String, in list: SavedAnswerList) async -> Bool {
        switch list {
        case .saved(let context):
            guard let option = option(answer, in: context) else { return false }
            return await perform { [options] in try await options.setArchived(option.id, false) }
        case .field(let profession, let key):
            return await changeField(profession, key) { template, tags, now in
                FieldAnswerRules.restoring(
                    answer, of: .init(profession: profession, key: key, catalogTags: tags), in: template, now: now
                )
            }
        }
    }

    /// Deletes the answer from the list; what was written with it stays. Confirmed first, so no Undo.
    @discardableResult
    func delete(_ answer: String, in list: SavedAnswerList) async -> Bool {
        let done: Bool
        switch list {
        case .saved(let context):
            guard let option = option(answer, in: context) else { return false }
            done = await perform { [options] in try await options.delete(option.id) }
        case .field(let profession, let key):
            done = await changeField(profession, key) { template, tags, now in
                FieldAnswerRules.deleting(
                    answer, of: .init(profession: profession, key: key, catalogTags: tags), in: template, now: now
                )
            }
        }
        if done { toasts?.show(PersonalizationViewModel.deletedText) }
        return done
    }

    // MARK: - Private

    private func field(_ profession: ProfessionID, _ key: String) -> RecordFieldSetting? {
        template.fields.first { $0.profession == profession && $0.key == key }
    }

    private func fieldName(_ field: RecordFieldSetting) -> String {
        field.customName ?? catalog.entry(for: field.profession)?.fields.first { $0.key == field.key }?.name
            ?? field.key
    }

    private static func tags(of field: RecordFieldSetting, in catalog: ProfessionCatalog) -> [String] {
        catalog.entry(for: field.profession)?.fields.first { $0.key == field.key }?.tags ?? []
    }

    private func option(_ name: String, in context: OptionContext) -> SavedOption? {
        options.options(in: context, includingArchived: true).first { $0.name == name }
    }

    /// Applies a rule to the template and saves it. A refusal or a failed write is said in the alert.
    @discardableResult
    private func changeField(
        _ profession: ProfessionID, _ key: String,
        _ rule: (RecordTemplate, [String], Date) -> Result<RecordTemplate, FieldAnswerRules.Problem>
    ) async -> Bool {
        let current = template
        let tags = field(profession, key).map { Self.tags(of: $0, in: catalog) } ?? []
        switch rule(current, tags, now()) {
        case .failure(let problem):
            errorMessage = Self.message(for: problem)
            return false
        case .success(let updated):
            guard updated != current else { return true }
            do {
                try await profile.saveTemplate(updated)
                return true
            } catch {
                errorMessage = String(interface: LocalizedStringResource("personalization.error.save"))
                return false
            }
        }
    }

    /// Runs a change of a saved-word list and says plainly when it could not be saved.
    @discardableResult
    private func perform(_ change: () async throws -> Void) async -> Bool {
        do {
            try await change()
            return true
        } catch OptionCatalogService.Problem.duplicate(let existing) {
            errorMessage = Self.message(for: .duplicate(existing))
        } catch {
            errorMessage = String(interface: LocalizedStringResource("personalization.error.save"))
        }
        return false
    }

    static func message(for problem: FieldAnswerRules.Problem) -> String {
        switch problem {
        case .duplicate(let existing):
            String(interface: LocalizedStringResource(
                "personalization.error.duplicate", defaultValue: "“\(existing)” is already in this list."
            ))
        case .tooFew:
            String(interface: LocalizedStringResource(
                "savedAnswers.error.tooFew", defaultValue: "A field with options keeps at least two."
            ))
        case .tooMany: String(interface: LocalizedStringResource("fieldEditor.error.tooManyOptions"))
        case .tooLong: String(interface: LocalizedStringResource("fieldEditor.error.optionTooLong"))
        case .empty, .notFound: String(interface: LocalizedStringResource("personalization.error.save"))
        }
    }

    static var savedText: String {
        String(interface: LocalizedStringResource("toast.savedAnswers.saved", defaultValue: "Saved"))
    }
}
