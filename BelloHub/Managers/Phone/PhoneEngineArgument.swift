//
//  PhoneEngineArgument.swift
//  BelloHub
//

import Foundation

/// A plain value for a call of the engine. A type of its own because `Any` cannot cross into the engine's lock.
enum PhoneEngineArgument: Sendable {
    case text(String?)
    case number(Int)
    case flag(Bool)

    /// As JavaScriptCore takes it: no text is null.
    var value: Any {
        switch self {
        case .text(let text): text ?? NSNull()
        case .number(let number): number
        case .flag(let flag): flag
        }
    }
}
