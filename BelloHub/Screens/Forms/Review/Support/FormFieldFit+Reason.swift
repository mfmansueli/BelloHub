//
//  FormFieldFit+Reason.swift
//  BelloHub
//

import Foundation

extension FormFieldFit {
    /// Why the field does not take the answer, in words; nil when it does.
    func reason(locale: Locale) -> String? {
        switch self {
        case .onlyOptions(let options), .nothingMatches(let options):
            guard !options.isEmpty else {
                return LocalizedStringResource("formRemember.noOptions").resolved(in: locale)
            }
            let list = options.formatted(.list(type: .or).locale(locale))
            return LocalizedStringResource("formRemember.onlyOptions", defaultValue: "It only takes \(list).")
                .resolved(in: locale)
        case .onlyNumber:
            return LocalizedStringResource("formRemember.onlyNumber").resolved(in: locale)
        case .onlyYesNo:
            return LocalizedStringResource("formRemember.onlyYesNo").resolved(in: locale)
        case .fits:
            return nil
        }
    }
}
