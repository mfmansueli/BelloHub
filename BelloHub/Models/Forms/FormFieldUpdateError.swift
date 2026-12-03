//
//  FormFieldUpdateError.swift
//  BelloHub
//

import Foundation

/// Why a client field was not updated from an answer. Nothing was written: not the field, not the trail.
enum FormFieldUpdateError: Error, Equatable, Sendable {
    /// The field says something else now (changed on this iPhone or on her other one): she checks it again.
    case changedMeanwhile
}
