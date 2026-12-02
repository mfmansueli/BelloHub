//
//  CameraSnapshotTests.swift
//  BelloHubTests
//

@testable import BelloHub
import SwiftUI
import Testing

/// The words of the Camera screen in every snapshot cell (`ComponentSnapshot`), dark as the camera always is: the lines
/// over the picture and the privacy line under it. The review's choices are menus, which the harness cannot draw.
@MainActor
@Suite("Camera snapshots")
struct CameraSnapshotTests {
    private func camera(_ content: some View) -> some View {
        content.background(CameraPalette.surround).environment(\.colorScheme, .dark)
    }

    @Test("The lines over the picture wrap between whole words")
    func pills() async {
        await ComponentSnapshot("CameraPill")
            .state("previous photo", inset: Spacing.sm) { context in
                camera(CameraPill(text: Text(verbatim: context.string(LocalizedStringResource(
                    "treatmentFlow.camera.reference.tag", defaultValue: "Previous photo: \("30 nov")"
                )))))
            }
            .state("matched", inset: Spacing.sm) { context in
                camera(CameraPill(text: Text(verbatim: context.string("treatmentFlow.camera.matched")), icon: .lock))
            }
            .state("low light", inset: Spacing.sm) { context in
                camera(CameraPill(
                    text: Text(verbatim: context.string("treatmentFlow.camera.lowLight")), icon: .alert, isWarning: true
                ))
            }
            .state("failed shot", inset: Spacing.sm) { context in
                camera(CameraPill(
                    text: Text(verbatim: context.string("treatmentFlow.error.photo")), icon: .alert, isWarning: true
                ))
            }
            .sweep()
    }

    @Test("The privacy line wraps between whole words")
    func privacy() async {
        await ComponentSnapshot("CameraPrivacyLine")
            .state("under the picture", inset: 0) { _ in camera(CameraPrivacyLine()) }
            .sweep()
    }
}
