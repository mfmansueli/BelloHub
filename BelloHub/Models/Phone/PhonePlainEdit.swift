//
//  PhonePlainEdit.swift
//  BelloHub
//

import Foundation

/// The edit of a phone field when there is no engine: the text changes as in any field, with no grouping and no country
/// change, so nothing she types is lost.
enum PhonePlainEdit {
    static func result(of request: PhoneEditRequest) -> PhoneEditResult {
        let edited = edited(request)
        let isInternational = edited.text.hasPrefix("+")
        // As the engine does it: a field with no plus goes back to the country it started in.
        let suggested = isInternational ? nil : request.suggested
        return PhoneEditResult(
            text: edited.text, start: edited.caret, end: edited.caret, country: request.country ?? suggested,
            chosen: request.chosen, isInternational: isInternational, callingCode: nil
        )
    }

    private static func edited(_ request: PhoneEditRequest) -> (text: String, caret: Int) {
        if request.action == .replaceAll {
            let length = (request.replacement as NSString).length
            return (request.replacement, min(max(request.start, 0), length))
        }
        let text = request.text as NSString
        let range = range(of: request, in: text)
        let isRemoval = [.backspace, .deleteForward, .cut].contains(request.action)
        let replacement = isRemoval ? "" : request.replacement
        return (
            text.replacingCharacters(in: range, with: replacement),
            range.location + (replacement as NSString).length
        )
    }

    private static func range(of request: PhoneEditRequest, in text: NSString) -> NSRange {
        let start = min(max(request.start, 0), text.length)
        let end = min(max(request.end, start), text.length)
        guard start == end else { return NSRange(location: start, length: end - start) }
        switch request.action {
        case .backspace where start > 0: return text.rangeOfComposedCharacterSequence(at: start - 1)
        case .deleteForward where start < text.length: return text.rangeOfComposedCharacterSequence(at: start)
        default: return NSRange(location: start, length: 0)
        }
    }
}
