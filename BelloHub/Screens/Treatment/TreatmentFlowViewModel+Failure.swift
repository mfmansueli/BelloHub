//
//  TreatmentFlowViewModel+Failure.swift
//  BelloHub
//

import Foundation

extension TreatmentFlowViewModel {
    /// What went wrong, for the screen to say in her language.
    enum Failure: Equatable {
        case save
        case photo
        case organize
        case delete
        /// "Save to reuse" could not keep this quick answer, product or choice for next time (WORK-19); it is still
        /// written in this visit.
        case reuse(String)
    }
}
