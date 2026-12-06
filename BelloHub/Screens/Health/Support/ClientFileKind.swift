//
//  ClientFileKind.swift
//  BelloHub
//

import Foundation

/// One "What is it" chip of the File sheet (D188 H2.5): an exam, a report, a prescription, then what her professions
/// keep (`fileSuggestions` in the profession catalog: "Medical clearance" for massage and esthetics, "Recent exams" for
/// injectables and foot care), then Other. The words are what the file is called when she gives it no name.
struct ClientFileKind: Identifiable, Hashable, Sendable {
    let id: String
    let title: String
}
