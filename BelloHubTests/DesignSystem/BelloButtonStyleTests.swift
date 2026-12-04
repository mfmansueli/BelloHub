//
//  BelloButtonStyleTests.swift
//  BelloHubTests
//

@testable import BelloHub
import SwiftUI
import Testing

/// The button levels keep their touch targets and never cut a word (BTN-1): every level is 44 pt or taller, 56 pt or
/// taller at the glove size (`.controlSize(.large)`, the treatment flow), with Reduce Transparency too, and a long
/// label at AX5 wraps inside the width it gets instead of growing past it.
@MainActor
@Suite("BelloButtonStyle")
struct BelloButtonStyleTests {
    private static let levels: [BelloButtonStyle] = [
        .belloPrimary, .belloSecondary, .belloTertiary, .belloLink, .belloOnHero,
        .belloDestructive, .belloDestructiveConfirm, .belloAttention, .belloCompactSecondary,
        .belloCompactDestructive
    ]

    private func makeButton(
        _ style: BelloButtonStyle,
        title: String = "Save",
        controlSize: ControlSize = .regular,
        reduceTransparency: Bool = false,
        typeSize: DynamicTypeSize = .large
    ) -> some View {
        Button {} label: { Text(verbatim: title) }
            .buttonStyle(style)
            .controlSize(controlSize)
            .environment(\.accessibilityOverrides, AccessibilityOverrides(reduceTransparency: reduceTransparency))
            .dynamicTypeSize(typeSize)
    }

    private func size(of view: some View, width: CGFloat = 320) -> CGSize {
        UIHostingController(rootView: view).sizeThatFits(in: CGSize(width: width, height: .infinity))
    }

    @Test("Every level is at least 44 pt high", arguments: [false, true])
    func touchTarget(reduceTransparency: Bool) {
        for style in Self.levels {
            let height = size(of: makeButton(style, reduceTransparency: reduceTransparency)).height
            #expect(height >= Spacing.touchTarget, "\(style.variant) is \(height) pt high")
        }
    }

    @Test("A short link in a section's header is at least 44 pt wide (D-01)", arguments: ["Ver", "2"])
    func shortLinkIsWideEnough(title: String) {
        let width = size(of: makeButton(.belloLink, title: title)).width
        #expect(width >= Spacing.touchTarget, "\(title) is \(width) pt wide")
    }

    @Test("Every level is at least 56 pt high at the glove size", arguments: [false, true])
    func gloveTarget(reduceTransparency: Bool) {
        for style in Self.levels {
            let height = size(of: makeButton(style, controlSize: .large, reduceTransparency: reduceTransparency)).height
            #expect(height >= Spacing.gloveTarget, "\(style.variant) is \(height) pt high at the glove size")
        }
    }

    @Test("A long label at AX5 wraps inside the width instead of growing past it")
    func longLabelWraps() {
        let title = "Register the visit and send the aftercare message"
        for style in Self.levels {
            let short = size(of: makeButton(style, typeSize: .accessibility5))
            let long = size(of: makeButton(style, title: title, typeSize: .accessibility5))
            #expect(long.width <= 320, "\(style.variant) grew to \(long.width) pt")
            #expect(long.height > short.height, "\(style.variant) did not wrap (\(long.height) pt)")
        }
    }

    @Test("The small glass takes less width than the regular one for the same words, so three fit in a row")
    func compactIsNarrower() {
        let regular = size(of: makeButton(.belloSecondary, title: "Completed").fixedSize()).width
        let compact = size(of: makeButton(.belloCompactSecondary, title: "Completed").fixedSize()).width
        #expect(compact < regular, "small is \(compact) pt, regular \(regular) pt")
    }

    @Test("A chip keeps 44 pt, and 56 pt at the glove size")
    func chipTargets() {
        let regular = size(of: makeButton(.belloChip(selected: false))).height
        let glove = size(of: makeButton(.belloChip(selected: true), controlSize: .large)).height
        #expect(regular >= Spacing.touchTarget)
        #expect(glove >= Spacing.gloveTarget)
    }
}
