//
//  IntelligenceButtonSnapshotTests.swift
//  BelloHubTests
//

@testable import BelloHub
import SwiftUI
import Testing

/// `IntelligenceButton` in every snapshot cell (`ComponentSnapshot`): with Apple Intelligence (the name, the border),
/// without it, and still with Reduce Motion, so no word is cut and nothing overflows in any language or size. Since the
/// door became a native menu (D225) the button is a `Menu`, which `ImageRenderer` cannot draw; the sweep draws its
/// face (`IntelligenceButtonLabel`) inside the same border and shine the button puts around it.
@MainActor
@Suite("IntelligenceButton snapshots")
struct IntelligenceButtonSnapshotTests {
    @Test("The door fits in every language, theme, text size and width, moving or still")
    func sweep() async {
        await ComponentSnapshot("IntelligenceButton")
            .state("with Apple Intelligence") { context in
                door(title: context.string("formsStart.ownForm"), showsIntelligence: true)
            }
            .state("without Apple Intelligence") { context in
                door(title: context.string("formsStart.ownForm"), showsIntelligence: false)
            }
            .state("with its line, with Apple Intelligence") { context in
                door(
                    title: context.string("formsStart.ownForm"), detail: context.string("formsStart.ownForm.detail"),
                    showsIntelligence: true
                )
            }
            .state("with Apple Intelligence, Reduce Motion") { context in
                door(title: context.string("formsStart.ownForm"), showsIntelligence: true)
                    .environment(\.isMotionDisabled, true)
            }
            .sweep()
    }

    /// The face as `IntelligenceButton` shows it: the label, the turning border and the shine.
    private func door(title: String, detail: String? = nil, showsIntelligence: Bool) -> some View {
        let shape = RoundedRectangle(cornerRadius: Radius.button, style: .continuous)
        return IntelligenceButtonLabel(title: title, detail: detail, showsIntelligence: showsIntelligence)
            .rotatingGradientBorder(
                in: shape, colors: IntelligencePalette.colors, glow: IntelligencePalette.glow,
                isActive: showsIntelligence
            )
            .shineSweep(in: shape, isActive: showsIntelligence)
    }
}
