//
//  PlanBenefit.swift
//  BelloHub
//

import Foundation

/// The three things Pro gives, one line each, with a small tile in their area's color (D158, D178). The door's own
/// benefit comes first: the forms door starts with forms, every other door with clients. Pure, so the order is tested.
enum PlanBenefit: String, CaseIterable, Identifiable, Sendable {
    case clients
    case forms
    case booking

    var id: String { rawValue }

    /// The one line on the plan.
    var title: LocalizedStringResource {
        switch self {
        case .clients: "plan.benefit.clients"
        case .forms: "plan.benefit.forms"
        case .booking: "plan.benefit.booking"
        }
    }

    /// The quieter line under it, only on the welcome.
    var detail: LocalizedStringResource {
        switch self {
        case .clients: "plan.benefit.clients.detail"
        case .forms: "plan.benefit.forms.detail"
        case .booking: "plan.feature.booking"
        }
    }

    var icon: Icon {
        switch self {
        case .clients: .clients
        case .forms: .document
        case .booking: .calendar
        }
    }

    var area: IconTile.Area {
        switch self {
        case .clients: .clients
        case .forms: .forms
        case .booking: .agenda
        }
    }

    /// The benefits in the order a door shows them: what she came for first.
    static func ordered(for door: PlanDoor) -> [PlanBenefit] {
        switch door {
        case .forms: [.forms, .clients, .booking]
        case .plan, .registrationLimit: [.clients, .forms, .booking]
        }
    }
}
