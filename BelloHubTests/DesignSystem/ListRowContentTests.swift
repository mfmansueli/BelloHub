//
//  ListRowContentTests.swift
//  BelloHubTests
//

@testable import BelloHub
import SwiftUI
import Testing

/// ROW-1 (D109): a row's word sits under its title, never squeezed beside it. The owner's case: "Primeira visita"
/// beside a long client name broke as "Pri / mei / ra / visi / ta". Rendered at 375 pt, the narrowest iPhone the app
/// supports, with a long name and a long German badge.
@MainActor
@Suite("ListRowContent")
struct ListRowContentTests {
    private let width: CGFloat = 375
    private let name = "Maria Aparecida dos Santos Oliveira Ferreira"
    private let badge = "Sprache nicht unterstützt"

    private func makeRow(probe: LayoutProbe, dynamicTypeSize: DynamicTypeSize = .large) -> some View {
        ListRowContent(title: Text(verbatim: name), accessories: [.figure("10:30"), .chevron]) {
            Circle().frame(width: 48, height: 48)
        } details: {
            Text(verbatim: "Brazilian Glow Facial · 30. Aug.").probe("line", in: probe)
            // As wide as the text column: the room the title and the words have.
            Color.clear.frame(height: 1).probe("column", in: probe)
        } badges: {
            Text(verbatim: badge).font(Typography.footnoteStrong).probe("badge", in: probe)
        }
        .padding(Spacing.md)
        .environment(\.dynamicTypeSize, dynamicTypeSize)
    }

    /// Where the line under the title, the text column and the badge end up.
    private struct Laid {
        let line: CGRect
        let column: CGRect
        let badge: CGRect
    }

    private func frames(_ size: DynamicTypeSize) throws -> Laid {
        let probe = LayoutProbe()
        probe.render(makeRow(probe: probe, dynamicTypeSize: size), width: width)
        return Laid(
            line: try #require(probe.frames["line"]), column: try #require(probe.frames["column"]),
            badge: try #require(probe.frames["badge"])
        )
    }

    @Test("A long German badge beside a long name goes under the title, whole, on one line")
    func badgeUnderTitle() throws {
        let laid = try frames(.large)
        let line = LayoutProbe.lineSize(badge, font: Typography.footnoteStrong)
        #expect(laid.badge.minY >= laid.line.maxY, "the badge sits under the title and its line, not beside them")
        #expect(abs(laid.badge.minX - laid.line.minX) < 0.5, "it starts at the title's edge")
        #expect(abs(laid.badge.height - line.height) < 0.5, "it keeps one line: no letter-by-letter column")
        #expect(laid.badge.width >= line.width - 1, "it gets its whole width")
    }

    @Test("The title column holds the name's longest word, so the title wraps between whole words")
    func titleWrapsOnWords() throws {
        let laid = try frames(.large)
        let longest = name.split(separator: " ").map {
            LayoutProbe.lineSize(String($0), font: Typography.bodyStrong).width
        }.max() ?? 0
        #expect(laid.column.width >= longest)
        // Beside a trailing word the column was 60 pt or less; the figure and the chevron leave it most of the row.
        #expect(laid.column.width > width / 2)
    }

    @Test("At AX3 the badge still sits under the title, inside the column, wrapping only between words",
          arguments: [DynamicTypeSize.accessibility3, .accessibility5])
    func accessibilitySizes(size: DynamicTypeSize) throws {
        let laid = try frames(size)
        #expect(laid.badge.minY >= laid.line.maxY)
        #expect(laid.badge.maxX <= laid.column.maxX + 0.5)
        for word in badge.split(separator: " ") {
            let wordWidth = LayoutProbe.lineSize(String(word), font: Typography.footnoteStrong, dynamicTypeSize: size)
            #expect(wordWidth.width <= laid.column.width, "\(word) fits the column whole")
        }
    }

    @Test("In Arabic the badge starts at the right edge, under the title")
    func rightToLeft() throws {
        let probe = LayoutProbe()
        probe.render(makeRow(probe: probe).environment(\.layoutDirection, .rightToLeft), width: width)
        let line = try #require(probe.frames["line"])
        let badge = try #require(probe.frames["badge"])
        #expect(badge.minY >= line.maxY)
        #expect(abs(badge.maxX - line.maxX) < 0.5)
    }
}
