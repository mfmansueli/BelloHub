//
//  EnvironmentValues+FieldFocus.swift
//  BelloHub
//

import SwiftUI

extension EnvironmentValues {
    /// Counts the times a form asks the field inside to take the focus (the first field with a problem, on Save). A
    /// count, so the same field can be asked again. Zero never asks.
    @Entry var fieldFocusRequest = 0
}
