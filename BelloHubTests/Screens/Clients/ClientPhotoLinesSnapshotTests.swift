//
//  ClientPhotoLinesSnapshotTests.swift
//  BelloHubTests
//

@testable import BelloHub
import SwiftUI
import Testing

/// The two lines of the client's photo (D177) in every snapshot cell (`ComponentSnapshot`): "Use the new photo?"
/// with Use and Not now on the record, and "No photo yet · Take photo" on the appointment. No cut, split or
/// overlapping word, nothing past the width, in any language, theme, text size or width.
@MainActor
@Suite("Client photo lines snapshots")
struct ClientPhotoLinesSnapshotTests {
    @Test("The offer on the record fits in every language, theme, text size and width")
    func offerLine() async {
        await ComponentSnapshot("ClientPhotoOfferLine")
            .state("a new photo is waiting") { context in
                ClientPhotoOfferLine(
                    offer: ClientPhotoOffer(
                        id: "snapshot", clientID: UUID(), photo: TestJPEG.make(), receivedAt: TestClock.now
                    ),
                    name: "Maria Aparecida dos Santos", onUse: {}, onDismiss: {}
                )
                .environment(\.locale, context.locale)
            }
            .sweep()
    }

    @Test("No photo yet on the appointment fits in every language, theme, text size and width")
    func appointmentLine() async {
        await ComponentSnapshot("AppointmentPhotoLine")
            .state("no photo yet") { context in
                AppointmentPhotoLine(clientID: UUID())
                    .environment(\.locale, context.locale)
            }
            .sweep()
    }
}
