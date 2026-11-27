//
//  CalendarReadingOrderTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

@Suite("CalendarReadingOrder")
struct CalendarReadingOrderTests {
    private let start = friday("08:00")

    @Test("The timeline reads in time order: earlier first, whichever layer draws it")
    func timeOrder() {
        let hourAtNine = CalendarReadingOrder.priority(of: friday("09:00"), from: start, layer: .hour)
        let visitAtNineThirty = CalendarReadingOrder.priority(of: friday("09:30"), from: start, layer: .visit)
        let lunch = CalendarReadingOrder.priority(of: friday("12:30"), from: start, layer: .band)
        let hourAtTen = CalendarReadingOrder.priority(of: friday("10:00"), from: start, layer: .hour)
        let sorted = [lunch, hourAtTen, visitAtNineThirty, hourAtNine].sorted(by: >)
        #expect(sorted == [hourAtNine, visitAtNineThirty, hourAtTen, lunch])
    }

    @Test("At the same minute the visit reads first, then the break or block, then the hour row")
    func sameMinute() {
        let ten = friday("10:00")
        let visit = CalendarReadingOrder.priority(of: ten, from: start, layer: .visit)
        let band = CalendarReadingOrder.priority(of: ten, from: start, layer: .band)
        let hour = CalendarReadingOrder.priority(of: ten, from: start, layer: .hour)
        #expect(visit > band && band > hour)
        // A minute later is still after all three.
        #expect(CalendarReadingOrder.priority(of: friday("10:01"), from: start, layer: .visit) < hour)
    }

    @Test("The week reads each day's heading, then its column, then the next day")
    func weekDayByDay() {
        let order = (0..<7).flatMap { day in
            [
                (day, true, CalendarReadingOrder.weekPriority(day: day, isHeading: true)),
                (day, false, CalendarReadingOrder.weekPriority(day: day, isHeading: false))
            ]
        }
        let read = order.shuffled().sorted { $0.2 > $1.2 }.map { "\($0.0)\($0.1 ? "h" : "c")" }
        #expect(read == ["0h", "0c", "1h", "1c", "2h", "2c", "3h", "3c", "4h", "4c", "5h", "5c", "6h", "6c"])
    }
}
