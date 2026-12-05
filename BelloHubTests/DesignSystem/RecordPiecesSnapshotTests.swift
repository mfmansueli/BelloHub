//
//  RecordPiecesSnapshotTests.swift
//  BelloHubTests
//

@testable import BelloHub
import SwiftUI
import Testing

/// The shared pieces of the record's new look (D161), drawn with real words in every snapshot cell: the round actions,
/// the timeline row and "Add" in a section header. `FilterMenu` is a system menu, which a picture cannot draw.
@MainActor
@Suite("Record pieces snapshots")
struct RecordPiecesSnapshotTests {
    @Test("The round actions fit in every language, theme, text size and width")
    func roundActions() async {
        await ComponentSnapshot("RoundActionRow")
            .state("four") { context in RoundActionRow(actions: actions(in: context, count: 4)) }
            .state("two, with no phone") { context in RoundActionRow(actions: actions(in: context, count: 2)) }
            .sweep()
    }

    private func actions(in context: SnapshotContext, count: Int) -> [RoundAction] {
        let all: [(Icon, String)] = [
            (.calendar, "clientRecord.action.book"), (.register, "clientRecord.action.register"),
            (.chat, "clientProfile.message"), (.phone, "clientProfile.call")
        ]
        return all.prefix(count).enumerated().map { index, item in
            RoundAction(
                id: item.1, icon: item.0, title: Text(verbatim: context.string(item.1)), isMain: index == 1
            ) {}
        }
    }

    @Test("A timeline row fits in every language, theme, text size and width")
    func timelineRow() async {
        await ComponentSnapshot("TimelineRow")
            .state("a visit and one with no day") { context in
                VStack(spacing: 0) {
                    TimelineRow(
                        day: "28", month: context.formatters.monthShort(TestClock.now),
                        date: context.formatters.dayMonth(TestClock.now), dot: .area(.clients)
                    ) {
                        Text(verbatim: context.string("clientRecord.pending.fill")).font(Typography.bodyStrong)
                    }
                    TimelineRow(day: nil, month: nil, date: "", dot: .hollow, isLast: true) {
                        Text(verbatim: context.string("clientRecord.visit.writtenThatDay")).font(Typography.meta)
                    }
                }
            }
            .sweep()
    }

    @Test("Add in a section header fits in every language, theme, text size and width")
    func add() async {
        await ComponentSnapshot("SectionHeaderAdd")
            .state("add") { context in
                SectionHeader(
                    title: Text(verbatim: context.string("clientRecord.info.plans")),
                    trailing: .add(identifier: "add") {}
                )
            }
            .state("a list of More") { context in
                SectionHeader(
                    title: Text(verbatim: context.string("credentials.section.yours")),
                    trailing: .add(identifier: "add", hint: Text(verbatim: context.string("credentials.add"))) {},
                    placement: .inline
                )
            }
            .sweep()
    }
}
