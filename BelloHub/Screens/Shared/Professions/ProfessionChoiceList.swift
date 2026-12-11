//
//  ProfessionChoiceList.swift
//  BelloHub
//

import SwiftUI

/// The professions as a checked list (More canvas item 4, MR-A2 and MR-O2, D330): one row per profession with its icon,
/// a check on each one she chose; several can be chosen. The setup's step and Account, Profession share it, so the
/// choice looks the same in both. It replaced the grid of tile cards (D115): one component, one way (R6).
struct ProfessionChoiceList: View {
    let entries: [ProfessionEntry]
    let isSelected: (ProfessionID) -> Bool
    /// `onboarding.profession` or `profession`: the rows are `<prefix>.choice.<id>`.
    let identifierPrefix: String
    let onToggle: (ProfessionID) -> Void

    var body: some View {
        InlineChoiceList(
            options: entries, isSelected: { isSelected($0.id) }, title: { Text(verbatim: $0.name) },
            icon: { $0.id.icon }, area: .clients,
            identifier: { "\(identifierPrefix).choice.\($0.id.rawValue)" },
            onSelect: { onToggle($0.id) }
        )
    }
}
