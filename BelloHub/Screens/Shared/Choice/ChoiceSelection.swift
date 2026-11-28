//
//  ChoiceSelection.swift
//  BelloHub
//

import SwiftUI

/// How a pushed choice list chooses (D110): one option, which returns to the form as soon as it is tapped, or several,
/// each with its check mark, until Done.
enum ChoiceSelection<ID: Hashable> {
    case single(Binding<ID?>)
    case multiple(Binding<Set<ID>>)
}
