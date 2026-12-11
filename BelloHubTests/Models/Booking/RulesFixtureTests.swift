//
//  RulesFixtureTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

/// The shared rules fixture (`firebase/functions/test/fixtures/rules.fixture.json`, written by
/// `firebase/scripts/rules-fixtures/generate.sh` from these Swift types) read back by the app's own tests: a Swift
/// change that was not regenerated fails here, and the TypeScript tests fail on a server change that was not mirrored.
/// So Booking page's "What clients see" and her page always offer the same times (MR-BB6 to BB10).
@Suite("Rules fixture")
struct RulesFixtureTests {
    // MARK: - The file

    struct Fixture: Decodable {
        let freeSlots: [SlotCase]
        let slotPreview: [SlotCase]
    }

    struct SlotCase: Decodable {
        let name: String
        let input: Input
        let expected: [String]
        let recommended: [String]
        let preview: Preview?
    }

    struct Input: Decodable {
        let now: String
        let day: String
        let durationMinutes: Int
        let stepMinutes: Int
        let settings: Settings
        let appointments: [[Part]]
        let blocks: [[String]]
        let timing: Timing
        let compact: Bool
        let shortestOfferMinutes: Int
    }

    struct Settings: Decodable {
        struct Weekly: Decodable { let weekday: Int, startMinutes: Int, endMinutes: Int }
        struct Break: Decodable { let weekday: Int?, startMinutes: Int, endMinutes: Int }
        struct Off: Decodable { let startDate: String, endDate: String }
        let weekly: [Weekly]
        let breaks: [Break]
        let daysOff: [Off]
        let bufferMinutes: Int
        let minNoticeHours: Int
        let maxDaysAhead: Int
        let timeZoneID: String
    }

    struct Timing: Decodable {
        let prepMinutes: Int, cleanupMinutes: Int, processingStartMinutes: Int, processingMinutes: Int
        var value: VisitTiming {
            VisitTiming(
                prepMinutes: prepMinutes, cleanupMinutes: cleanupMinutes,
                processingStartMinutes: processingStartMinutes, processingMinutes: processingMinutes
            )
        }
    }

    /// An appointment is [start, end] or [start, end, timing].
    enum Part: Decodable {
        case instant(String)
        case timing(Timing)
        init(from decoder: any Decoder) throws {
            let container = try decoder.singleValueContainer()
            if let text = try? container.decode(String.self) { self = .instant(text) } else {
                self = .timing(try container.decode(Timing.self))
            }
        }
    }

    struct Preview: Decodable {
        struct ServiceLine: Decodable { let name: String, durationMinutes: Int, position: Int }
        let now: String
        let stepMinutes: Int
        let compact: Bool
        let minNoticeHours: Int
        let services: [ServiceLine]
        let shownFirst: [String]
        let alsoBookable: [String]
    }

    static let fixture: Fixture? = {
        let root = URL(fileURLWithPath: #filePath)
            .deletingLastPathComponent().deletingLastPathComponent().deletingLastPathComponent()
            .deletingLastPathComponent()
        let url = root.appending(path: "firebase/functions/test/fixtures/rules.fixture.json")
        guard let data = try? Data(contentsOf: url) else { return nil }
        return try? JSONDecoder().decode(Fixture.self, from: data)
    }()

    // MARK: - Tests

    @Test("The fixture is there and has the calculator and preview cases")
    func readable() throws {
        let fixture = try #require(Self.fixture, "rules.fixture.json could not be read")
        #expect(fixture.freeSlots.count > 80)
        #expect(fixture.slotPreview.count >= 3)
    }

    @Test("FreeSlotsCalculator still answers every case the server is tested against")
    func freeSlots() throws {
        let fixture = try #require(Self.fixture)
        for test in fixture.freeSlots {
            let plan = FreeSlotsCalculator.plan(for: Self.request(test.input))
            #expect(plan.all.map(Self.iso) == test.expected, "\(test.name)")
            #expect(plan.recommended.map(Self.iso) == test.recommended, "\(test.name)")
        }
    }

    @Test("Booking page's preview shows the times her page offers (canvas: 10:45, 11:00, 13:00…)")
    func slotPreview() throws {
        let fixture = try #require(Self.fixture)
        for test in fixture.slotPreview {
            let preview = try #require(test.preview, "\(test.name)")
            var settings = Self.settings(test.input.settings)
            settings.minNoticeHours = preview.minNoticeHours
            settings.slotStepMinutes = preview.stepMinutes
            settings.compactDay = preview.compact
            let services = preview.services.map {
                Service(name: $0.name, durationMinutes: $0.durationMinutes, priceAmount: 50, position: $0.position)
            }
            let built = try #require(
                SlotPreviewBuilder.preview(settings: settings, services: services, now: Self.date(preview.now)),
                "\(test.name)"
            )
            #expect(built.shownFirst.map(Self.iso) == preview.shownFirst, "\(test.name)")
            #expect(built.alsoBookable.map(Self.iso) == preview.alsoBookable, "\(test.name)")
            // And the server's input for that day gives the same answer here.
            let plan = FreeSlotsCalculator.plan(for: Self.request(test.input))
            #expect(plan.recommended.map(Self.iso) == preview.shownFirst, "\(test.name)")
            #expect(plan.more.map(Self.iso) == preview.alsoBookable, "\(test.name)")
        }
    }

    // MARK: - Building the input

    private static func request(_ input: Input) -> FreeSlotsRequest {
        let settings = settings(input.settings)
        let appointments = input.appointments.compactMap { parts -> TimedInterval? in
            guard parts.count >= 2, case .instant(let start) = parts[0], case .instant(let end) = parts[1] else {
                return nil
            }
            var timing = VisitTiming.noExtraTime
            if parts.count > 2, case .timing(let value) = parts[2] { timing = value.value }
            return TimedInterval(DateInterval(start: date(start), end: date(end)), timing: timing)
        }
        return FreeSlotsRequest(
            day: local("\(input.day) 12:00", input.settings.timeZoneID), durationMinutes: input.durationMinutes,
            now: date(input.now), settings: settings, appointments: appointments,
            blocks: input.blocks.map { DateInterval(start: date($0[0]), end: date($0[1])) },
            stepMinutes: input.stepMinutes, timing: input.timing.value, compact: input.compact,
            shortestOfferMinutes: input.shortestOfferMinutes
        )
    }

    private static func settings(_ value: Settings) -> AvailabilitySettings {
        AvailabilitySettings(
            weekly: value.weekly.map {
                AvailabilityRule(weekday: $0.weekday, startMinutes: $0.startMinutes, endMinutes: $0.endMinutes)
            },
            breaks: value.breaks.map {
                BreakRule(weekday: $0.weekday, startMinutes: $0.startMinutes, endMinutes: $0.endMinutes, label: "")
            },
            daysOff: value.daysOff.map {
                DayOff(
                    id: UUID(), startDate: local("\($0.startDate) 00:00", value.timeZoneID),
                    endDate: local("\($0.endDate) 00:00", value.timeZoneID), kind: .dayOff
                )
            },
            bufferMinutes: value.bufferMinutes, minNoticeHours: value.minNoticeHours,
            maxDaysAhead: value.maxDaysAhead, timeZoneID: value.timeZoneID
        )
    }

    private static func local(_ text: String, _ zoneID: String) -> Date {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.timeZone = TimeZone(identifier: zoneID)
        formatter.dateFormat = "yyyy-MM-dd HH:mm"
        return formatter.date(from: text) ?? .distantPast
    }

    /// The fixture's instants: "2026-10-06T13:45:00.000Z", as `generate.sh` writes them.
    private static func formatter() -> ISO8601DateFormatter {
        let formatter = ISO8601DateFormatter()
        formatter.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
        formatter.timeZone = TimeZone(secondsFromGMT: 0)
        return formatter
    }

    private static func date(_ text: String) -> Date { formatter().date(from: text) ?? .distantPast }

    private static func iso(_ date: Date) -> String { formatter().string(from: date) }
}
