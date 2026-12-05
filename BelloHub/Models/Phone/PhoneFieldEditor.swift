//
//  PhoneFieldEditor.swift
//  BelloHub
//

/// The rules of every phone field over the engine (`PhoneParsing`): how it starts, what an edit or a new country makes
/// of it, what number it holds, and when two fields hold the same one. Pure: the fields only draw the answers.
struct PhoneFieldEditor: Sendable {
    let phones: any PhoneParsing
    var purpose = PhonePurpose.client
    /// Her business country: where a field starts, first in the country list, and where the field goes back to when a
    /// shared code ("+1") that left it with no country is deleted.
    var suggestedCountry: String?

    // MARK: - Starting

    /// An empty field. The country is a suggestion (her business country), so a pasted number can change it.
    func empty(in country: String?) -> PhoneFieldValue {
        typed("", country: country, isCountryChosen: false)
    }

    /// The same, in the country a new field starts in.
    func empty() -> PhoneFieldValue {
        empty(in: suggestedCountry)
    }

    /// A text as a form kept it (a resumed setup): shown again as the engine writes it.
    func typed(_ text: String, country: String?, isCountryChosen: Bool) -> PhoneFieldValue {
        read(text, country: country, isCountryChosen: isCountryChosen, suggested: suggestedCountry)
    }

    private func read(
        _ text: String, country: String?, isCountryChosen: Bool, suggested: String?
    ) -> PhoneFieldValue {
        let end = text.utf16.count
        return answer(PhoneEditRequest(
            text: text, start: end, end: end, replacement: "", action: .insert, country: country,
            chosen: isCountryChosen, suggested: suggested
        )).value
    }

    /// A stored number, untouched: the national text beside its country when that text means the same number there,
    /// else the whole international text. An old number the rules do not accept any more shows as it is.
    func showing(_ stored: String) -> PhoneFieldValue {
        guard let display = phones.format(stored) else {
            return PhoneFieldValue(text: stored, callingCode: PhoneShape.callingCode(of: stored), stored: stored)
        }
        var value = PhoneFieldValue(
            text: display.international, country: display.country, isCountryChosen: display.country != nil,
            callingCode: display.callingCode, stored: stored
        )
        if case .success(let read) = phones.parse(display.national, country: display.country, purpose: purpose),
           read.e164 == stored {
            value.text = display.national
        }
        return value
    }

    // MARK: - Editing

    /// The field after a change. One that changes nothing (Backspace in an empty field) leaves a stored number
    /// untouched.
    func edited(_ value: PhoneFieldValue, by change: PhoneFieldChange) -> PhoneFieldEdit {
        var request = request(value, change, country: value.country, chosen: value.isCountryChosen)
        request.suggested = suggestedCountry
        let edit = answer(request)
        return edit.value.country == value.country ? untouched(value, by: change, else: edit) : edit
    }

    /// The same in the confirmation of `phone`, which has no country control of its own: a number of another country
    /// keeps its plus and its code in the text.
    func edited(
        _ confirmation: PhoneFieldValue, confirming phone: PhoneFieldValue, by change: PhoneFieldChange
    ) -> PhoneFieldEdit {
        var request = request(confirmation, change, country: phone.country, chosen: true)
        var edit = answer(request)
        if edit.value.country != phone.country {
            // The engine moved the code of a whole pasted number to the control. As plain typing it stays in the text.
            if change.action == .replaceAll {
                request.text = ""
                request.start = 0
                request.end = 0
            }
            request.action = .insert
            edit = answer(request)
        }
        let kept = PhoneFieldEdit(value: controlled(edit.value, by: phone), caret: edit.caret)
        return untouched(confirmation, by: change, else: kept)
    }

    /// The text while a keyboard composes it: kept as it is, so what she sees is what is checked.
    func composing(_ text: String, in value: PhoneFieldValue) -> PhoneFieldValue {
        var value = value
        guard value.text != text else { return value }
        value.text = text
        value.stored = nil
        return value
    }

    /// What she typed while the engine could not be loaded, as the engine reads it now: the country beside the number
    /// is the one of the number that is saved. Any other value stays as it is.
    func refreshed(_ value: PhoneFieldValue) -> PhoneFieldValue {
        guard value.stored == nil, value.callingCode == nil, !value.isEmpty else { return value }
        return typed(value.text, country: value.country, isCountryChosen: value.isCountryChosen)
    }

    /// The same for the confirmation of `phone`.
    func refreshed(_ confirmation: PhoneFieldValue, confirming phone: PhoneFieldValue) -> PhoneFieldValue {
        guard confirmation.stored == nil, confirmation.callingCode == nil, !confirmation.isEmpty
        else { return confirmation }
        return confirming(confirmation.text, phone)
    }

    /// She picked a country: the digits stay and are read there. A text that names its own country ("+33 ...") keeps
    /// it, and the field says why: without the code the digits would be another number.
    func choosing(_ country: String, in value: PhoneFieldValue) -> PhoneFieldValue {
        guard country != value.country else {
            var same = value
            same.isCountryChosen = true
            return same
        }
        return typed(value.text, country: country, isCountryChosen: true)
    }

    /// The confirmation after the number's field changed: it is always read in that field's country.
    func following(_ phone: PhoneFieldValue, in confirmation: PhoneFieldValue) -> PhoneFieldValue {
        guard confirmation.country != phone.country else { return confirmation }
        return confirming(confirmation.text, phone)
    }

    private func confirming(_ text: String, _ phone: PhoneFieldValue) -> PhoneFieldValue {
        controlled(read(text, country: phone.country, isCountryChosen: true, suggested: nil), by: phone)
    }

    /// An old number the rules refuse now is not written as the engine groups it, so a key that does nothing would
    /// only move its spaces. That is not a touch.
    private func untouched(
        _ value: PhoneFieldValue, by change: PhoneFieldChange, else edit: PhoneFieldEdit
    ) -> PhoneFieldEdit {
        if edit.value.text == value.text { return PhoneFieldEdit(value: value, caret: edit.caret) }
        guard value.stored != nil, Self.ungrouped(edit.value.text) == Self.ungrouped(value.text) else { return edit }
        return PhoneFieldEdit(value: value, caret: change.end)
    }

    private static func ungrouped(_ text: String) -> String {
        text.filter { !$0.isWhitespace && !"()-./".contains($0) }
    }

    private func controlled(_ value: PhoneFieldValue, by phone: PhoneFieldValue) -> PhoneFieldValue {
        var value = value
        value.country = phone.country
        value.isCountryChosen = true
        return value
    }

    private func request(
        _ value: PhoneFieldValue, _ change: PhoneFieldChange, country: String?, chosen: Bool
    ) -> PhoneEditRequest {
        PhoneEditRequest(
            text: value.text, start: change.start, end: change.end, replacement: change.replacement,
            action: change.action, country: country, chosen: chosen
        )
    }

    private func answer(_ request: PhoneEditRequest) -> PhoneFieldEdit {
        let result = phones.edit(request)
        return PhoneFieldEdit(
            value: PhoneFieldValue(
                text: result.text, country: result.country, isCountryChosen: result.chosen,
                callingCode: result.callingCode
            ),
            caret: result.end
        )
    }

    // MARK: - Reading

    /// The number in the field: nil when it is empty, the stored one while untouched, else what its text means.
    func number(in value: PhoneFieldValue) -> Result<String?, PhoneFailureReason> {
        if value.isEmpty { return .success(nil) }
        if let stored = value.stored { return .success(stored) }
        return phones.parse(value.text, country: value.country, purpose: purpose)
            .map { Optional($0.e164) }
            .mapError(\.reason)
    }

    /// Whether the confirmation holds the number of `phone`. A stored number the rules refuse now is compared as it is
    /// shown, since nothing can read it.
    func isConfirmed(_ phone: PhoneFieldValue, by confirmation: PhoneFieldValue) -> Bool {
        if let stored = phone.stored {
            if confirmation.stored == stored || number(in: confirmation) == .success(stored) { return true }
            return confirmation.text == phone.text && confirmation.country == phone.country
        }
        let second = confirmation.stored.map { PhoneEntry($0, country: nil) } ?? confirmation.entry
        return phones.same(phone.entry, second, purpose: purpose) == .same
    }

    /// Whether two fields hold the same number, however each is written. What cannot be read is compared as text.
    func isSame(_ first: PhoneFieldValue, _ second: PhoneFieldValue) -> Bool {
        if first == second || (first.isEmpty && second.isEmpty) { return true }
        if case .success(let one) = number(in: first), case .success(let other) = number(in: second) {
            return one == other
        }
        return first.entry == second.entry
    }
}
