//
//  FormRememberStep.swift
//  BelloHub
//

import Foundation

/// What she can do in "Always remember" that would drop the words she typed for a field.
enum FormRememberStep: Equatable {
    case close
    case field(String)
    case answer(UUID)
    case newField

    var isAnswer: Bool {
        if case .answer = self { true } else { false }
    }
}
