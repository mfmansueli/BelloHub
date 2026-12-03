//
//  ClientRecordSnapshotTests.swift
//  BelloHubTests
//

@testable import BelloHub
import SwiftUI
import Testing

/// The client record's new cards and rows (D128) in every snapshot cell (`ComponentSnapshot`): a History event card
/// with each chip, "What changed in your records", and the "Para ver" line with one and with several new things.
@MainActor
@Suite("Client record snapshots")
struct ClientRecordSnapshotTests {
    @Test("A History event card fits in every language, theme, text size and width")
    func eventCard() async {
        await ComponentSnapshot("RecordEventCard")
            .state("check-in to see") { _ in
                RecordEventCard(
                    kindAndDay: "Check-in · Nov 12", title: Text(CheckinFeeling.irritated.title),
                    detail: "“A little red around the eyes in the evening”", chip: .toSee, identifier: "card",
                    onOpen: {}
                )
            }
            .state("answer reviewed") { _ in
                RecordEventCard(
                    kindAndDay: "Answer · Oct 3", title: Text(verbatim: "Skin assessment"),
                    detail: "Version 2 · Combination skin", chip: .reviewed, identifier: "card", onOpen: nil
                )
            }
            .sweep()
    }

    @Test("What changed in your records fits in every language, theme, text size and width")
    func changes() async {
        let first = RecordFieldEntry(key: "skin", name: "Skin type", kind: .text, value: "Oily")
        let last = RecordFieldEntry(key: "skin", name: "Skin type", kind: .text, value: "Combination, less shine")
        let change = RecordChange(
            key: "skin", name: "Skin type", from: .init(date: TestClock.days(-84), entry: first),
            to: .init(date: TestClock.days(-1), entry: last)
        )
        var kept = change
        kept.isFromAnswer = true
        await ComponentSnapshot("RecordChangesCard")
            .state("one change") { context in RecordChangesCard(changes: [change], formatters: context.formatters) }
            .state("kept from an answer") { context in
                RecordChangesCard(changes: [kept], formatters: context.formatters)
            }
            .sweep()
    }

    @Test("The Para ver line fits in every language, theme, text size and width")
    func newsLine() async {
        let item = ClientNewsItem(id: "a", kind: .healthForm, at: TestClock.days(-1),
                                  target: .formAnswer(id: UUID()))
        await ComponentSnapshot("ClientNewsLine")
            .state("one") { context in
                ClientNewsLine(line: .one(item), formatters: context.formatters, now: TestClock.now, onOpen: {})
            }
            .state("several") { context in
                ClientNewsLine(line: .several(count: 3, kinds: [.checkin, .healthForm, .formAnswer]),
                               formatters: context.formatters, now: TestClock.now, onOpen: {})
            }
            .sweep()
    }
}
