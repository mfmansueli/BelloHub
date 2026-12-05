//
//  RememberedLines.swift
//  BelloHub
//

import Foundation

/// The one owner of what can be done with a person's remembered lines: adding, correcting and taking one out, and
/// knowing what is already there. Pure: the caller saves the client it gets back.
enum RememberedLines {
    /// One line of the list she reads: a dated one, or the text kept before lines had dates.
    enum Item: Identifiable, Hashable, Sendable {
        case note(String)
        case line(RememberedLine)

        var id: String {
            switch self {
            case .note: "note"
            case .line(let line): line.id.uuidString
            }
        }

        var text: String {
            switch self {
            case .note(let text): text
            case .line(let line): line.text
            }
        }
    }

    /// Everything remembered about the client, the undated text first, then the dated lines, oldest first.
    static func items(of client: Client) -> [Item] {
        let note = cleaned(client.importantNote ?? "")
        return (note.isEmpty ? [] : [.note(note)]) + dated(of: client).map(Item.line)
    }

    /// The dated lines, oldest first, however they were stored: a line kept from an old visit or a merge comes after
    /// newer ones in the list.
    static func dated(of client: Client) -> [RememberedLine] {
        (client.rememberedLines ?? []).filter { !cleaned($0.text).isEmpty }.enumerated()
            .sorted { ($0.element.since, $0.offset) < ($1.element.since, $1.offset) }
            .map(\.element)
    }

    /// The client with `text` remembered since `since`; unchanged when it is blank or already there.
    static func adding(
        _ text: String, since: Date, recordID: UUID? = nil, responseID: UUID? = nil, id: UUID, to client: Client
    ) -> Client {
        let words = cleaned(text)
        guard !words.isEmpty, !isRemembered(words, about: client) else { return client }
        var result = client
        result.rememberedLines = (client.rememberedLines ?? [])
            + [RememberedLine(id: id, text: words, since: since, recordID: recordID, responseID: responseID)]
        return result
    }

    /// The client with one item corrected; emptied words take it out. A line keeps the day it has been true since.
    static func setting(_ item: Item, to text: String, in client: Client) -> Client {
        let words = cleaned(text)
        guard !words.isEmpty else { return removing(item, from: client) }
        var result = client
        switch item {
        case .note: result.importantNote = words
        case .line(let line):
            result.rememberedLines = client.rememberedLines?.map { kept in
                var changed = kept
                if kept.id == line.id { changed.text = words }
                return changed
            }
        }
        return result
    }

    /// The client without one item. The visit a line came from is not touched.
    static func removing(_ item: Item, from client: Client) -> Client {
        var result = client
        switch item {
        case .note: result.importantNote = nil
        case .line(let line):
            result.rememberedLines = client.rememberedLines?.filter { $0.id != line.id }
            if result.rememberedLines?.isEmpty == true { result.rememberedLines = nil }
        }
        return result
    }

    /// Undo: the item back where it was, as long as nothing took its place meanwhile.
    static func restoring(_ item: Item, at index: Int, in client: Client) -> Client {
        var result = client
        switch item {
        case .note(let text):
            if cleaned(client.importantNote ?? "").isEmpty { result.importantNote = text }
        case .line(let line):
            var lines = client.rememberedLines ?? []
            guard !lines.contains(where: { $0.id == line.id }) else { return client }
            lines.insert(line, at: min(max(index, 0), lines.count))
            result.rememberedLines = lines
        }
        return result
    }

    /// Where a line sits in the stored list, to put it back by Undo.
    static func index(of item: Item, in client: Client) -> Int {
        guard case .line(let line) = item else { return 0 }
        return client.rememberedLines?.firstIndex { $0.id == line.id } ?? 0
    }

    /// Whether About already says this, in any of its lists: it is then never offered again.
    static func isRemembered(_ text: String, about client: Client) -> Bool {
        let key = ClientMerger.comparisonKey(cleaned(text))
        let noteLines = (client.importantNote ?? "").split(whereSeparator: \.isNewline).map(String.init)
        let kept = noteLines + [client.importantNote ?? ""] + (client.rememberedLines ?? []).map(\.text)
            + client.allergies + client.sensitivities + client.preferences + client.recurringRequests
        return kept.contains { ClientMerger.comparisonKey(cleaned($0)) == key }
    }

    /// Two people merged into one: the kept lines, then the other's that say something else.
    static func merged(_ kept: [RememberedLine]?, _ other: [RememberedLine]?) -> [RememberedLine]? {
        guard kept != nil || other != nil else { return nil }
        var ids = Set<UUID>()
        var words = Set<String>()
        return ((kept ?? []) + (other ?? [])).filter { line in
            let key = ClientMerger.comparisonKey(cleaned(line.text))
            return !key.isEmpty && ids.insert(line.id).inserted && words.insert(key).inserted
        }
    }

    private static func cleaned(_ text: String) -> String {
        text.trimmingCharacters(in: .whitespacesAndNewlines)
    }
}
