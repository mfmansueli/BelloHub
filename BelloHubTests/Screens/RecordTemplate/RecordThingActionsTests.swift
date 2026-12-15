//
//  RecordThingActionsTests.swift
//  BelloHubTests
//

import Testing
@testable import BelloHub

/// D363 on What to record: which rows offer Edit, Delete and Switch off.
@Suite("RecordThing actions")
struct RecordThingActionsTests {
    private func makeField(custom: Bool) -> RecordThing {
        .field(RecordFieldSetting(
            profession: .esthetician, key: custom ? "custom-1" : "est.skin", customName: custom ? "Mood" : nil,
            isOn: true
        ))
    }

    @Test func herOwnFieldOpensItsSheetCanBeDeletedAndSwitchedOff() {
        let thing = makeField(custom: true)
        #expect(thing.opensSheet)
        #expect(thing.canDelete)
        #expect(thing.canSwitchOff)
    }

    @Test func aProfessionFieldIsEditedAndSwitchedOffButNeverDeleted() {
        let thing = makeField(custom: false)
        #expect(thing.opensSheet)
        #expect(!thing.canDelete)
        #expect(thing.canSwitchOff)
    }

    @Test func theVisitsOwnThingsSwitchOffAndOnlyTheOnesWithWordsOpenASheet() {
        for builtIn in BuiltInThing.things(in: .visit) {
            let thing = RecordThing.builtIn(builtIn)
            #expect(thing.canSwitchOff, "\(builtIn)")
            #expect(!thing.canDelete, "\(builtIn)")
            #expect(thing.opensSheet == (builtIn.list != nil), "\(builtIn)")
        }
        #expect(RecordThing.builtIn(.reaction).opensSheet)
        #expect(!RecordThing.builtIn(.notes).opensSheet)
    }

    @Test func theClientsOwnThingsOfferOnlyEdit() {
        for builtIn in BuiltInThing.things(in: .client) {
            let thing = RecordThing.builtIn(builtIn)
            #expect(!thing.canSwitchOff, "\(builtIn)")
            #expect(!thing.canDelete, "\(builtIn)")
        }
        #expect(RecordThing.builtIn(.allergy).opensSheet)
        #expect(RecordThing.builtIn(.sensitivity).opensSheet)
        #expect(!RecordThing.builtIn(.importantNote).opensSheet)
    }
}
