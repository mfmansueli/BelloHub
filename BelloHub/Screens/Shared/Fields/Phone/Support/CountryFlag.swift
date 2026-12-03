//
//  CountryFlag.swift
//  BelloHub
//

/// The flag of a country as an emoji. Never alone: a name or a code goes with it.
enum CountryFlag {
    /// Built from the two regional-indicator letters of the ISO code.
    static func emoji(_ code: String) -> String {
        let base: UInt32 = 127_397
        return code.uppercased().unicodeScalars.compactMap { Unicode.Scalar(base + $0.value) }
            .map(String.init).joined()
    }
}
