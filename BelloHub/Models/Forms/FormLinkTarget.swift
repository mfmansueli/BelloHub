//
//  FormLinkTarget.swift
//  BelloHub
//

import Foundation

/// What a form link asks the client to answer: the health form (always free, D121) or one version of one of her own
/// forms (Pro). The version is part of the target because an answer is always read against the version it was given
/// on (docs/plans/forms-contract.md, Versions).
enum FormLinkTarget: Hashable, Codable, Sendable {
    /// The health form, at the template version she had published when the link was made. The page always shows her
    /// current published health form, as the visit link does.
    case health(version: Int)
    case custom(formID: UUID, version: Int)

    /// The current version of one of her forms.
    init(_ form: CustomForm) {
        self = .custom(formID: form.formID, version: form.version)
    }

    var isHealth: Bool {
        if case .health = self { return true }
        return false
    }

    var formID: UUID? {
        if case .custom(let formID, _) = self { return formID }
        return nil
    }

    var version: Int {
        switch self {
        case .health(let version), .custom(_, let version): version
        }
    }
}
