//
//  ServiceSheetMode.swift
//  BelloHub
//

/// What the setup's service sheet is open for.
enum ServiceSheetMode: Identifiable, Equatable, Sendable {
    /// A new service of hers.
    case add
    /// A row of the list: a suggestion, or one of hers.
    case edit(OnboardingServiceRow)

    var id: String {
        switch self {
        case .add: "add"
        case .edit(let row): row.id
        }
    }

    var row: OnboardingServiceRow? {
        if case .edit(let row) = self { row } else { nil }
    }
}
