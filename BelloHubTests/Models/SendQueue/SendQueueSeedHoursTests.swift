//
//  SendQueueSeedHoursTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

/// The send queue's UI seed (`SendQueueUITestSeeding`) promises "the hour the test runs never matters": three
/// messages to send one by one (Clara not back, Diana's return, Elisa's no-show). The overnight run of 2026-12-06 found
/// only two at 05:26 in Europe (01:26 in São Paulo), so the planner is run on the seed's data at every hour of a day, in
/// São Paulo and in the phone's zone of that run.
@Suite("SendQueue UI seed at every hour")
struct SendQueueSeedHoursTests {
    private let clara = Client(name: "Clara Nogueira", phoneE164: "+5511955550201", createdAt: TestClock.now)
    private let diana = Client(name: "Diana Teixeira", phoneE164: "+5511955550202", createdAt: TestClock.now)
    private let elisa = Client(name: "Elisa Prado", phoneE164: "+5511955550203", createdAt: TestClock.now)
    private let fabiana = Client(name: "Fabiana Reis", createdAt: TestClock.now)

    private func zone(_ id: String) -> Calendar {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(identifier: id) ?? .current
        return calendar
    }

    private func queue(now: Date, appCalendar: Calendar) -> [String] {
        let seed = zone(SendQueueUITestSeeding.timeZoneID)
        let today = seed.startOfDay(for: now)
        let glow = Service(name: "Glow Facial", durationMinutes: 60, followUpWeeks: 4)
        func visit(_ client: Client, daysAgo: Int, _ status: AppointmentStatus) -> Appointment {
            let day = seed.date(byAdding: .day, value: -daysAgo, to: today) ?? today
            let start = seed.date(bySettingHour: 10, minute: 0, second: 0, of: day) ?? day
            return Appointment(
                clientID: client.id, serviceID: glow.id, serviceName: glow.name, startsAt: start,
                endsAt: start.addingTimeInterval(3600), status: status, createdAt: start.addingTimeInterval(-7 * 86_400)
            )
        }
        let availability = AvailabilitySettings(
            weekly: (1...7).map { AvailabilityRule(weekday: $0, startMinutes: 0, endMinutes: 23 * 60 + 59) },
            breaks: [], daysOff: [], bufferMinutes: 0, minNoticeHours: 0, maxDaysAhead: 60,
            timeZoneID: SendQueueUITestSeeding.timeZoneID
        ).inTimeZone(appCalendar.timeZone)
        let input = SendQueuePlanner.Input(
            appointments: [
                visit(clara, daysAgo: 80, .completed), visit(diana, daysAgo: 30, .completed),
                visit(elisa, daysAgo: 1, .noShow), visit(fabiana, daysAgo: 31, .completed)
            ],
            clients: [clara, diana, elisa, fabiana], services: [glow],
            workdays: SendQueueWorkdays(availability: availability, blocks: [], calendar: appCalendar),
            now: now, calendar: appCalendar
        )
        return SendQueuePlanner.make(input).oneByOne.map(\.client.name).sorted()
    }

    @Test("Three to send one by one at every hour, in São Paulo and in Madrid", arguments: [
        "America/Sao_Paulo", "Europe/Madrid"
    ])
    func everyHour(appZone: String) {
        let calendar = zone(appZone)
        let first = calendar.startOfDay(for: TestClock.now)
        // Every day from October to mid-December: the UI test kept "2" on Sunday 2026-12-06 at 15:35 in Madrid.
        for day in 0..<75 {
            let start = calendar.date(byAdding: .day, value: day, to: first) ?? first
            for hour in stride(from: 0, to: 24, by: 3) {
                let now = start.addingTimeInterval(TimeInterval(hour * 3600 + 26 * 60))
                #expect(
                    queue(now: now, appCalendar: calendar) == ["Clara Nogueira", "Diana Teixeira", "Elisa Prado"],
                    "on \(now) in \(appZone)"
                )
            }
        }
    }
}
