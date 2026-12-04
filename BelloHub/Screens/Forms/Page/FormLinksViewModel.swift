//
//  FormLinksViewModel.swift
//  BelloHub
//

import Foundation
import Observation

/// The links made from one of her forms, for the line of its page.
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

    /// Each link with how it is and who it is for; none until they were read.
    var shown: [FormLinkEntry] {
        guard hasLoaded else { return [] }
        return all.map { FormLinkEntry(link: $0, state: state(of: $0), clientName: names[$0.clientID]) }
    }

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
