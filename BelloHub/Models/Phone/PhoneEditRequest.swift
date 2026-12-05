//
//  PhoneEditRequest.swift
//  BelloHub
//

/// One edit of a phone field, with what the field was before it. Positions are UTF-16 units.
struct PhoneEditRequest: Hashable, Sendable {
    var text: String
    /// The selection before the edit. With nothing selected, `backspace` and `deleteForward` find the digit themselves:
    /// give the caret, not the range iOS proposes.
    var start: Int
    var end: Int
    var replacement: String
    var action: PhoneEditAction
    var country: String?
    /// The person picked the country, or a stored number set it, so the text changes it only when it must.
    var chosen: Bool
    /// The country the field starts in: what it goes back to when a text without its plus names none.
    var suggested: String?
}
