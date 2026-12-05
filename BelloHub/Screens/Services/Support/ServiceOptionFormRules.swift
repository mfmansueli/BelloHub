//
//  ServiceOptionFormRules.swift
//  BelloHub
//

import Foundation

/// The rules of the options while she edits a service (D183): which names and prices are accepted, how a draft
/// becomes an option, and adding, changing and removing one in the service form. What an option means for a visit
/// (time, price, the composed name) belongs to `ServiceOptionRules`. Pure.
enum ServiceOptionFormRules {
    /// How many option rows the form shows before "N more options".
    static let previewCount = 4

    /// Whether she can add one more option: the server takes at most `ServiceOptionRules.maximumOptions`.
    static func canAdd(to options: [ServiceOption]) -> Bool {
        options.count < ServiceOptionRules.maximumOptions
    }

    static func issues(
        in draft: ServiceOptionDraft, among options: [ServiceOption], editing id: UUID? = nil, locale: Locale
    ) -> [ServiceOptionFormIssue] {
        var found: [ServiceOptionFormIssue] = []
        switch CatalogNameRules.check(draft.name, among: options.filter { $0.id != id }.map(\.name)) {
        case .accepted: break
        case .empty: found.append(.nameEmpty)
        case .tooLong: found.append(.nameTooLong)
        case .duplicate: found.append(.nameTaken)
        }
        if PriceInput(draft.priceText, locale: locale).isInvalid { found.append(.priceInvalid) }
        return found
    }

    /// The options after the draft is saved: a new one goes last, a changed one keeps its id and place. Nil when the
    /// draft has an issue or there is no room for a new one.
    static func saving(
        _ draft: ServiceOptionDraft, in options: [ServiceOption], editing id: UUID? = nil, locale: Locale,
        makeID: () -> UUID = UUID.init
    ) -> [ServiceOption]? {
        guard issues(in: draft, among: options, editing: id, locale: locale).isEmpty,
              let name = CatalogNameRules.check(draft.name, among: options.filter { $0.id != id }.map(\.name))
                .acceptedName else { return nil }
        let price = PriceInput(draft.priceText, locale: locale).amount
        if let id, let index = options.firstIndex(where: { $0.id == id }) {
            var changed = options
            changed[index].name = name
            changed[index].minutes = max(draft.minutes, 1)
            changed[index].priceAmount = price
            return changed
        }
        guard canAdd(to: options) else { return nil }
        let option = ServiceOption(
            id: makeID(), name: name, minutes: max(draft.minutes, 1), priceAmount: price,
            position: PositionRules.next(after: options)
        )
        return options + [option]
    }

    static func removing(_ id: UUID, from options: [ServiceOption]) -> [ServiceOption] {
        PositionRules.renumbered(options.filter { $0.id != id })
    }

    /// The rows the form shows: the first few until she asks for the rest.
    static func visible(_ options: [ServiceOption], showsAll: Bool) -> (shown: [ServiceOption], hidden: Int) {
        guard !showsAll, options.count > previewCount + 1 else { return (options, 0) }
        return (Array(options.prefix(previewCount)), options.count - previewCount)
    }
}
