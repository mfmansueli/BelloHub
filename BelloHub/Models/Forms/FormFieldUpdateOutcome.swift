//
//  FormFieldUpdateOutcome.swift
//  BelloHub
//

import Foundation

/// The client and the answer as stored after one field update: both are written together or not at all.
struct FormFieldUpdateOutcome: Equatable, Sendable {
    let client: Client
    let response: FormResponse
}
