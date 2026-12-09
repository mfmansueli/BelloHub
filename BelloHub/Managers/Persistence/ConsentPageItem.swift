//
//  ConsentPageItem.swift
//  BelloHub
//

import Foundation

/// The clear part of one stored page of her consent document (D227): its hash and size. The JPEG is sealed in the
/// item's `blob`, like a photo. The id comes from the hash (`ConsentPageImage.id(of:)`), so a page kept on two
/// iPhones is one record. Vault kind `consentPage`: a new `kindRaw` and no new CloudKit field.
struct ConsentPageItem: VaultStorable, Hashable {
    static var kind: VaultKind { .consentPage }

    let id: UUID
    let sha256: String
    let byteCount: Int

    var index: VaultIndex {
        VaultIndex(textKey: sha256)
    }
}
