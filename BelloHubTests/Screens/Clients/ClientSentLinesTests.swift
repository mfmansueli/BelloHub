//
//  ClientSentLinesTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

@Suite("ClientSentLines")
struct ClientSentLinesTests {
    private let calendar = TestClock.calendar()

    private func sentPhoto(_ takenAt: Date, fromClient: Bool = true) -> Photo {
        var photo = makePhoto(takenAt: takenAt)
        photo.fromClient = fromClient
        return photo
    }

    private func sentFile(_ createdAt: Date, fromClient: Bool = true) -> ClientFile {
        ClientFile(
            clientID: UUID(), createdAt: createdAt, fromClient: fromClient,
            document: ConsentDocument(kind: .file, fileName: "exam.pdf", contentType: "com.adobe.pdf", data: Data([1]))
        )
    }

    @Test("What the client sent on one day is one line with how many photos and files, newest day first")
    func oneLineADay() {
        let today = TestClock.now
        let lines = ClientSentLines.make(
            photos: [sentPhoto(today), sentPhoto(today.addingTimeInterval(-60)), sentPhoto(TestClock.days(-3))],
            files: [sentFile(today)], calendar: calendar
        )
        #expect(lines.count == 2)
        #expect(lines.first?.photos == 2 && lines.first?.files == 1 && lines.first?.at == today)
        #expect(lines.last?.photos == 1 && lines.last?.files == 0)
    }

    @Test("What the professional added herself is not a line")
    func onlyTheClients() {
        let lines = ClientSentLines.make(
            photos: [sentPhoto(TestClock.now, fromClient: false)], files: [sentFile(TestClock.now, fromClient: false)],
            calendar: calendar
        )
        #expect(lines.isEmpty)
    }

    @Test("History files the lines and signed consents under Answers")
    func underAnswers() {
        let line = ClientSentLine(id: "d1", at: TestClock.now, photos: 1, files: 0)
        var input = RecordTimelineBuilder.Input()
        input.clientSent = [line]
        input.signedConsents = [makeConsentRecord(daysAgo: 1)]
        let items = RecordTimelineBuilder.items(input)
        #expect(items.count == 2)
        #expect(items.allSatisfy { $0.filter == .answers && !$0.isNew })
        #expect(items.first?.content == .clientSent(line))
    }
}
