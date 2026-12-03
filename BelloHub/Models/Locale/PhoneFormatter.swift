//
//  PhoneFormatter.swift
//  BelloHub
//

/// A stored number as people read it, with no hidden marks: the plain text that is also right to copy. On screen a
/// number is always left to right: `PhoneFormatter.shown` adds the marks.
struct PhoneFormatter: Sendable {
    private let phones: any PhoneParsing
    private let cache = PhoneDisplayCache()

    init(phones: any PhoneParsing) {
        self.phones = phones
    }

    /// `+55 11 91234 5678`. What is not a whole stored number stays as it is.
    func international(_ e164: String) -> String {
        display(e164)?.international ?? e164
    }

    /// `(11) 91234-5678`: the number as people in its country write it. Only beside its country.
    func national(_ e164: String) -> String {
        display(e164)?.national ?? e164
    }

    private func display(_ e164: String) -> PhoneDisplay? {
        guard let code = PhoneShape.callingCode(of: e164) else { return nil }
        if let kept = cache[e164] { return kept }
        // Not kept: without the engine the groups cost nothing, and the engine may answer later.
        guard let display = phones.format(e164) else { return Self.grouped(e164, callingCode: code) }
        cache.keep(display, for: e164)
        return display
    }

    /// Without the engine: the plus, the code, and groups of three, as the booking site shows it.
    private static func grouped(_ e164: String, callingCode: String) -> PhoneDisplay {
        let digits = e164.dropFirst(1 + callingCode.count)
        var national = ""
        for (index, digit) in digits.enumerated() {
            if index > 0, index.isMultiple(of: 3) { national.append(" ") }
            national.append(digit)
        }
        return PhoneDisplay(
            country: nil, callingCode: callingCode, national: national, international: "+\(callingCode) \(national)"
        )
    }
}
