//
//  WorkplaceMode.swift
//  BelloHub
//

import Foundation

/// Where she sees clients (D115): at her own place (a studio, a salon, a room at home), at the client's home, or both.
/// The raw values are the wire values of `publishProfile.visitMode` (w5-onb contract). Chosen in the setup's "Where do
/// you see clients?" step and in More, Booking page; nil on a setup that never chose reads as `studio` everywhere.
enum WorkplaceMode: String, PersistedEnum, Identifiable {
    case studio
    case clientHomes
    case both

    /// An unknown value reads as the mode every setup had before D115.
    static let fallback = WorkplaceMode.studio

    var id: String { rawValue }

    /// The mode of a setup, `studio` when she never chose one.
    static func resolved(_ mode: WorkplaceMode?) -> WorkplaceMode {
        mode ?? .studio
    }

    /// She receives clients at a place of hers, so an address makes sense.
    var hasPlace: Bool { self != .clientHomes }

    /// She travels to clients, so the area she covers makes sense and time between clients includes the trip.
    var visitsHomes: Bool { self != .studio }

    var title: LocalizedStringResource {
        switch self {
        case .studio: LocalizedStringResource("workplaceMode.studio", defaultValue: "My place")
        case .clientHomes: LocalizedStringResource("workplaceMode.clientHomes", defaultValue: "Home visits")
        case .both: LocalizedStringResource("workplaceMode.both", defaultValue: "Both")
        }
    }

    var detail: LocalizedStringResource {
        switch self {
        case .studio:
            LocalizedStringResource("workplaceMode.studio.detail", defaultValue: "Studio, salon or a room at home.")
        case .clientHomes:
            LocalizedStringResource("workplaceMode.clientHomes.detail", defaultValue: "You go to your clients.")
        case .both:
            LocalizedStringResource("workplaceMode.both.detail", defaultValue: "Your place and home visits.")
        }
    }
}
