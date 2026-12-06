//
//  ClientDocument.swift
//  BelloHub
//

import Foundation

/// One line of the record's Documents (D161 D1): a form link, a health form, a form's answer, a consent, a patch test
/// or a file (D188 H2.5).
enum ClientDocument: Identifiable, Hashable, Sendable {
    case link(ClientFormLinkStatus)
    case healthForm(HealthForm)
    case answer(ClientFormAnswerLine)
    case consent(ConsentRecord)
    case patchTest(PatchTest)
    case file(ClientFile)

    /// Links have no UUID, so each id says its kind.
    var id: String {
        switch self {
        case .link(let link): "link.\(link.id)"
        case .healthForm(let form): "form.\(form.id.uuidString)"
        case .answer(let answer): "answer.\(answer.id.uuidString)"
        case .consent(let consent): "consent.\(consent.id.uuidString)"
        case .patchTest(let test): "patchTest.\(test.id.uuidString)"
        case .file(let file): "file.\(file.id.uuidString)"
        }
    }

    /// What orders the list: when it was sent, answered, signed, done or kept. A form with no signature date goes last.
    var date: Date? {
        switch self {
        case .link(let link): link.at
        case .healthForm(let form): form.signedAt
        case .answer(let answer): answer.at
        case .consent(let consent): consent.effectiveDate
        case .patchTest(let test): test.testedAt
        case .file(let file): file.createdAt
        }
    }

    /// Its kind, for the icon and the Kept filter. A paper health form is a health form, not a consent.
    var kind: ClientDocumentKind {
        switch self {
        case .link, .answer: .form
        case .healthForm: .healthForm
        case .consent(let consent): consent.kind == .healthForm ? .healthForm : .consent
        case .patchTest: .patchTest
        case .file: .file
        }
    }
}
