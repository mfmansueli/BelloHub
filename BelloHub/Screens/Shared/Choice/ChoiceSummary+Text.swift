//
//  ChoiceSummary+Text.swift
//  BelloHub
//

import Foundation

extension ChoiceSummary {
    /// The words a multiple choice row shows: nil when nothing is chosen (the row shows its placeholder), the names,
    /// or the caller's plural count ("3 tags").
    func text(locale: Locale, count: (Int) -> LocalizedStringResource) -> String? {
        switch self {
        case .none: nil
        case .names(let names): names
        case .count(let number): count(number).resolved(in: locale)
        }
    }
}
