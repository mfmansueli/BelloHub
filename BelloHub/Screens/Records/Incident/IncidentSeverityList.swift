//
//  IncidentSeverityList.swift
//  BelloHub
//

import SwiftUI

/// How strong a reaction was, as a list with a check (D163, V2). None is chosen for her (CLI-05).
struct IncidentSeverityList: View {
    @Binding var severity: IncidentSeverity?
    /// Of each option: `<prefix>.mild`.
    let identifierPrefix: String

    @Environment(\.locale) private var locale

    var body: some View {
        OptionCheckList(
            title: Text("incident.severity"), options: IncidentSeverity.allCases.map(\.rawValue),
            isSelected: { severity?.rawValue == $0 },
            label: { IncidentSeverity(rawValue: $0)?.title.resolved(in: locale) ?? $0 },
            identifier: { "\(identifierPrefix).\($0)" },
            onTap: { severity = IncidentSeverity(rawValue: $0) }, showsTitle: false
        )
    }
}
