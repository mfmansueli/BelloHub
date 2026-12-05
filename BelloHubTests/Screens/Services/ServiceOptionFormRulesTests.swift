//
//  ServiceOptionFormRulesTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

@Suite("ServiceOptionFormRules")
struct ServiceOptionFormRulesTests {
    private let english = Locale(identifier: "en_US")

    private func makeDraft(_ name: String, minutes: Int = 15, price: String = "60") -> ServiceOptionDraft {
        var draft = ServiceOptionDraft()
        draft.name = name
        draft.minutes = minutes
        draft.priceText = price
        return draft
    }

    @Test("A new option goes last with its time and price")
    func adding() throws {
        let first = try #require(ServiceOptionFormRules.saving(makeDraft("Underarm"), in: [], locale: english))
        let both = try #require(ServiceOptionFormRules.saving(
            makeDraft("Upper lip", minutes: 10, price: "40"), in: first, locale: english
        ))
        #expect(both.map(\.name) == ["Underarm", "Upper lip"])
        #expect(both.map(\.position) == [0, 1])
        #expect(both[1].minutes == 10 && both[1].priceAmount == 40)
    }

    @Test("A name another option has, an empty name and a wrong price are refused")
    func issues() throws {
        let options = try #require(ServiceOptionFormRules.saving(makeDraft("Underarm"), in: [], locale: english))
        #expect(ServiceOptionFormRules.issues(in: makeDraft("UNDERARM"), among: options, locale: english)
            == [.nameTaken])
        #expect(ServiceOptionFormRules.issues(in: makeDraft(" "), among: options, locale: english) == [.nameEmpty])
        #expect(ServiceOptionFormRules.issues(in: makeDraft("Legs", price: "x"), among: options, locale: english)
            == [.priceInvalid])
        #expect(ServiceOptionFormRules.issues(
            in: makeDraft("Underarm"), among: options, editing: options[0].id, locale: english
        ).isEmpty)
    }

    @Test("Changing keeps the id and place; removing renumbers")
    func changeAndRemove() throws {
        let one = try #require(ServiceOptionFormRules.saving(makeDraft("A"), in: [], locale: english))
        let two = try #require(ServiceOptionFormRules.saving(makeDraft("B"), in: one, locale: english))
        let changed = try #require(ServiceOptionFormRules.saving(
            makeDraft("A2", minutes: 30), in: two, editing: two[0].id, locale: english
        ))
        #expect(changed[0].id == two[0].id && changed[0].name == "A2" && changed[0].minutes == 30)
        let removed = ServiceOptionFormRules.removing(two[0].id, from: changed)
        #expect(removed.map(\.name) == ["B"] && removed[0].position == 0)
    }

    @Test("No more than the server takes")
    func maximum() {
        let full = (0..<ServiceOptionRules.maximumOptions)
            .map { ServiceOption(name: "O\($0)", minutes: 10, position: $0) }
        #expect(!ServiceOptionFormRules.canAdd(to: full))
        #expect(ServiceOptionFormRules.saving(makeDraft("New"), in: full, locale: english) == nil)
    }

    @Test("The form shows four rows, then the rest behind one row")
    func visible() {
        let six = (0..<6).map { ServiceOption(name: "O\($0)", minutes: 10, position: $0) }
        #expect(ServiceOptionFormRules.visible(six, showsAll: false).hidden == 2)
        #expect(ServiceOptionFormRules.visible(Array(six.prefix(5)), showsAll: false).hidden == 0)
        #expect(ServiceOptionFormRules.visible(six, showsAll: true).hidden == 0)
    }
}
