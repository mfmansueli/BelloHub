//
//  CSVTableTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Testing

@Suite("CSVTable")
struct CSVTableTests {
    @Test("A cell a spreadsheet would run as a formula is only text", arguments: [
        ("=HYPERLINK(1)", "'=HYPERLINK(1)"), ("+SUM(1)", "'+SUM(1)"), ("-cmd|' /C calc'!A0", "'-cmd|' /C calc'!A0"),
        ("@SUM(A1)", "'@SUM(A1)"), ("  =1+1", "'  =1+1"), ("\t=1+1", "'\t=1+1"), ("=", "'="),
        ("- no steam", "'- no steam")
    ])
    func formulas(_ cell: String, _ written: String) {
        #expect(CSVTable.escaped(cell) == written)
    }

    @Test("A formula that also needs quotes gets both")
    func formulaWithQuotes() {
        #expect(CSVTable.escaped("=A1,\"x\"") == "\"'=A1,\"\"x\"\"\"")
        #expect(CSVTable.escaped("\n=1+1") == "\"'\n=1+1\"")
    }

    @Test("Phones, numbers, birthdays and ordinary words stay as they are, so the import reads them back", arguments: [
        "+5511987654321", "+8109012345678", "+0123456789", "11 98765", "+55 (11) 98765-4321", "-5", "--05-14",
        "1990-05-14", "Ana", "a=b", "ana@example.com", "", "  "
    ])
    func untouched(_ cell: String) {
        #expect(CSVTable.escaped(cell) == cell)
    }

    @Test("Every row goes through it, the header too, and the cells in memory keep her words")
    func wholeTable() {
        let table = CSVTable(header: ["=Name", "Note"], rows: [["Ana", "@home"]])
        #expect(table.text == "'=Name,Note\r\nAna,'@home\r\n")
        #expect(table.rows == [["Ana", "@home"]])
    }
}
