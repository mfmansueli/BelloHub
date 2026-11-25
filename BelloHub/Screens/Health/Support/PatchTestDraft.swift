//
//  PatchTestDraft.swift
//  BelloHub
//

import Foundation

/// What the professional has entered in the "Record patch test" sheet. The result starts unchosen (CLI-05): saving an
/// untouched sheet must never record an outcome she did not pick.
struct PatchTestDraft: Equatable, Sendable {
    var product = ""
    var area = ""
    var testedAt: Date
    var observedHours = 24
    var result: PatchTestResult?
    var notes = ""

    init(testedAt: Date) {
        self.testedAt = testedAt
    }
}
