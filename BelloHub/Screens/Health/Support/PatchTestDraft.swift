//
//  PatchTestDraft.swift
//  BelloHub
//

import Foundation

/// What the professional has entered in the "Record patch test" sheet. The result starts unchosen (CLI-05): saving an
/// untouched sheet must never record an outcome she did not pick. Opening a saved test (CLI-05, second half) starts
/// from what she saved, and nothing else: no field is filled in for her.
struct PatchTestDraft: Equatable, Sendable {
    var product = ""
    var area = ""
    var testedAt: Date
    var observedHours = 24
    var result: PatchTestResult?
    /// "See later" (D188 H2.6): saved with no result, it waits in Documents → Waiting until she notes one.
    var seesLater = false
    var notes = ""

    init(testedAt: Date) {
        self.testedAt = testedAt
    }

    /// A saved test opened again: every field as she saved it, empty text where she left it empty.
    init(editing patchTest: PatchTest) {
        product = patchTest.product
        area = patchTest.area ?? ""
        testedAt = patchTest.testedAt
        observedHours = patchTest.observedHours
        result = patchTest.result
        seesLater = patchTest.result == nil
        notes = patchTest.notes ?? ""
    }

    /// The Result control's value: "See later", a result, or nothing chosen yet.
    var choice: PatchTestChoice? {
        get { seesLater ? .later : result.map(PatchTestChoice.init) }
        set {
            seesLater = newValue == .later
            result = newValue?.result
        }
    }
}
