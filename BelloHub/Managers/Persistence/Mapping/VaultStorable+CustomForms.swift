//
//  VaultStorable+CustomForms.swift
//  BelloHub
//

import Foundation

// How her own forms are stored (D131, docs/plans/forms-contract.md): one record per version, found by the form.

extension CustomForm: VaultStorable {
    static var kind: VaultKind { .customForm }

    var index: VaultIndex {
        VaultIndex(ownerID: formID, dateA: createdAt, textKey: "v\(version)")
    }
}

extension CustomFormDraft: VaultStorable {
    static var kind: VaultKind { .customFormDraft }

    var index: VaultIndex {
        VaultIndex(ownerID: form.formID, dateA: updatedAt)
    }
}
