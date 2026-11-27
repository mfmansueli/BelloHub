//
//  OneLineFitTests.swift
//  BelloHubTests
//

@testable import BelloHub
import SwiftUI
import Testing

/// A chip's label keeps its one line when the room it gets is a rounding hair short of it (LS-1: "12 hr" broke onto
/// two lines in a chip), and still wraps when the room is really narrower.
@MainActor
@Suite("OneLineFit")
struct OneLineFitTests {
    private func makeLabel() -> some View {
        Text(verbatim: "12 hr").font(Typography.metaStrong)
    }

    private func size(of view: some View, width: CGFloat?) -> CGSize {
        UIHostingController(rootView: view).sizeThatFits(in: CGSize(width: width ?? .infinity, height: .infinity))
    }

    @Test("Keeps the line within a point of its width, wraps below that")
    func rule() {
        #expect(OneLineFit.keepsOneLine(ideal: 31.4, offered: nil))
        #expect(OneLineFit.keepsOneLine(ideal: 31.4, offered: .infinity))
        #expect(OneLineFit.keepsOneLine(ideal: 31.4, offered: 31.4))
        #expect(OneLineFit.keepsOneLine(ideal: 31.4, offered: 30.5))
        #expect(!OneLineFit.keepsOneLine(ideal: 31.4, offered: 30))
    }

    @Test("A label offered a hair less than its line stays one line, rounded up to whole points")
    func hairShortKeepsOneLine() {
        let line = size(of: makeLabel(), width: nil)
        let fitted = size(of: OneLineFit { makeLabel() }, width: line.width - 0.4)
        #expect(fitted.height == line.height)
        #expect(fitted.width == line.width.rounded(.up))
    }

    @Test("A label offered much less than its line wraps")
    func narrowWraps() {
        let line = size(of: makeLabel(), width: nil)
        let fitted = size(of: OneLineFit { makeLabel() }, width: line.width / 2)
        #expect(fitted.height > line.height)
    }
}
