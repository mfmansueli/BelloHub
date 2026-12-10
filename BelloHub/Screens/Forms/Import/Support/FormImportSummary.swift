//
//  FormImportSummary.swift
//  BelloHub
//

/// What the review counts for her (form import fidelity, C7): the document's questions (to compare with her paper),
/// its sections, the photo requests, whether it ends in a signature, and how many items to check.
struct FormImportSummary: Hashable, Sendable {
    var questions: Int
    var sections: Int
    var photoRequests: Int
    var hasSignature: Bool
    var toCheck: Int

    init(_ items: [FormImportQuestion]) {
        let kinds = items.map(\.question.kind)
        questions = items.filter { !$0.isAddition && $0.question.kind.isQuestion && !$0.question.isForProfessional }
            .count
        sections = kinds.filter { $0 == .section }.count
        photoRequests = kinds.filter { $0 == .photoRequest }.count
        hasSignature = kinds.contains(.signature)
        toCheck = items.filter { $0.review != nil }.count
    }
}
