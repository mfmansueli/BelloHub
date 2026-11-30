//
//  RecordFieldSetting.swift
//  BelloHub
//

import Foundation

/// One field of the treatment record, switched on or off for one profession. The `key` is stable across languages
/// (`skinCondition`, or `custom-<uuid>` for a field she added); the visible name comes from the profession catalog in
/// the business language, or from `customName` for a field she added herself.
///
/// Switching a field off only stops it being asked: what a saved treatment record already holds for that key is never
/// touched by the template (the record keeps its own values, keyed by `key`).
///
/// `kind`, `options` and `unit` arrived after the first build (S3 stored only the four properties above), so decoding
/// treats all three as optional: a value saved by that build reads back as a free-text field. `isRequired` and
/// `serviceIDs` came later still and read back as "not required" and "every service". `place`, `showsInImportant`
/// and `archivedOptions` (D130) read back as a visit field, not in "Importante saber", nothing archived.
struct RecordFieldSetting: Identifiable, Hashable, Codable, Sendable {
    /// Keys of the fields she adds start with this, followed by a UUID that never changes and is never reused.
    static let customKeyPrefix = "custom-"

    var profession: ProfessionID
    var key: String
    var customName: String?
    var isOn: Bool
    var kind: RecordFieldKind
    /// The choices of a `.choice` field, in the order she listed them. Empty for the other kinds.
    var options: [String]
    /// What a `.number` field is measured in ("mm"). Nil when she gave none.
    var unit: String?
    /// Needed before a record can be finalized. Never needed to save a draft.
    var isRequired: Bool
    /// The services this field is asked for; empty means every service.
    var serviceIDs: [UUID]
    /// A text field's `options` are her own quick answers even when empty: she removed the profession's ones she does
    /// not use (SET-23). False, and empty `options`, offer the profession's answers from the catalog.
    var replacesCatalogAnswers: Bool
    /// Filled on every visit or once on the client's record (D130). The catalog's fields are always visit fields.
    var place: RecordFieldPlace
    /// A client field she wants at the top of the client's record and when she registers a visit ("Importante
    /// saber"). Never set on a visit field.
    var showsInImportant: Bool
    /// Answers she archived in "Respostas salvas": no longer offered, kept to restore. Records keep the words they
    /// were written with whatever happens here.
    var archivedOptions: [String]

    var id: String { "\(profession.rawValue)|\(key)" }

    /// The quick answers a written field offers: hers once she has added or removed one, the profession's
    /// (`catalogTags`) until then. A choice field's options are its choices and a number is typed, so neither has any.
    /// The one owner of this rule: the visit form and Record fields both read it.
    func quickAnswers(catalogTags: [String]) -> [String] {
        guard kind == .text else { return [] }
        return options.isEmpty && !replacesCatalogAnswers ? catalogTags : options
    }

    /// Whether she created this field (the catalog's fields never carry a custom name).
    var isCustom: Bool { customName != nil }

    /// Whether the visit form asks this field for a visit of `serviceID`. A visit with no service known yet asks
    /// every field, so nothing is hidden before she says what was done. With `existing` (every service she still has,
    /// on or off), a deleted service no longer narrows the field: when all of its services are deleted, it is asked at
    /// every service again, as the template screen then shows it. A switched-off service still narrows it (FT-03): a
    /// lash field set for a lash service she paused is not asked at a facial meanwhile, and is back when she switches
    /// the service on.
    func applies(toService serviceID: UUID?, existing: Set<UUID>? = nil) -> Bool {
        let narrowed = existing.map { known in serviceIDs.filter(known.contains) } ?? serviceIDs
        guard let serviceID, !narrowed.isEmpty else { return true }
        return narrowed.contains(serviceID)
    }

    init(
        profession: ProfessionID,
        key: String,
        customName: String? = nil,
        isOn: Bool,
        kind: RecordFieldKind = .text,
        options: [String] = [],
        unit: String? = nil,
        isRequired: Bool = false,
        serviceIDs: [UUID] = [],
        replacesCatalogAnswers: Bool = false,
        place: RecordFieldPlace = .visit,
        showsInImportant: Bool = false,
        archivedOptions: [String] = []
    ) {
        self.profession = profession
        self.key = key
        self.customName = customName
        self.isOn = isOn
        self.kind = kind
        self.options = options
        self.unit = unit
        self.isRequired = isRequired
        self.serviceIDs = serviceIDs
        self.replacesCatalogAnswers = replacesCatalogAnswers
        self.place = place
        self.showsInImportant = showsInImportant
        self.archivedOptions = archivedOptions
    }

    private enum CodingKeys: String, CodingKey {
        case profession, key, customName, isOn, kind, options, unit, isRequired, serviceIDs, replacesCatalogAnswers
        case place, showsInImportant, archivedOptions
    }

    init(from decoder: any Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        profession = try container.decode(ProfessionID.self, forKey: .profession)
        key = try container.decode(String.self, forKey: .key)
        customName = try container.decodeIfPresent(String.self, forKey: .customName)
        isOn = try container.decode(Bool.self, forKey: .isOn)
        kind = try container.decodeIfPresent(RecordFieldKind.self, forKey: .kind) ?? .text
        options = try container.decodeIfPresent([String].self, forKey: .options) ?? []
        unit = try container.decodeIfPresent(String.self, forKey: .unit)
        isRequired = try container.decodeIfPresent(Bool.self, forKey: .isRequired) ?? false
        serviceIDs = try container.decodeIfPresent([UUID].self, forKey: .serviceIDs) ?? []
        replacesCatalogAnswers = try container.decodeIfPresent(Bool.self, forKey: .replacesCatalogAnswers) ?? false
        place = try container.decodeIfPresent(RecordFieldPlace.self, forKey: .place) ?? .visit
        showsInImportant = try container.decodeIfPresent(Bool.self, forKey: .showsInImportant) ?? false
        archivedOptions = try container.decodeIfPresent([String].self, forKey: .archivedOptions) ?? []
    }
}
