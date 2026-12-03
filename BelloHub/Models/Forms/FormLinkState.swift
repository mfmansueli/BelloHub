//
//  FormLinkState.swift
//  BelloHub
//

import Foundation

/// Where an individual form link stands, as the app knows it (D132): made but not shared yet, shared by her, answered
/// (the sealed answer arrived and opened), past its lifetime without an answer, or turned off: asked for first, ended
/// only once the server confirmed. A link turned off stays in the list.
enum FormLinkState: String, CaseIterable, Identifiable, Sendable {
    case created
    /// Only copied: Bello Hub does not know whether she pasted it anywhere.
    case copied
    case shared
    case answered
    case expired
    /// She turned it off and the server has not confirmed yet: it may still open.
    case ending
    /// Turned off, confirmed by the server.
    case ended

    var id: String { rawValue }

    /// The words the status sheet and the record's chip use ("Link criado", "Link compartilhado", …).
    var label: String {
        switch self {
        case .created:
            String(interface: LocalizedStringResource("formLink.state.created", defaultValue: "Link created"))
        case .copied:
            String(interface: LocalizedStringResource("formLink.state.copied", defaultValue: "Link copied"))
        case .shared:
            String(interface: LocalizedStringResource("formLink.state.shared", defaultValue: "Link shared"))
        case .answered:
            String(interface: LocalizedStringResource("formLink.state.answered", defaultValue: "Answered"))
        case .expired:
            String(interface: LocalizedStringResource("formLink.state.expired", defaultValue: "Link expired"))
        case .ending:
            String(interface: LocalizedStringResource("formLink.state.ending", defaultValue: "Turning the link off"))
        case .ended:
            String(interface: LocalizedStringResource("formLink.state.ended", defaultValue: "Link turned off"))
        }
    }

    /// Still waiting for the client: the link works and nothing came back yet.
    var isOpen: Bool { self == .created || self == .copied || self == .shared }

    /// Nothing more happens to it: answered, expired or turned off.
    var isClosed: Bool { self == .answered || self == .expired || self == .ended }
}
