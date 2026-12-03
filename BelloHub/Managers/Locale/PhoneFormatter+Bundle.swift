//
//  PhoneFormatter+Bundle.swift
//  BelloHub
//

import Foundation

extension PhoneFormatter {
    /// Read from the bundle once. Reading the bundle is IO, which is why this is in `Managers/`.
    private static let bundled = (try? RegionCatalog.loadBundled()).map(PhoneFormatter.init(catalog:))

    /// A number as every screen shows it to her: `+55 (11) 91234-5678`, left to right in every language. What is not a
    /// whole E.164 number (a client can type anything in a request) stays as it was typed.
    static func shown(_ number: String) -> String {
        guard number.wholeMatch(of: /\+[0-9]{8,15}/) != nil, let bundled else {
            return BidiIsolate.wrapLeftToRight(number)
        }
        return BidiIsolate.wrapLeftToRight(bundled.international(number))
    }
}
