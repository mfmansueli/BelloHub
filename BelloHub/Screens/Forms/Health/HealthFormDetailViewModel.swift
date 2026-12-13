//
//  HealthFormDetailViewModel.swift
//  BelloHub
//

import Foundation
import Observation

/// The health form's detail (A19-detalhe): the version she asks today, Send, and "Questions you ask" one step in.
/// Sending it is free on every plan (D163). "Fill in here" waits for the in-person client mode (P4).
@MainActor
@Observable
final class HealthFormDetailViewModel {
    // MARK: - State

    /// The template she asks today; nil until it is read, or when it could not be.
    private(set) var template: HealthFormTemplate?
    /// The catalog's words of the questions, read with the template: "See it as the client does" needs both.
    private(set) var catalog: HealthFormCatalog?
    private(set) var isLoading = false
    private(set) var hasLoaded = false
    /// Clients whose last health form is due for an update (#32); nil until read.
    private(set) var toUpdate: Int?
    let host: FormsHost

    private let health: (any HealthRepository)?
    private let links: FormLinkService?
    private let professions: @MainActor () -> [ProfessionID]
    private let localization: AppLocalization
    private let catalogProvider: any HealthFormCatalogProviding
    private let now: @Sendable () -> Date

    init(
        forms: FormsService,
        health: (any HealthRepository)?,
        links: FormLinkService? = nil,
        professions: @escaping @MainActor () -> [ProfessionID],
        localization: AppLocalization,
        catalogProvider: any HealthFormCatalogProviding = BundleHealthFormCatalogProvider(),
        now: @escaping @Sendable () -> Date = { Date() }
    ) {
        host = FormsHost(forms: forms)
        self.health = health
        self.links = links
        self.professions = professions
        self.localization = localization
        self.catalogProvider = catalogProvider
        self.now = now
    }

    var version: Int? { template?.version }

    /// Answered, waiting and expired health-form links (A19-detalhe), and the clients whose form is due for an update
    /// (#32, D309); nil until the links were read.
    var usage: FormUsage? {
        guard let links, links.hasLoaded else { return nil }
        let states = links.links.filter(\.target.isHealth).map(links.state(of:))
        var usage = FormUsage.make(kind: nil, answers: nil, linkStates: states)
        usage.toUpdate = toUpdate
        return usage
    }

    /// Reads every client's health forms and papers once per load; nil when the vault could not be read.
    private func countToUpdate(_ health: any HealthRepository) async -> Int? {
        guard let clients = try? await health.allClients() else { return nil }
        var read: [HealthFormsToUpdate.Client] = []
        for client in clients {
            let forms = (try? await health.healthForms(for: client.id)) ?? []
            let papers = (try? await health.consents(for: client.id)) ?? []
            read.append(HealthFormsToUpdate.Client(forms: forms, papers: papers))
        }
        let months = template?.reviewEveryMonths ?? HealthFormTemplateRules.defaultReviewMonths
        return HealthFormsToUpdate.count(read, months: months, now: now(), calendar: .current)
    }

    // MARK: - Load

    /// Reads it again each time the screen shows: a save in "Questions you ask" makes a new version.
    /// A failure leaves the line without the version, as on the library's row; "Questions you ask" says why.
    func load() async {
        guard !isLoading else { return }
        isLoading = true
        await links?.load()
        defer {
            isLoading = false
            hasLoaded = true
        }
        guard let health, let catalog = try? catalogProvider.catalog(for: localization) else { return }
        self.catalog = catalog
        if let current = try? await health.currentHealthFormTemplate(
            catalog: catalog, professions: professions(), now: now()
        ) {
            template = current
        }
        toUpdate = await countToUpdate(health)
    }

    // MARK: - Actions

    func send() {
        host.sendHealth()
    }

    /// "Fill in here" (A19-detalhe, D252): who it is for, then client mode on her health form. Free, like Send.
    func fillHere() {
        host.fillHealthHere()
    }

    /// Whether "See it as the client does" has the questions to show.
    var canPreview: Bool { template != nil && catalog != nil }

    /// "See it as the client does" (A19-detalhe): her health form today, one question per screen, as a client with no
    /// earlier answers meets it; nothing is kept.
    func preview(title: String, noneLabel: String) {
        guard let template, let catalog else { return }
        let snapshot = HealthUpdateSnapshot(template: template, catalog: catalog, last: nil)
        let health = ClientModeHealth.make(snapshot, title: title, noneLabel: noneLabel, now: now())
        if let form = health?.form { host.test(form) }
    }

    func openQuestions() {
        host.route = .health
    }
}
