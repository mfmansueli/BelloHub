//
//  WeekBlockGeometryTests.swift
//  BelloHubTests
//

@testable import BelloHub
import CoreGraphics
import Testing

@Suite("WeekBlockGeometry")
struct WeekBlockGeometryTests {
    /// A week-grid column on a 402 pt iPhone: (402 - 16 padding - 44 gutter) / 7.
    private let column: CGFloat = 342.0 / 7

    @Test("A visit alone takes the column, less the gap")
    func alone() {
        let place = WeekBlockGeometry.placement(column: 0, of: 1, in: column)
        #expect(place.leading == 1)
        #expect(place.width == column - 2)
    }

    @Test("A block alone says the first name; one sharing its column says the first letter, never half a name")
    func shortName() {
        let alone = WeekBlockGeometry.placement(column: 0, of: 1, in: column)
        let shared = WeekBlockGeometry.placement(column: 0, of: 2, in: column)
        // The iPhone SE's column: (375 - 16 - 44) / 7.
        let aloneOnSE = WeekBlockGeometry.placement(column: 0, of: 1, in: 315.0 / 7)
        #expect(WeekBlockGeometry.shortName("Julia Mendes", width: alone.width) == "Julia")
        #expect(WeekBlockGeometry.shortName("Julia Mendes", width: aloneOnSE.width) == "Julia")
        #expect(WeekBlockGeometry.shortName("Julia Mendes", width: shared.width) == "J")
        #expect(WeekBlockGeometry.shortName("Camila", width: shared.width) == "C")
        #expect(WeekBlockGeometry.shortName("", width: shared.width).isEmpty)
    }

    @Test("Two visits at once are each at least 24 pt wide and do not cover each other")
    func pair() {
        let first = WeekBlockGeometry.placement(column: 0, of: 2, in: column)
        let second = WeekBlockGeometry.placement(column: 1, of: 2, in: column)
        #expect(first.width >= WeekBlockGeometry.minimumSide)
        #expect(second.width >= WeekBlockGeometry.minimumSide)
        #expect(first.leading + first.width <= second.leading)
        #expect(second.leading + second.width <= column + 0.001)
    }

    @Test("Three at once fan out at 24 pt, the last ending at the column's edge", arguments: [3, 4, 5])
    func fan(count: Int) {
        let places = (0..<count).map { WeekBlockGeometry.placement(column: $0, of: count, in: column) }
        #expect(places.allSatisfy { $0.width == WeekBlockGeometry.minimumSide })
        #expect(places.first?.leading == 0)
        #expect(abs((places.last.map { $0.leading + $0.width } ?? 0) - column) < 0.001)
        #expect(zip(places, places.dropFirst()).allSatisfy { $0.leading < $1.leading })
    }

    @Test("Wide columns keep the even split")
    func wide() {
        let place = WeekBlockGeometry.placement(column: 1, of: 2, in: 200)
        #expect(place == WeekBlockGeometry.Placement(leading: 101, width: 98))
    }

    @Test("A column narrower than 24 pt gives its whole width, and a column out of range is clamped")
    func edges() {
        let narrow = WeekBlockGeometry.placement(column: 1, of: 2, in: 20)
        #expect(narrow == WeekBlockGeometry.Placement(leading: 0, width: 20))
        #expect(WeekBlockGeometry.placement(column: 5, of: 2, in: 200).leading == 101)
        #expect(WeekBlockGeometry.placement(column: 0, of: 0, in: 100).width == 98)
    }

    @Test("A short visit is drawn 24 pt tall; a longer one keeps its length")
    func height() {
        #expect(WeekBlockGeometry.height(9) == 24)
        #expect(WeekBlockGeometry.height(36) == 36)
    }
}
