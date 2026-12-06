//
//  IntelligenceButtonSnapshotTests.swift
//  BelloHubTests
//

@testable import BelloHub
import SwiftUI
import Testing

/// `IntelligenceButton` in every snapshot cell (`ComponentSnapshot`): with Apple Intelligence (the name, the border),
/// without it, and still with Reduce Motion, so no word is cut and nothing overflows in any language or size.
@MainActor
@Suite("IntelligenceButton snapshots")
struct IntelligenceButtonSnapshotTests {
    @Test("The door fits in every language, theme, text size and width, moving or still")
    func sweep() async {
        await ComponentSnapshot("IntelligenceButton")
            .state("with Apple Intelligence") { context in
                IntelligenceButton(
                    title: Text(verbatim: context.string("formImport.door.title")), showsIntelligence: true,
                    identifier: "snapshot.intelligence"
                ) {}
            }
            .state("without Apple Intelligence") { context in
                IntelligenceButton(
                    title: Text(verbatim: context.string("formImport.door.title")), showsIntelligence: false
                ) {}
            }
            .state("with Apple Intelligence, Reduce Motion") { context in
                IntelligenceButton(
                    title: Text(verbatim: context.string("formImport.door.title")), showsIntelligence: true
                ) {}
                .environment(\.motionPolicy, MotionPolicy(reduceMotion: true))
            }
            .sweep()
    }
}
