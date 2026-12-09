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
    private(set) var isLoading = false
    private(set) var hasLoaded = false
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

    /// Answered, waiting and expired health-form links (A19-detalhe); nil until the links were read.
    var usage: FormUsage? {
        guard let links, links.hasLoaded else { return nil }
        let states = links.links.filter(\.target.isHealth).map(links.state(of:))
        return FormUsage.make(kind: nil, answers: nil, linkStates: states)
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
        if let current = try? await health.currentHealthFormTemplate(
            catalog: catalog, professions: professions(), now: now()
        ) {
            template = current
        }
    }

    // MARK: - Actions

    func send() {
        host.sendHealth()
    }

    func openQuestions() {
        host.route = .health
    }
}
