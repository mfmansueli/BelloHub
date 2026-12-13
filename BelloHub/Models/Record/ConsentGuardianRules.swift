//
//  ConsentGuardianRules.swift
//  BelloHub
//

import Foundation

/// Who signs a consent for someone under 18 (D17, D188 12.3), with no IO. The page asks who will be seen; for a minor
/// the guardian types their own name and relation and signs (and takes the selfie). The app only knows the age when
/// she noted the birth year.
enum ConsentGuardianRules {
    static let adultAge = 18

    /// Whether the client is under 18 on `date`; nil when her birth year is not known.
    static func isMinor(_ birthday: Birthday?, on date: Date, calendar: Calendar) -> Bool? {
        guard let birthday, let year = birthday.year else { return nil }
        // 29 February counts from 1 March in a year without it: the 18th birthday is not early.
        let born = calendar.date(from: DateComponents(year: year, month: birthday.month, day: birthday.day))
        guard let born, let age = calendar.dateComponents([.year], from: born, to: date).year else { return nil }
        return age < adultAge
    }
}
