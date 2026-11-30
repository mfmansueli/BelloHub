//
//  FormTemplateLibraryProviding.swift
//  BelloHub
//

/// Where the profession templates of a language come from. The app reads the bundle; tests pass inline data.
protocol FormTemplateLibraryProviding: Sendable {
    /// The library of `localization`, or the English one when that language has no words file.
    func library(for localization: AppLocalization) throws -> FormTemplateLibrary
}
