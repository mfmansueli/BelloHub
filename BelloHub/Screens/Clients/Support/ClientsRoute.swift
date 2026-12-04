//
//  ClientsRoute.swift
//  BelloHub
//

import Foundation

/// Where the Clients tab can go, as a typed route on its `NavigationStack` (docs/04-ARCHITECTURE.md section 5). The tab
/// owns the stack and the `navigationDestination`; each case is one screen.
enum ClientsRoute: Hashable, Sendable {
    /// 4.1 ClientProfile.
    case profile(clientID: UUID)
    /// 4.3 ClientEdit.
    case edit(clientID: UUID)
    /// 4.4 ClientKnowledge.
    case knowledge(clientID: UUID)
    /// 4.5 HealthFormAnswer: the answers of one health form, opened from the record's Documents or History (D172).
    case healthAnswer(clientID: UUID, formID: UUID)
    /// 4.8 One of her treatment plans; a new plan when `planID` is nil (D62-9).
    case sessionPlan(clientID: UUID, planID: UUID?)
}
