//
//  FormLinkState.swift
//  BelloHub
//

import Foundation

/// Where an individual form link stands, as the app knows it (D132): made but not shared yet, shared by her, answered
/// (the sealed answer arrived and opened), or past its lifetime without an answer. A cancelled link is deleted, so it
/// has no state.
enum FormLinkState: String, CaseIterable, Identifiable, Sendable {
    case created
    case shared
    case answered
    case expired

    var id: String { rawValue }

    /// The words the status sheet and the record's chip use ("Link criado", "Link compartilhado", …).
    var label: String {
        switch self {
        case .created:
            String(interface: LocalizedStringResource("formLink.state.created", defaultValue: "Link created"))
        case .shared:
            String(interface: LocalizedStringResource("formLink.state.shared", defaultValue: "Link shared"))
        case .answered:
            String(interface: LocalizedStringResource("formLink.state.answered", defaultValue: "Answered"))
        case .expired:
            String(interface: LocalizedStringResource("formLink.state.expired", defaultValue: "Link expired"))
        }
    }

    /// Still waiting for the client: the link works and nothing came back yet.
    var isOpen: Bool { self == .created || self == .shared }
}
