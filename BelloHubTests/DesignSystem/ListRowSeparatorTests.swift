//
//  ListRowSeparatorTests.swift
//  BelloHubTests
//

@testable import BelloHub
import SwiftUI
import Testing
import UIKit

/// In a native list the line under a row starts at the row's words (owner, 2026-12-03): it started under the initials
/// of a client with no photo and under the name of one with a photo. The list is the real one, in a window.
@MainActor
@Suite("List row separator")
struct ListRowSeparatorTests {
    @MainActor
    private final class Screen {
        let window: UIWindow
        let host: UIHostingController<AnyView>

        init(_ view: some View, category: UIContentSizeCategory) throws {
            let scene = try #require(
                UIApplication.shared.connectedScenes.compactMap { $0 as? UIWindowScene }.first, "no window scene"
            )
            window = UIWindow(windowScene: scene)
            window.traitOverrides.preferredContentSizeCategory = category
            window.frame = CGRect(x: 0, y: 0, width: 375, height: 800)
            host = UIHostingController(rootView: AnyView(view))
            window.rootViewController = host
            window.isHidden = false
            layOut()
        }

        func layOut() {
            host.view.frame = window.bounds
            host.view.setNeedsLayout()
            host.view.layoutIfNeeded()
        }

        func close() {
            window.isHidden = true
            window.rootViewController = nil
        }

        /// The thin lines the list draws between its rows, from the top, in the window's coordinates.
        func separators() -> [CGRect] {
            all(in: host.view)
                .filter { view in
                    !view.isHidden && view.alpha > 0 && view.bounds.height > 0 && view.bounds.height <= 1.5
                        && view.bounds.width > 100 && String(describing: type(of: view)).contains("Separator")
                }
                .map { $0.convert($0.bounds, to: nil) }
                .sorted { $0.minY < $1.minY }
        }

        private func all(in view: UIView) -> [UIView] { view.subviews + view.subviews.flatMap { all(in: $0) } }
    }

    private func makeList(probe: LayoutProbe, isRightToLeft: Bool, isPerson: Bool) -> some View {
        List {
            row("Joana Delgado", photo: nil, probe: probe, isPerson: isPerson)
            row("Marina Lopes", photo: Image(uiImage: UIImage()), probe: probe, isPerson: isPerson)
            row("Ana Costa", photo: nil, probe: probe, isPerson: isPerson)
        }
        .environment(\.layoutDirection, isRightToLeft ? .rightToLeft : .leftToRight)
    }

    private func row(_ name: String, photo: Image?, probe: LayoutProbe, isPerson: Bool) -> some View {
        ListRowContent(title: Text(verbatim: name), isPerson: isPerson) {
            Avatar(
                name: name, id: name, size: isPerson ? PersonRowMetrics.picture : Spacing.touchTarget, photo: photo
            )
            .fixedAvatarText()
        } details: {
            Color.clear.frame(height: 1).probe(name, in: probe)
        }
        .listRowInsets(isPerson ? PersonRowMetrics.listInsets : nil)
        .accessibilityElement(children: .combine)
    }

    @Test("It starts at the name, with and without a photo, at every text size and in right-to-left",
          arguments: [UIContentSizeCategory.extraSmall, .large, .accessibilityLarge,
                      .accessibilityExtraExtraExtraLarge],
          [false, true])
    func startsAtTheName(category: UIContentSizeCategory, isRightToLeft: Bool) async throws {
        for isPerson in [false, true] {
            try await check(category: category, isRightToLeft: isRightToLeft, isPerson: isPerson)
        }
    }

    private func check(category: UIContentSizeCategory, isRightToLeft: Bool, isPerson: Bool) async throws {
        FontRegistry.registerAll()
        let probe = LayoutProbe()
        let screen = try Screen(
            makeList(probe: probe, isRightToLeft: isRightToLeft, isPerson: isPerson), category: category
        )
        defer { screen.close() }
        await Wait.untilMain(timeout: .seconds(10)) {
            screen.layOut()
            return screen.separators().count >= 2 && probe.frames.count >= 2
        }

        let names = ["Joana Delgado", "Marina Lopes"]
        let lines = screen.separators()
        try #require(lines.count >= 2, "the list drew \(lines.count) separators")
        for (index, name) in names.enumerated() {
            let text = try #require(probe.frames[name])
            let found = isRightToLeft ? lines[index].maxX : lines[index].minX
            let expected = isRightToLeft ? text.maxX : text.minX
            #expect(abs(found - expected) < 1, "\(name): the line starts at \(found), the name at \(expected)")
        }
    }
}
