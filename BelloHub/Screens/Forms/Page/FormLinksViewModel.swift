//
//  FormLinksViewModel.swift
//  BelloHub
//

import Foundation
import Observation

/// The links made from one of her forms: those still waiting, and those that ended.
@MainActor
@Observable
final class FormLinksViewModel {
    private(set) var names: [UUID: String] = [:]
    private(set) var hasLoaded = false
    /// The links could not be read: the screen says so, with Try again, and never "none".
    private(set) var failed = false
    let formID: UUID
    private let links: FormLinkService?
    private let clients: (any ClientRepository)?

    init(formID: UUID, links: FormLinkService?, clients: (any ClientRepository)?) {
        self.formID = formID
        self.links = links
        self.clients = clients
    }

    var waiting: [FormLink] { all.filter { !state(of: $0).isClosed } }
    var ended: [FormLink] { all.filter { state(of: $0).isClosed } }

    func state(of link: FormLink) -> FormLinkState {
        links?.state(of: link) ?? .created
    }

    func reload() {
        Task { await load() }
    }

    func load() async {
        await links?.load()
        failed = links?.hasLoaded != true
        guard !failed else { return }
        for id in Set(all.map(\.clientID)) where names[id] == nil {
            names[id] = try? await clients?.client(id: id)?.name
        }
        hasLoaded = true
    }

    private var all: [FormLink] { links?.links(ofForm: formID) ?? [] }
}
