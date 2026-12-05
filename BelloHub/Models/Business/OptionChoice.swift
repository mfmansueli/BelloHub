//
//  OptionChoice.swift
//  BelloHub
//

/// How many options of a service the client picks (D183). With `oneOrMore` the times and prices add up.
enum OptionChoice: String, PersistedEnum {
    case one
    case oneOrMore

    /// An unknown rule asks for one option: the stricter reading never adds up times she did not mean.
    static let fallback = OptionChoice.one
}
