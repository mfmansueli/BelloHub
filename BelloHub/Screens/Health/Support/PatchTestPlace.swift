//
//  PatchTestPlace.swift
//  BelloHub
//

import Foundation

/// Where on the skin a patch test is usually tried, as one-tap chips in the sheet (D188 H2.6). Each profession offers
/// the places its own tests use; she can still type any other.
enum PatchTestPlace: String, CaseIterable, Identifiable, Sendable {
    case behindEar
    case innerArm
    case innerElbow
    case wrist
    case nearArea

    var id: String { rawValue }

    var title: LocalizedStringResource {
        switch self {
        case .behindEar: "patch.place.behindEar"
        case .innerArm: "patch.place.innerArm"
        case .innerElbow: "patch.place.innerElbow"
        case .wrist: "patch.place.wrist"
        case .nearArea: "patch.place.nearArea"
        }
    }

    /// Hair color and lash or brow tint are tried behind the ear; a pigment or a wax near the area; skin products on
    /// the inner arm.
    static func places(for profession: ProfessionID) -> [PatchTestPlace] {
        switch profession {
        case .hair, .lash, .braids, .barber: [.behindEar, .innerElbow]
        case .tattoo, .waxing: [.nearArea, .innerArm, .behindEar]
        case .esthetician, .makeup, .injectables: [.innerArm, .behindEar]
        case .nail, .massage, .footcare, .other: [.innerArm, .wrist]
        }
    }
}
