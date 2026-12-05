//
//  QuickReplyRenderer.swift
//  BelloHub
//

import Foundation

/// Fills the words of a quick reply (`{name} {service} {date} {time} {link} {address} {business} {aftercare}`)
/// for one client, in the language of the business. Dates and times come from `Formatters`, so they are the locale's
/// own (`{date}` is "Thursday, October 1" without the year, `{time}` follows the locale's clock). In a right-to-left
/// language every filled value is isolated so a name or a time cannot reorder the sentence around it
/// (docs/07-LOCALIZATION.md section 2.5). The link follows `ClientLinkText`: the full address, on its own line, never
/// isolated, whatever the text around `{link}` looks like, so the replies she wrote before that rule existed come out
/// clickable too. The address block (`{address}`) and the service's aftercare text (`{aftercare}`) also stand on lines
/// of their own, and disappear with their line when there is nothing to say. So does the sign-off (`{business}`), which
/// is never a gap she could fill: the app knows it or there is none.
enum QuickReplyRenderer {
    /// A word in curly braces: letters only, so a stray brace in her own text is left alone.
    private static var pattern: Regex<(Substring, Substring)> { /\{([A-Za-z]+)\}/ }

    static func render(
        _ template: String, values: QuickReplyValues, formatters: Formatters, isolates: Bool = false
    ) -> String {
        let address = values.address ?? ""
        let aftercare = values.aftercare?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        var text = address.isEmpty ? withoutAddress(template) : template
        if aftercare.isEmpty { text = without(.aftercare, in: text) }
        if (values.business ?? "").trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            text = without(.business, in: text)
        }
        var result = ""
        var cursor = text.startIndex
        for match in text.matches(of: pattern) {
            result += text[cursor..<match.range.lowerBound]
            let word = String(match.output.1)
            if let variable = QuickReplyVariable(rawValue: word),
               let value = value(of: variable, values: values, formatters: formatters, isolates: isolates) {
                result += value
            } else {
                result += text[match.range]
            }
            cursor = match.range.upperBound
        }
        result += text[cursor...]
        if !address.isEmpty { result = ClientLinkText.placeOnOwnLine(address, in: result) }
        guard let link = values.link, !link.isEmpty else { return result }
        return ClientLinkText.placeOnOwnLine(link, in: result)
    }

    /// `{address}` taken out when she has no address: a line holding only the word goes with it, and so does the space
    /// the word leaves in a sentence, so the message reads as if it was never there.
    static func withoutAddress(_ text: String) -> String {
        without(.address, in: text)
    }

    /// A word that has nothing to say taken out the same way (`{address}`, `{aftercare}`, `{business}`).
    static func without(_ variable: QuickReplyVariable, in text: String) -> String {
        let token = variable.token
        guard text.contains(token) else { return text }
        let lines = text.components(separatedBy: "\n").compactMap { line -> String? in
            guard line.contains(token) else { return line }
            let stripped = line.replacingOccurrences(of: token, with: "")
                .replacingOccurrences(of: "  ", with: " ")
            return stripped.trimmingCharacters(in: .whitespaces).isEmpty ? nil : stripped
        }
        var joined = lines.joined(separator: "\n")
        while joined.contains("\n\n\n") { joined = joined.replacingOccurrences(of: "\n\n\n", with: "\n\n") }
        return joined.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    /// `{link}` taken out when there is no link to send (SET-08: her page is not online), with the words that only
    /// lead to it ("Tell me in one tap:"), so the message never points at nothing. A link on a line of its own goes
    /// with its line, and a sentence that ends in a colon just before it goes too; the rest of the message stays.
    static func withoutLink(_ text: String) -> String {
        let token = QuickReplyVariable.link.token
        guard text.contains(token) else { return text }
        var lines = text.components(separatedBy: "\n")
        var index = 0
        while index < lines.count {
            guard lines[index].contains(token) else {
                index += 1
                continue
            }
            let stripped = lines[index].replacingOccurrences(of: token, with: "")
                .replacingOccurrences(of: "  ", with: " ").trimmingCharacters(in: .whitespaces)
            if stripped.isEmpty {
                lines.remove(at: index)
                if index > 0 {
                    lines[index - 1] = droppingLeadIn(lines[index - 1])
                }
            } else {
                lines[index] = droppingLeadIn(stripped)
                index += 1
            }
        }
        var joined = lines.joined(separator: "\n")
        while joined.contains("\n\n\n") { joined = joined.replacingOccurrences(of: "\n\n\n", with: "\n\n") }
        return joined.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    /// The last sentence of `line` taken off when it ends in a colon: it only introduced the link.
    private static func droppingLeadIn(_ line: String) -> String {
        let trimmed = line.trimmingCharacters(in: .whitespaces)
        guard let last = trimmed.last, ":：".contains(last) else { return trimmed }
        let body = trimmed.dropLast()
        guard let end = body.lastIndex(where: { ".!?。！？؟।".contains($0) }) else { return "" }
        return String(trimmed[...end])
    }

    /// Every line that holds the word taken out whole, with what else it says (the check-in invitation of the
    /// Aftercare reply when there is no check-in link).
    static func withoutLines(of variable: QuickReplyVariable, in text: String) -> String {
        let token = variable.token
        guard text.contains(token) else { return text }
        return text.components(separatedBy: "\n").filter { !$0.contains(token) }.joined(separator: "\n")
            .trimmingCharacters(in: .whitespacesAndNewlines)
    }

    /// Every word in curly braces in `text`, known or not, in order, without repeats.
    static func words(in text: String) -> [String] {
        var seen: [String] = []
        for match in text.matches(of: pattern) {
            let word = String(match.output.1)
            if !seen.contains(word) { seen.append(word) }
        }
        return seen
    }

    /// The words in curly braces the app does not know, in any alphabet: they are sent as written, and the editor says
    /// so. Braces around no letter at all (`{1}`, `{ :) }`) are her own signs, not a word.
    static func unknownWords(in text: String) -> [String] {
        var seen: [String] = []
        for match in text.matches(of: /\{([^{}\n]+)\}/) {
            let word = String(match.output.1)
            guard word.contains(where: \.isLetter), QuickReplyVariable(rawValue: word) == nil else { continue }
            if !seen.contains(word) { seen.append(word) }
        }
        return seen
    }

    // MARK: - Private

    private static func value(
        of variable: QuickReplyVariable, values: QuickReplyValues, formatters: Formatters, isolates: Bool
    ) -> String? {
        switch variable {
        case .name:
            return values.name.map { isolates ? BidiIsolate.wrap($0) : $0 }
        case .service:
            return values.service.map { isolates ? BidiIsolate.wrap($0) : $0 }
        case .date:
            if let text = values.dateText { return isolates ? BidiIsolate.wrap(text) : text }
            return values.startsAt.map { date in
                let text = formatters.weekdayDayMonth(date)
                return isolates ? BidiIsolate.wrap(text) : text
            }
        case .time:
            return values.startsAt.map { date in
                let text = formatters.time(date)
                return isolates ? BidiIsolate.wrapLeftToRight(text) : text
            }
        case .link:
            return values.link
        case .address:
            return values.address.flatMap { $0.isEmpty ? nil : $0 }
        case .business:
            return values.business.map { isolates ? BidiIsolate.wrap($0) : $0 }
        case .aftercare:
            // Her own sentences in the business language: lines of their own, not isolated like a name.
            return values.aftercare.map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }.flatMap {
                $0.isEmpty ? nil : $0
            }
        }
    }
}
