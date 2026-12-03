//
//  ImportRowIssue.swift
//  BelloHub
//

import Foundation

/// Why a row or a contact cannot become a client. It feeds `ClientImportResult.malformed` and the "can't be imported"
/// list, which says the reason in her own words so she can fix the file and try again.
enum ImportRowIssue: String, Hashable, Sendable, CaseIterable {
    /// No name at all.
    case nameMissing
    /// A name shorter than 2 or longer than 60 characters (`OnboardingRules`).
    case nameLength
    /// A phone number is there but is not a number (too short, too long, not used in the country).
    case invalidPhone
    /// The phone has an extension, a pause or other words with it: nothing is joined to the number or dropped.
    case phoneExtraText
    /// The spreadsheet turned the phone into a quantity (5.51E+12, 11987654321.0): its digits are not sure any more.
    case phoneSpreadsheet
    /// The phone rules could not be loaded, so nothing can be said about the number.
    case phoneNotChecked
    /// An e-mail is there but is not an address.
    case invalidEmail

    var message: LocalizedStringResource {
        switch self {
        case .nameMissing: "import.issue.nameMissing"
        case .nameLength: "import.issue.nameLength"
        case .invalidPhone: "import.issue.invalidPhone"
        case .phoneExtraText: "import.issue.phoneExtraText"
        case .phoneSpreadsheet: "import.issue.phoneSpreadsheet"
        case .phoneNotChecked: "import.issue.phoneNotChecked"
        case .invalidEmail: "import.issue.invalidEmail"
        }
    }
}
