//
//  PersonRowTests.swift
//  BelloHubTests
//

@testable import BelloHub
import SwiftUI
import Testing

/// The room a row of a list of people takes (D160): a 52 pt picture, 14 pt above and below, at least 80 pt.
@MainActor
@Suite("Person row")
struct PersonRowTests {
    private func frames(
        lines: Int = 1, size: DynamicTypeSize = .large, width: CGFloat = 375, isRightToLeft: Bool = false
    ) throws -> (row: CGRect, line: CGRect) {
        let probe = LayoutProbe()
        let row = PersonRow(name: "Ana Costa", person: .unknown(id: "ana"), accessories: [.chevron]) {
            VStack(alignment: .leading, spacing: 0) {
                ForEach(0..<lines, id: \.self) { _ in Text(verbatim: "4 Sep · Glow Facial") }
            }
            .probe("line", in: probe)
        }
        .probe("row", in: probe)
        .environment(\.dynamicTypeSize, size)
        .environment(\.layoutDirection, isRightToLeft ? .rightToLeft : .leftToRight)
        probe.render(row, width: width)
        return (try #require(probe.frames["row"]), try #require(probe.frames["line"]))
    }

    @Test("A name and one line take exactly 80 pt: the picture and 14 pt above and below")
    func shortRow() throws {
        #expect(PersonRowMetrics.picture + 2 * PersonRowMetrics.verticalPadding == PersonRowMetrics.minHeight)
        #expect(abs(try frames().row.height - 80) < 0.5)
    }

    @Test("The words start 14 pt after the picture, in both reading directions", arguments: [false, true])
    func words(isRightToLeft: Bool) throws {
        let laid = try frames(isRightToLeft: isRightToLeft)
        let start = isRightToLeft ? laid.row.maxX - laid.line.maxX : laid.line.minX - laid.row.minX
        #expect(abs(start - 66) < 0.5)
    }

    @Test("A card's dividers start at the words: its 16 pt margin, the picture and the gap")
    func dividers() {
        #expect(PersonRowMetrics.dividerInset == 82)
    }

    @Test("More lines make the row taller and keep 14 pt under the last one")
    func longRow() throws {
        let laid = try frames(lines: 6)
        #expect(laid.row.height > 80)
        #expect(laid.row.maxY - laid.line.maxY >= PersonRowMetrics.verticalPadding - 0.5)
    }

    @Test("At the accessibility sizes the picture moves above the words, which have the row's whole width",
          arguments: [DynamicTypeSize.accessibility1, .accessibility5])
    func accessibilitySizes(size: DynamicTypeSize) throws {
        let laid = try frames(size: size, width: 320)
        #expect(abs(laid.line.minX - laid.row.minX) < 0.5)
        #expect(laid.line.minY >= laid.row.minY + PersonRowMetrics.verticalPadding + PersonRowMetrics.picture)
    }
}
