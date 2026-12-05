//
//  RecordChangeWording.swift
//  BelloHub
//

import Foundation

/// The words of a change in the History (board 7G): "About Marina changed", then the field, what it said at first and
/// what it says now, in her own words and quoted, and the day. Her records side by side, never a verdict. Pure.
enum RecordChangeWording {
    /// "About Marina changed", or "Changed between visits" for a field she fills in at each visit, not kept in About.
    static func title(_ change: RecordChange, firstName: String, locale: Locale) -> String {
        guard change.visitID == nil else {
            return LocalizedStringResource("clientRecord.timeline.change.visitsTitle").resolved(in: locale)
        }
        return LocalizedStringResource(
            "clientRecord.timeline.change.title", defaultValue: "About \(BidiIsolate.wrap(firstName)) changed"
        ).resolved(in: locale)
    }

    /// "Home routine, from “Gentle soap” to “Gentle soap; sunscreen” · from an answer, today".
    static func detail(_ change: RecordChange, formatters: Formatters, now: Date) -> String {
        let locale = formatters.locale
        let name = BidiIsolate.wrap(change.name)
        let from = value(change.from, formatters: formatters)
        let to = value(change.to, formatters: formatters)
        let words: LocalizedStringResource = if from.isEmpty {
            LocalizedStringResource(
                "clientRecord.timeline.change.detailFromEmpty", defaultValue: "\(name), from empty to “\(to)”"
            )
        } else {
            LocalizedStringResource(
                "clientRecord.timeline.change.detail", defaultValue: "\(name), from “\(from)” to “\(to)”"
            )
        }
        return "\(words.resolved(in: locale)) · \(origin(change, formatters: formatters, now: now))"
    }

    /// The whole line for VoiceOver: the same sentence with no quotation marks, dot or isolate marks.
    static func spoken(_ change: RecordChange, firstName: String, formatters: Formatters, now: Date) -> String {
        let locale = formatters.locale
        let name = BidiIsolate.wrap(change.name)
        let from = value(change.from, formatters: formatters)
        let to = value(change.to, formatters: formatters)
        let words: LocalizedStringResource = if from.isEmpty {
            LocalizedStringResource(
                "clientRecord.timeline.change.spokenFromEmpty", defaultValue: "\(name), from empty to \(to)"
            )
        } else {
            LocalizedStringResource(
                "clientRecord.timeline.change.spoken", defaultValue: "\(name), from \(from) to \(to)"
            )
        }
        return SpokenLabel.join(
            [
                title(change, firstName: firstName, locale: locale), words.resolved(in: locale),
                origin(change, formatters: formatters, now: now)
            ],
            locale: locale
        )
    }

    /// "from an answer, today" when she kept it from a client's answer; otherwise the day alone.
    private static func origin(_ change: RecordChange, formatters: Formatters, now: Date) -> String {
        let day = BidiIsolate.wrap(formatters.todayOrRecentDate(change.to.date, now: now))
        guard change.isFromAnswer else { return day }
        return LocalizedStringResource(
            "clientRecord.timeline.change.fromAnswer", defaultValue: "from an answer, \(day)"
        ).resolved(in: formatters.locale)
    }

    private static func value(_ moment: RecordChange.Moment, formatters: Formatters) -> String {
        BidiIsolate.wrap(RecordEntryText.text(moment.entry, formatters: formatters, locale: formatters.locale))
    }
}
