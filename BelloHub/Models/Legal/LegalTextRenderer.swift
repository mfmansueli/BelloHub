//
//  LegalTextRenderer.swift
//  BelloHub
//

import Foundation

/// Turns a bundled legal notice (terms, privacy policy) into something the screen can draw: strips the header, fills
/// the `{{PLACEHOLDERS}}` and styles the inline Markdown. Pure, so every rule is tested without a bundle. It never
/// changes a word of the legal text itself.
enum LegalTextRenderer {
    /// What an unfilled placeholder looks like.
    enum PendingStyle: Sendable {
        /// `[[OPERATOR_NAME pending]]`: a debug build must never pass a missing value for a finished text.
        case visible
        /// Nothing at all. Every value of a bundled notice is filled (`LegalTextValues.forNotice`, tested against
        /// every bundled file); this only keeps a raw `{{TOKEN}}` from ever reaching a person.
        case hidden
    }

    /// The header facts and the body of one file.
    struct ParsedFile: Equatable, Sendable {
        let header: [String: String]
        let body: String
    }

    // MARK: - Header

    /// Splits `---` header lines (`key: value`) from the body. Nil when the file has no header.
    static func parse(_ raw: String) -> ParsedFile? {
        let normalized = raw.replacingOccurrences(of: "\r\n", with: "\n")
        guard normalized.hasPrefix("---\n") else { return nil }
        let afterOpening = normalized.dropFirst(4)
        guard let closing = afterOpening.range(of: "\n---\n") ?? closingAtEnd(afterOpening) else { return nil }
        var header: [String: String] = [:]
        for line in afterOpening[afterOpening.startIndex..<closing.lowerBound].split(separator: "\n") {
            guard let colon = line.firstIndex(of: ":") else { continue }
            let key = line[line.startIndex..<colon].trimmingCharacters(in: .whitespaces)
            let value = line[line.index(after: colon)...].trimmingCharacters(in: .whitespaces)
            if !key.isEmpty { header[key] = value }
        }
        let body = String(afterOpening[closing.upperBound...]).trimmingCharacters(in: .whitespacesAndNewlines)
        return ParsedFile(header: header, body: body)
    }

    private static func closingAtEnd(_ text: Substring) -> Range<Substring.Index>? {
        guard text.hasSuffix("\n---") else { return nil }
        return text.index(text.endIndex, offsetBy: -4)..<text.endIndex
    }

    // MARK: - Placeholders

    /// Replaces every `{{NAME}}`. A placeholder with no value (a blank one, or a name this version does not know)
    /// follows `pending`.
    static func fill(_ body: String, values: LegalTextValues, pending: PendingStyle) -> String {
        var result = ""
        var cursor = body.startIndex
        while let open = body.range(of: "{{", range: cursor..<body.endIndex),
              let close = body.range(of: "}}", range: open.upperBound..<body.endIndex) {
            let name = String(body[open.upperBound..<close.lowerBound])
            guard isPlaceholderName(name) else {
                // Not a placeholder (stray braces in the text): keep it and move past the opening braces.
                result += body[cursor..<open.upperBound]
                cursor = open.upperBound
                continue
            }
            result += body[cursor..<open.lowerBound]
            if let value = values.value(for: name) {
                result += value
            } else if pending == .visible {
                result += "[[\(name) pending]]"
            }
            cursor = close.upperBound
        }
        result += body[cursor...]
        return result
    }

    /// The names of the placeholders a body uses, in order of appearance.
    static func placeholders(in body: String) -> [String] {
        var found: [String] = []
        var cursor = body.startIndex
        while let open = body.range(of: "{{", range: cursor..<body.endIndex),
              let close = body.range(of: "}}", range: open.upperBound..<body.endIndex) {
            let name = String(body[open.upperBound..<close.lowerBound])
            if isPlaceholderName(name) { found.append(name) }
            cursor = close.upperBound
        }
        return found
    }

    private static func isPlaceholderName(_ name: String) -> Bool {
        !name.isEmpty && name.allSatisfy { $0.isASCII && ($0.isUppercase || $0 == "_") }
    }

    // MARK: - Blocks

    /// What a block of a notice is.
    enum BlockKind: Equatable, Sendable {
        /// `# ` lines: the document title and, in the European texts, "Part A" and "Part B".
        case title
        /// `## ` lines: the numbered sections.
        case section
        case paragraph
    }

    /// One piece of a notice as the sheet lays it out.
    struct Block: Equatable, Sendable {
        let kind: BlockKind
        /// The text without its heading marks; inline Markdown (`**bold**`) and list dashes stay as written.
        let text: String
    }

    /// Splits a filled body into titles, section headings and paragraphs (a run of non-blank lines, so a list stays
    /// one paragraph). Inline-only Markdown would show the heading hashes as text and VoiceOver could not jump from
    /// heading to heading; the sheet draws these blocks instead.
    static func blocks(_ body: String) -> [Block] {
        var blocks: [Block] = []
        var paragraph: [String] = []
        func flushParagraph() {
            guard !paragraph.isEmpty else { return }
            blocks.append(Block(kind: .paragraph, text: paragraph.joined(separator: "\n")))
            paragraph = []
        }
        let lines = body.replacingOccurrences(of: "\r\n", with: "\n")
            .split(separator: "\n", omittingEmptySubsequences: false)
        for rawLine in lines {
            let line = rawLine.trimmingCharacters(in: .whitespaces)
            if line.isEmpty {
                flushParagraph()
            } else if line.hasPrefix("## ") {
                flushParagraph()
                blocks.append(Block(kind: .section, text: String(line.dropFirst(3))))
            } else if line.hasPrefix("# ") {
                flushParagraph()
                blocks.append(Block(kind: .title, text: String(line.dropFirst(2))))
            } else {
                paragraph.append(line)
            }
        }
        flushParagraph()
        return blocks
    }

    // MARK: - Markdown

    /// The inline Markdown of a text (`**bold**`) as styled text. Whitespace is kept as written; a string the parser
    /// rejects is shown as plain text instead of being dropped.
    static func attributed(_ markdown: String) -> AttributedString {
        let options = AttributedString.MarkdownParsingOptions(interpretedSyntax: .inlineOnlyPreservingWhitespace)
        return (try? AttributedString(markdown: markdown, options: options)) ?? AttributedString(markdown)
    }
}
