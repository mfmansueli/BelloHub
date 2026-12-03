//
//  DynamicTypeSize+Steps.swift
//  BelloHub
//

import SwiftUI

extension DynamicTypeSize {
    /// The sizes tried in order inside a `ViewThatFits` when something has to stay whole (a date, a long word): hers
    /// first, then smaller steps. Each one is unique, because two children with one id stop the app there.
    var stepsDown: [DynamicTypeSize] {
        [self] + [.accessibility3, .accessibility1, .xxxLarge, .large].filter { $0 < self }
    }
}
