//
//  ClientNewsTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

@Suite("ClientNews")
struct ClientNewsTests {
    private let client = UUID()

    @Test("Only her own check-ins and health forms count, newest first")
    func itemsAreHersNewestFirst() {
        let messages = [
            makeCheckinMessage(id: "old", clientID: client, receivedAt: TestClock.days(-3)),
            makeCheckinMessage(id: "other", clientID: UUID(), receivedAt: TestClock.days(-1)),
            makeCheckinMessage(id: "nobody", clientID: nil, receivedAt: TestClock.days(-1))
        ]
        let imports = [HealthFormImport(id: "form", clientID: client, formID: UUID(), at: TestClock.days(-2))]
        let items = ClientNews.items(clientID: client, messages: messages, imports: imports)
        #expect(items.map(\.id) == ["form", "old"])
        #expect(items.map(\.kind) == [.healthForm, .checkin])
    }

    @Test("A check-in that only looks like hers is not counted until she confirms")
    func likelyMatchIsNotNews() {
        var message = makeCheckinMessage(clientID: nil)
        message.likely = MailboxClientMatch(clientID: client)
        #expect(ClientNews.items(clientID: client, messages: [message], imports: []).isEmpty)
    }

    @Test("A data request is never a thing to see in the record")
    func dataRequestIsNotNews() {
        var message = MailboxMessage(
            id: "r", bookingId: "b", content: .dataRequest(request: "copy", name: "Ana", phone: "1", note: nil),
            receivedAt: TestClock.now, submittedAt: nil
        )
        message.match = MailboxClientMatch(clientID: client)
        #expect(ClientNews.items(clientID: client, messages: [message], imports: []).isEmpty)
    }

    @Test("FORMS-C's answers join through the one hook and sort with the rest")
    func answersJoin() {
        let answer = ClientNewsItem(id: "a", kind: .formAnswer, at: TestClock.now, target: .formAnswer(id: UUID()))
        let items = ClientNews.items(
            clientID: client, messages: [makeCheckinMessage(clientID: client)], imports: [], answers: [answer]
        )
        #expect(items.first == answer)
    }

    @Test("No news, no line; one thing opens it; several say how many and which kinds")
    func line() {
        #expect(ClientNews.line([]) == nil)
        let checkin = ClientNews.items(clientID: client, messages: [makeCheckinMessage(clientID: client)], imports: [])
        #expect(ClientNews.line(checkin) == .one(checkin[0]))
        let many = ClientNews.items(
            clientID: client,
            messages: [makeCheckinMessage(clientID: client), makeCheckinMessage(clientID: client)],
            imports: [HealthFormImport(id: "f", clientID: client, formID: UUID(), at: TestClock.now)]
        )
        #expect(ClientNews.line(many) == .several(count: 3, kinds: [.checkin, .healthForm]))
    }

    @Test("The list knows which clients have something new, and of which kind")
    func clientsWithNews() {
        let other = UUID()
        let result = ClientNews.clientsWithNews(
            messages: [makeCheckinMessage(clientID: client), makeCheckinMessage(clientID: nil)],
            imports: [HealthFormImport(id: "f", clientID: other, formID: UUID(), at: TestClock.now)],
            answers: [.formAnswer: [client]]
        )
        #expect(result == [client: [.checkin, .formAnswer], other: [.healthForm]])
    }
}
