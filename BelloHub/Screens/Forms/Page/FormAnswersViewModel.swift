//
//  FormAnswersViewModel.swift
//  BelloHub
//

import Foundation
import Observation

/// The answers to one of her forms, with who answered, for the form's page and its list of answers. Opening the list
/// marks nothing as seen: only finishing a review does.
@MainActor
@Observable
final class FormAnswersViewModel {
    enum Filter: String, CaseIterable, Identifiable, Sendable {
        case toSee
        case all

        var id: String { rawValue }
    }

    private(set) var rows: [FormAnswerRow] = []
    private(set) var hasLoaded = false
    private(set) var loadFailed = false
    var filter = Filter.toSee

    let formID: UUID
    private let forms: FormsService
    private let responses: FormResponseService?
    private let clients: (any ClientRepository)?

    init(
        formID: UUID, forms: FormsService, responses: FormResponseService?, clients: (any ClientRepository)?,
        filter: Filter = .toSee
    ) {
        self.formID = formID
        self.forms = forms
        self.responses = responses
        self.clients = clients
        self.filter = filter
    }

    // MARK: - State

    /// Changes when an answer is kept or reviewed anywhere, so the list reads again.
    var revision: Int { responses?.revision ?? 0 }
    var shown: [FormAnswerRow] { rows(for: filter) }
    /// An answer says its version when it is not this one.
    var currentVersion: Int? { forms.form(formID)?.version }

    /// Nil before the answers were read: a count is never a guess.
    func count(_ filter: Filter) -> Int? {
        hasLoaded ? rows(for: filter).count : nil
    }

    // MARK: - Loading

    func reload() {
        Task { await load() }
    }

    func load() async {
        guard let responses, let clients else { return }
        do {
            let found = try await responses.responses(toForm: formID)
            var names: [UUID: String] = [:]
            for id in Set(found.map(\.clientID)) { names[id] = try await clients.client(id: id)?.name }
            rows = found.map { response in
                FormAnswerRow.make(
                    response, clientName: names[response.clientID],
                    form: forms.version(response.version, of: response.formID)
                )
            }
            hasLoaded = true
            loadFailed = false
        } catch {
            loadFailed = true
        }
    }

    // MARK: - Private

    private func rows(for filter: Filter) -> [FormAnswerRow] {
        switch filter {
        case .toSee: rows.filter(\.isNew)
        case .all: rows
        }
    }
}
