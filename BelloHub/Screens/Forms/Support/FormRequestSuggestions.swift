//
//  FormRequestSuggestions.swift
//  BelloHub
//

import Foundation

/// The chips a photo or file request offers (D188; F7's `photoPresets` and `fileSuggestions`): those of every
/// profession she has, each once. Waxing has no photo preset, on purpose (forms plan, section 10, item 4), so a waxing
/// specialist sees none and types her own. Pure: the catalog is read by the screen.
struct FormRequestSuggestions: Equatable, Sendable {
    var photoPresets: [ProfessionPhotoPreset] = []
    var fileSuggestions: [ProfessionFileSuggestion] = []

    init(photoPresets: [ProfessionPhotoPreset] = [], fileSuggestions: [ProfessionFileSuggestion] = []) {
        self.photoPresets = photoPresets
        self.fileSuggestions = fileSuggestions
    }

    init(professions: [ProfessionID], catalog: ProfessionCatalog?) {
        let entries = professions.compactMap { catalog?.entry(for: $0) }
        photoPresets = FormRequestLimits.merged(entries.map(\.photoPresets))
        fileSuggestions = FormRequestLimits.merged(entries.map(\.fileSuggestions))
    }
}
