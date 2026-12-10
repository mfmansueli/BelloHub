//
//  ConsentVersionsViewModel.swift
//  BelloHub
//

import Foundation
import Observation

/// A24b (D228): every version of one of her consents, newest first, each with the clients who signed it by link and
/// when, and "New version" beside those asked for a newer one (`ConsentVersionRules`).
@MainActor
@Observable
final class ConsentVersionsViewModel {
    /// What a signer's row says at its end.
    enum Mark: Equatable {
        /// Signed the current version.
        case signed
        /// A newer version asks them to sign again (F15b).
        case newVersion
    }

    private(set) var names: [UUID: String] = [:]
    private(set) var hasLoaded = false
    /// The links could not be read: said with Try again, never "nobody signed".
    private(set) var failed = false
    let formID: UUID
    private let forms: FormsService
    private let links: FormLinkService?
    private let clients: (any ClientRepository)?

    init(formID: UUID, forms: FormsService, links: FormLinkService?, clients: (any ClientRepository)?) {
        self.formID = formID
        self.forms = forms
        self.links = links
        self.clients = clients
    }

    // MARK: - State

    /// Newest first.
    var versions: [CustomForm] { forms.versions(of: formID).sorted { $0.version > $1.version } }

    var current: Int? { versions.first?.version }

    /// The answered links of one version, the latest first.
    func signers(of version: Int) -> [FormLink] {
        (signatures[version] ?? []).sorted { ($0.answeredAt ?? .distantPast) > ($1.answeredAt ?? .distantPast) }
    }

    func name(of link: FormLink) -> String? { names[link.clientID] }

    func mark(of link: FormLink) -> Mark? {
        guard let version = ConsentVersionRules.version(of: link) else { return nil }
        if version == current { return .signed }
        // Only their last signature carries it: one who already signed the newer version is done.
        guard last[link.clientID]?.id == link.id else { return nil }
        return ConsentVersionRules.asksNewSignature(signedVersion: version, versions: versions) ? .newVersion : nil
    }

    private var all: [FormLink] { links?.links(ofForm: formID) ?? [] }
    private var signatures: [Int: [FormLink]] { ConsentVersionRules.signatures(all, formID: formID) }
    private var last: [UUID: FormLink] { ConsentVersionRules.lastSigned(all, formID: formID) }

    // MARK: - Loading

    func load() async {
        try? await forms.load()
        await links?.load()
        failed = links?.hasLoaded != true
        guard !failed else { return }
        for id in Set(all.map(\.clientID)) where names[id] == nil {
            names[id] = try? await clients?.client(id: id)?.name
        }
        hasLoaded = true
    }

    func reload() {
        Task { await load() }
    }
}
