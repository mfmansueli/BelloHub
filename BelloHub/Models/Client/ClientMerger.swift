//
//  ClientMerger.swift
//  BelloHub
//

import Foundation

/// What two profiles of the same person become when she merges them. Pure: the repositories call it inside the
/// merge, so both implementations combine the client values the same way, and the merge screen can preview it.
///
/// Nothing is lost silently (CLI-03): a single value (name, phone, email, birthday) only one profile has is kept;
/// when both have a different one (`conflicts`) she chooses, and `takingFromMerged` names the fields where she chose
/// the merged profile's value (the kept profile's otherwise). Lists and tags are joined without repeating an entry;
/// the two private notes are joined into one paragraph each, or kept as one when one says what the other says.
/// Anything that protects the client wins: booking stays stopped and reminders stay off if either profile had them
/// that way.
enum ClientMerger {
    /// The fields where both profiles have a value and the values differ: the only questions the merge asks. A name
    /// written with other capitals or accents, a phone or e-mail typed the same, or a birthday that only one gives a
    /// year for is the same value.
    static func conflicts(keeping kept: Client, merging other: Client) -> [ClientMergeField] {
        ClientMergeField.allCases.filter { field in
            switch field {
            case .name: differ(kept.name, other.name, key: comparisonKey)
            case .phone: differ(kept.phoneE164, other.phoneE164) { $0 }
            case .email: differ(kept.email, other.email) { $0.lowercased() }
            case .birthday: birthdaysDiffer(kept.birthday, other.birthday)
            }
        }
    }

    static func merged(
        keeping kept: Client, merging other: Client, takingFromMerged chosen: Set<ClientMergeField> = []
    ) -> Client {
        var result = kept
        let asked = Set(conflicts(keeping: kept, merging: other)).intersection(chosen)
        if asked.contains(.name) { result.name = other.name }
        result.name = filled(result.name, other.name) ?? result.name
        result.phoneE164 = asked.contains(.phone) ? other.phoneE164 : filled(kept.phoneE164, other.phoneE164)
        result.email = asked.contains(.email) ? other.email : filled(kept.email, other.email)
        result.birthday = asked.contains(.birthday) ? other.birthday : birthday(kept.birthday, other.birthday)
        result.tagIDs = union(kept.tagIDs, other.tagIDs)
        result.noShowCountResetAt = kept.noShowCountResetAt ?? other.noShowCountResetAt
        result.createdAt = min(kept.createdAt, other.createdAt)
        // Merging an active profile into an archived one brings her back: she is still a client.
        result.isArchived = kept.isArchived && other.isArchived
        result.onlineBookingStopped = kept.onlineBookingStopped || other.onlineBookingStopped
        result.remindersEnabled = kept.remindersEnabled && other.remindersEnabled
        result.importantNote = note(kept.importantNote, other.importantNote)
        result.stopReason = result.onlineBookingStopped ? note(kept.stopReason, other.stopReason) : nil
        result.allergies = union(kept.allergies, other.allergies)
        result.sensitivities = union(kept.sensitivities, other.sensitivities)
        result.preferences = union(kept.preferences, other.preferences)
        result.recurringRequests = union(kept.recurringRequests, other.recurringRequests)
        result.fieldEntries = fieldEntries(kept.fieldEntries, other.fieldEntries)
        result.rememberedLines = RememberedLines.merged(kept.rememberedLines, other.rememberedLines)
        return result
    }

    /// Her own client fields (D128): the kept profile's answer for each field, and the merged profile's answer for a
    /// field the kept one left empty, so no answer she wrote is lost. Nil when neither had any.
    static func fieldEntries(_ kept: [RecordFieldEntry]?, _ other: [RecordFieldEntry]?) -> [RecordFieldEntry]? {
        guard kept != nil || other != nil else { return nil }
        var result = (kept ?? []).filter { !$0.value.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty }
        for entry in other ?? [] where !entry.value.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            if !result.contains(where: { $0.key == entry.key }) { result.append(entry) }
        }
        return result
    }

    // MARK: - Single values

    /// The kept value, or the other one when the kept is missing or blank.
    private static func filled(_ kept: String?, _ other: String?) -> String? {
        let keptText = kept?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        return keptText.isEmpty ? other : kept
    }

    private static func differ(_ first: String?, _ second: String?, key: (String) -> String) -> Bool {
        let one = first?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        let two = second?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        return !one.isEmpty && !two.isEmpty && key(one) != key(two)
    }

    /// The same day with a year on one side only is one birthday: the one that knows the year.
    private static func birthday(_ kept: Birthday?, _ other: Birthday?) -> Birthday? {
        guard let kept else { return other }
        guard let other, !birthdaysDiffer(kept, other), kept.year == nil else { return kept }
        return other
    }

    private static func birthdaysDiffer(_ first: Birthday?, _ second: Birthday?) -> Bool {
        guard let first, let second else { return false }
        if first.month != second.month || first.day != second.day { return true }
        if let one = first.year, let two = second.year { return one != two }
        return false
    }

    // MARK: - Lists

    /// `first` followed by what `second` has that `first` does not, in order. Entries are trimmed and compared without
    /// regard to case, accents or width, so "Fragrance-free" and "fragrance-free " are one entry; the first spelling
    /// stays.
    static func union(_ first: [String], _ second: [String]) -> [String] {
        var seen = Set<String>()
        var result: [String] = []
        for entry in first + second {
            let trimmed = entry.trimmingCharacters(in: .whitespacesAndNewlines)
            guard !trimmed.isEmpty, seen.insert(comparisonKey(trimmed)).inserted else { continue }
            result.append(trimmed)
        }
        return result
    }

    static func union(_ first: [UUID], _ second: [UUID]) -> [UUID] {
        var seen = Set<UUID>()
        return (first + second).filter { seen.insert($0).inserted }
    }

    // MARK: - Notes

    /// Two private notes as one. Blank notes disappear, a note that says the same as the other (or contains it) is
    /// not repeated, and two different notes are kept as two paragraphs, the kept profile's first.
    static func note(_ first: String?, _ second: String?) -> String? {
        let one = first?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        let two = second?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        if one.isEmpty { return two.isEmpty ? nil : two }
        if two.isEmpty { return one }
        let oneKey = comparisonKey(one)
        let twoKey = comparisonKey(two)
        if oneKey.contains(twoKey) { return one }
        if twoKey.contains(oneKey) { return two }
        return "\(one)\n\n\(two)"
    }

    /// How two entries are compared for "the same": without regard to case, accents or width.
    static func comparisonKey(_ text: String) -> String {
        text.folding(options: [.caseInsensitive, .diacriticInsensitive, .widthInsensitive], locale: nil)
    }
}
