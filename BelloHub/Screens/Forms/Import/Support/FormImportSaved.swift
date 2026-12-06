//
//  FormImportSaved.swift
//  BelloHub
//

/// What the import saved, for the screen that opened it.
enum FormImportSaved: Equatable, Sendable {
    /// A new form of her questions.
    case form(CustomForm)
    /// Her health form, as this version.
    case health(version: Int)
}
