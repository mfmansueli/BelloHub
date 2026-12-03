//
//  XCUIApplication+Boards.swift
//  BelloHubUITests
//

import XCTest

extension XCUIApplication {
    /// The people, visits and records of `RecordBoardsUITestSeeding` (the approved boards' example day).
    enum BoardSeed {
        static let marina = id("0001")
        static let renata = id("0003")
        static let marinaVisit = id("0101")
        static let juliaVisit = id("0102")
        static let renataVisit = id("0103")
        static let oldRecord = id("0201")
        static let todayRecord = id("0202")
        static let skinField = "clientProfile.knowledge.field.custom-boards-skin"

        private static func id(_ number: String) -> String { "B0A2D500-0000-4000-8000-00000000\(number)" }
    }

    /// Launch arguments for the boards' day. `words` are `RecordBoardsUITestSeeding`'s, comma-separated.
    static func boardArguments(_ words: String = "plain", _ more: [String] = []) -> [String] {
        ["-uiSeed", "onboarded", "-uiBoards", words] + more
    }

    /// Launches on the boards' day and opens one client's record from the Clients tab.
    @MainActor
    static func launchedOnBoardClient(
        _ name: String = "Marina", words: String = "plain", arguments: [String] = [],
        file: StaticString = #filePath, line: UInt = #line
    ) -> XCUIApplication {
        let app = launchedForUITests(locale: "pt-BR", arguments: boardArguments(words, arguments))
        app.openBoardClient(name, file: file, line: line)
        return app
    }

    @MainActor
    func openBoardClient(_ name: String, file: StaticString = #filePath, line: UInt = #line) {
        openClientsTab()
        let row = clientRows.matching(NSPredicate(format: "label CONTAINS %@", name)).firstMatch
        XCTAssertTrue(row.waitToExist(timeout: 15), "no \(name) on the list", file: file, line: line)
        row.tap()
        XCTAssertTrue(staticTexts["clientProfile.name"].waitToExist(timeout: 10), "no record", file: file, line: line)
    }
}
