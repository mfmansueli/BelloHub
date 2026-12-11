//
//  SetPricesRules.swift
//  BelloHub
//

import Foundation

/// The rules of Set prices (canvas `servicos-editor-2026-12` V1-V4, D262). Pure: which prices to ask for, whether
/// Save may run, and the services with the typed values in them. Who waits is `ServiceValue`'s rule.
enum SetPricesRules {
    /// The rows, in her order: a plain service waiting for its value is one row; a service with options asks for each
    /// option without a value (the page reads "From" the cheapest one with a value, D258), so one value is enough
    /// for it to be booked.
    static func rows(for services: [Service]) -> [SetPricesRow] {
        ServiceValue.waiting(services).flatMap { service -> [SetPricesRow] in
            let options = ServiceOptionRules.options(of: service)
            guard !options.isEmpty else {
                return [SetPricesRow(
                    serviceID: service.id, optionID: nil, serviceName: service.name, optionName: nil,
                    minutes: service.durationMinutes
                )]
            }
            return options.filter { $0.priceAmount == nil }.map { option in
                SetPricesRow(
                    serviceID: service.id, optionID: option.id, serviceName: service.name, optionName: option.name,
                    minutes: option.minutes
                )
            }
        }
    }

    /// What she typed in each field, read in her language (`PriceInput`).
    static func inputs(_ texts: [String: String], locale: Locale) -> [String: PriceInput] {
        texts.mapValues { PriceInput($0, locale: locale) }
    }

    /// Something was typed in a field: Cancel asks before dropping it (D271).
    static func hasChanges(_ texts: [String: String]) -> Bool {
        texts.values.contains { !$0.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty }
    }

    /// Save runs once one price is typed and none is something other than a number (V2, V3). Empty fields are fine:
    /// those services stay "No price".
    static func canSave(_ inputs: [String: PriceInput]) -> Bool {
        let values = inputs.values
        return values.contains { $0.amount != nil } && !values.contains(where: \.isInvalid)
    }

    /// The services that change, with the typed values in them; the rest are left alone.
    static func applying(_ inputs: [String: PriceInput], rows: [SetPricesRow], to services: [Service]) -> [Service] {
        var changed: [UUID: Service] = [:]
        for row in rows {
            guard let amount = inputs[row.id]?.amount,
                  var service = changed[row.serviceID] ?? services.first(where: { $0.id == row.serviceID })
            else { continue }
            if let optionID = row.optionID {
                guard let index = service.options?.firstIndex(where: { $0.id == optionID }) else { continue }
                service.options?[index].priceAmount = amount
            } else {
                service.priceAmount = amount
            }
            changed[row.serviceID] = service
        }
        return services.compactMap { changed[$0.id] }
    }
}
