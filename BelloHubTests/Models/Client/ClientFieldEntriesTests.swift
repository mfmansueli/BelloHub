//
//  ClientFieldEntriesTests.swift
//  BelloHubTests
//

import Foundation
import Testing
@testable import BelloHub

@Suite("Client field entries")
struct ClientFieldEntriesTests {
    private let start = Date(timeIntervalSince1970: 1_790_000_000)

    private func makeEntry(_ key: String, _ value: String) -> RecordFieldEntry {
        RecordFieldEntry(key: key, name: "Field \(key)", kind: .text, value: value)
    }

    private func makeClient(_ entries: [RecordFieldEntry]?) -> Client {
        Client(name: "Ana", createdAt: start, fieldEntries: entries)
    }

    @Test("Her client fields are sealed with the private part and come back the same")
    func sealedRoundTrip() throws {
        let client = makeClient([makeEntry("custom-skin", "Mixed")])
        let split = try VaultCoding.split(client)
        let plain = try #require(try JSONSerialization.jsonObject(with: split.plain) as? [String: Any])
        #expect(plain["fieldEntries"] == nil)
        let back = try VaultCoding.merge(Client.self, plain: split.plain, sensitive: split.sensitive)
        #expect(back.fieldEntries == client.fieldEntries)
    }

    @Test("A client saved before client fields existed reads as having none")
    func olderClientDecodes() throws {
        var object = try #require(
            try JSONSerialization.jsonObject(with: JSONEncoder().encode(makeClient(nil))) as? [String: Any]
        )
        object.removeValue(forKey: "fieldEntries")
        let data = try JSONSerialization.data(withJSONObject: object)
        let decoded = try JSONDecoder().decode(Client.self, from: data)
        #expect(decoded.fieldEntries == nil)
    }

    @Test("A merge keeps the kept answer and adds the other profile's answers she had nowhere else")
    func mergeKeepsEveryAnswer() {
        let kept = makeClient([makeEntry("a", "Kept"), makeEntry("b", "  ")])
        let other = makeClient([makeEntry("a", "Other"), makeEntry("b", "From other"), makeEntry("c", "Only here")])
        let merged = ClientMerger.merged(keeping: kept, merging: other)
        #expect(merged.fieldEntries?.map(\.value) == ["Kept", "From other", "Only here"])
    }

    @Test("A merge of two profiles without client fields keeps none")
    func mergeWithoutFields() {
        #expect(ClientMerger.merged(keeping: makeClient(nil), merging: makeClient(nil)).fieldEntries == nil)
    }
}
