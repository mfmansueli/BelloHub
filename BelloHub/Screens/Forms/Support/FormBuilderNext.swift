//
//  FormBuilderNext.swift
//  BelloHub
//

import Foundation

/// Where she goes from "Form saved".
enum FormBuilderNext: Hashable {
    case send(formID: UUID)
    case page(formID: UUID)
}
