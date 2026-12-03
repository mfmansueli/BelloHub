//
//  IncidentLineSnapshotTests.swift
//  BelloHubTests
//

@testable import BelloHub
import SwiftUI
import Testing

/// The parts of a reaction note on its line (D163, V2) in every snapshot cell.
@MainActor
@Suite("Incident line snapshots")
struct IncidentLineSnapshotTests {
    @Test("How strong it was keeps its words whole on the line")
    func severity() async {
        await ComponentSnapshot("IncidentLineSection")
            .state("next to choose") { _ in
                IncidentLineSection(title: "incident.severity", dot: .open) {
                    IncidentSeverityList(severity: .constant(nil), identifierPrefix: "snapshot.severity")
                }
                .environment(\.isOnMist, true)
            }
            .state("chosen, last") { _ in
                IncidentLineSection(title: "incident.severity", dot: .area(.clients), isLast: true) {
                    IncidentSeverityList(severity: .constant(.moderate), identifierPrefix: "snapshot.severity")
                }
                .environment(\.isOnMist, true)
            }
            .sweep()
    }
}
