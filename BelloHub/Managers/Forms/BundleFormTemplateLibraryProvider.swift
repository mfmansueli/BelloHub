//
//  BundleFormTemplateLibraryProvider.swift
//  BelloHub
//

import Foundation

/// Reads `formtemplates.json` and `formtemplates-<localization>.json` from the app bundle. A localization whose
/// words are missing reads the English ones, so a gap never empties the library. Reading the bundle is IO, which is
/// why this is a Manager.
struct BundleFormTemplateLibraryProvider: FormTemplateLibraryProviding {
    let bundle: Bundle

    init(bundle: Bundle = .main) {
        self.bundle = bundle
    }

    func library(for localization: AppLocalization) throws -> FormTemplateLibrary {
        guard let structure = bundle.url(forResource: "formtemplates", withExtension: "json") else {
            throw FormTemplateLibrary.LoadError.missingResource
        }
        for candidate in [localization, .en] {
            if let words = bundle.url(forResource: "formtemplates-\(candidate.rawValue)", withExtension: "json") {
                return try FormTemplateLibrary.decode(structure: Data(contentsOf: structure),
                                                      words: Data(contentsOf: words))
            }
        }
        throw FormTemplateLibrary.LoadError.missingResource
    }
}
