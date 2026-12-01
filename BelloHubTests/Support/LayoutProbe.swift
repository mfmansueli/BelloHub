//
//  LayoutProbe.swift
//  BelloHubTests
//

@testable import BelloHub
import SwiftUI

/// Where views end up once a layout has run: a view tagged with `.probe(_:in:)` records its frame while
/// `render(_:width:)` draws the whole tree once, so a test can check that a badge sits under a title, not beside it.
@MainActor
final class LayoutProbe {
    private(set) var frames: [String: CGRect] = [:]

    /// Records `frame` and draws nothing: what a probe's `GeometryReader` shows.
    func marker(_ name: String, _ frame: CGRect) -> Color {
        frames[name] = frame
        return .clear
    }

    /// Lays `view` out at `width` (its height is what it needs) by rendering it once.
    func render(_ view: some View, width: CGFloat) {
        let renderer = ImageRenderer(content: view.frame(width: width).fixedSize(horizontal: false, vertical: true))
        renderer.scale = 1
        _ = renderer.uiImage
    }

    /// The natural one-line size of a text in a style, at a text size.
    static func lineSize(
        _ text: String, font: TypographyToken, dynamicTypeSize: DynamicTypeSize = .large
    ) -> CGSize {
        let view = Text(verbatim: text).font(font).environment(\.dynamicTypeSize, dynamicTypeSize)
        let unlimited = CGSize(width: CGFloat.infinity, height: CGFloat.infinity)
        return UIHostingController(rootView: view).sizeThatFits(in: unlimited)
    }
}

extension View {
    /// Records this view's frame in `probe` under `name` each time it is laid out.
    @MainActor
    func probe(_ name: String, in probe: LayoutProbe) -> some View {
        background {
            GeometryReader { proxy in probe.marker(name, proxy.frame(in: .global)) }
        }
    }
}
