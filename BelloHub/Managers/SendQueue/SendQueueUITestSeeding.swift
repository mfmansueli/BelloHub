//
//  SendQueueUITestSeeding.swift
//  BelloHub
//

#if DEBUG
import Foundation

/// What `-uiSendQueue` adds for the send queue's UI tests (D176), relative to the launch moment, in São Paulo, with
/// every day and hour a working one so the hour the test runs never matters: Clara not back in a long while, Fabiana
/// with no phone, Diana's return waiting for 5 days, Elisa who missed her visit yesterday (four messages in Now, three
/// for one by one), Helena's return opened today (Done today) and Gabriela's birthday in 3 days (the next days).
/// `-uiSendQueueCalm` adds only Gabriela: nothing to send now. It goes with `-uiSeed onboarded`. DEBUG only.
enum SendQueueUITestSeeding {
    static let argument = "-uiSendQueue"
    static let calmArgument = "-uiSendQueueCalm"
    /// P6 (A28): with it, Helena has a form sent 3 days ago and not answered, so a "Reminder to answer" waits.
    static let formReminderArgument = "-uiFormReminder"
    static let reminderLinkID = fixed(0x300)
    static let timeZoneID = "America/Sao_Paulo"

    static let clara = fixed(1)
    static let diana = fixed(2)
    static let elisa = fixed(3)
    static let fabiana = fixed(4)
    static let gabriela = fixed(5)
    static let helena = fixed(6)

    @MainActor
    static func seedIfRequested(
        _ dependencies: AppDependencies, options: LaunchOptions,
        arguments: [String] = ProcessInfo.processInfo.arguments
    ) async {
        let isCalm = arguments.contains(calmArgument)
        guard arguments.contains(argument) || isCalm, !options.keepsState,
              let repository = dependencies.vault.repository else { return }
        let now = Date()
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(identifier: timeZoneID) ?? .current
        try? await dependencies.bookingSetup.saveAvailability(allDay)
        let today = calendar.startOfDay(for: now)
        let inThreeDays = calendar.date(byAdding: .day, value: 3, to: today) ?? today
        let birthday = Birthday(
            month: calendar.component(.month, from: inThreeDays), day: calendar.component(.day, from: inThreeDays)
        )
        _ = try? await repository.save(Client(
            id: gabriela, name: "Gabriela Nunes", phoneE164: "+5511955550205", birthday: birthday, createdAt: now
        ))
        guard !isCalm else { return }
        let opened = await seedBusyDay(into: repository, today: today, calendar: calendar, now: now)
        // Through the vault, as her tap writes it (D210): the seeded "opened" is in the store, not only on this device.
        let queue = SendQueueService(vault: dependencies.vault)
        queue.start(userID: UITestSeeding.userID)
        queue.markOpened([opened], clientID: helena, channel: .whatsapp)
        await queue.settle()
        queue.stop()
        guard arguments.contains(formReminderArgument) else { return }
        let sent = now.addingTimeInterval(-3 * 86_400)
        let link = FormLink(
            id: reminderLinkID, clientID: helena, target: .custom(formID: fixed(0x301), version: 1),
            title: "Skin follow-up", questionCount: 5, createdAt: sent,
            expiresAt: FormLinkRules.expiry(createdAt: sent), sharedAt: sent, answeredAt: nil
        )
        try? await repository.save(FormLinkRules.shared(link, via: .whatsApp, now: sent))
        await dependencies.inbox.formLinks.load()
    }

    /// The clients and visits of a full day; returns the occurrence of Helena's return, opened today.
    private static func seedBusyDay(
        into repository: any ClientRecordRepository, today: Date, calendar: Calendar, now: Date
    ) async -> String {
        let glow = Service(id: fixed(0x100), name: "Glow Facial", durationMinutes: 60, followUpWeeks: 4)
        try? await repository.save(glow)
        let people = [
            Client(id: clara, name: "Clara Nogueira", phoneE164: "+5511955550201", createdAt: now),
            Client(id: diana, name: "Diana Teixeira", phoneE164: "+5511955550202", createdAt: now),
            Client(id: elisa, name: "Elisa Prado", phoneE164: "+5511955550203", createdAt: now),
            Client(id: fabiana, name: "Fabiana Reis", createdAt: now),
            Client(id: helena, name: "Helena Dias", phoneE164: "+5511955550206", createdAt: now)
        ]
        for person in people { _ = try? await repository.save(person) }
        func visit(_ number: Int, _ client: UUID, daysAgo: Int, _ status: AppointmentStatus) -> Appointment {
            let day = calendar.date(byAdding: .day, value: -daysAgo, to: today) ?? today
            let start = calendar.date(bySettingHour: 10, minute: 0, second: 0, of: day) ?? day
            return Appointment(
                id: fixed(0x200 + number), clientID: client, serviceID: glow.id, serviceName: glow.name,
                startsAt: start, endsAt: start.addingTimeInterval(3600), status: status,
                createdAt: start.addingTimeInterval(-7 * 86_400)
            )
        }
        let helenaVisit = visit(6, helena, daysAgo: 33, .completed)
        let visits = [
            visit(1, clara, daysAgo: 80, .completed), visit(2, diana, daysAgo: 30, .completed),
            visit(3, elisa, daysAgo: 1, .noShow), visit(4, fabiana, daysAgo: 31, .completed), helenaVisit
        ]
        for item in visits { try? await repository.save(item) }
        return "returnDue:\(helena.uuidString):\(Int(helenaVisit.startsAt.timeIntervalSince1970))"
    }

    /// Every day, all day: the night rule (21:00 to 8:00) still holds, days off never move a message.
    private static var allDay: AvailabilitySettings {
        AvailabilitySettings(
            weekly: (1...7).map { AvailabilityRule(weekday: $0, startMinutes: 0, endMinutes: 23 * 60 + 59) },
            breaks: [], daysOff: [], bufferMinutes: 0, minNoticeHours: 0, maxDaysAhead: 60, timeZoneID: timeZoneID
        )
    }

    private static func fixed(_ number: Int) -> UUID {
        UUID(uuidString: String(format: "5E9D0000-0000-4000-8000-%012X", number)) ?? UUID()
    }
}
#endif
