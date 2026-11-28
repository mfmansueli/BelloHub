//
//  TreatmentOptionOwner.swift
//  BelloHub
//

import Foundation

/// Where one of her options on a visit-form list is kept, so Edit and Delete go there (owner, 2026-11-28): her product
/// list, her saved words, or her record template. The professions' reactions and aftercare lines every visit offers,
/// the actives her profession suggests for products, and a word written only on this record have no owner: they offer
/// neither.
enum TreatmentOptionOwner: Equatable, Sendable {
    /// A product of her list (Products).
    case product(Product)
    /// One of her saved words: a technique, a reaction, an aftercare line (Personalization).
    case saved(SavedOption)
    /// A quick answer of this written field in her template (Record fields → Suggested answers).
    case answer(RecordFieldSetting)
    /// A choice of one of her own fields (Record fields → the field's sheet).
    case choice(RecordFieldSetting)
}
