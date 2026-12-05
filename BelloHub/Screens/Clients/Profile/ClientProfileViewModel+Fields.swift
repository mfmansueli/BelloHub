//
//  ClientProfileViewModel+Fields.swift
//  BelloHub
//

import Foundation

/// What she writes about the person from the record ("Sobre").
extension ClientProfileViewModel {
    /// Every row of About, filled in or not.
    func aboutRows(formatters: Formatters, locale: Locale) -> [AboutClientRow] {
        guard let client = snapshot?.client else { return [] }
        return AboutClientRow.rows(
            client: client, fields: fieldRows, fieldSources: fieldSources, formatters: formatters, locale: locale
        )
    }

    /// Keeps her answer to one of her client fields on the client, in the vault (an empty answer removes it). True once
    /// the vault holds it: the sheet that asks stays open until then. The client is read again first, so an answer
    /// never writes back an older copy of what another screen changed meanwhile.
    func saveField(_ entry: RecordFieldEntry, toasts: ToastService? = nil) async -> Bool {
        guard let repository = vault.repository else { return false }
        do {
            guard var client = try await repository.client(id: clientID) else { return false }
            client.fieldEntries = ClientFieldRows.updating(client.fieldEntries, with: entry)
            _ = try await repository.save(client)
        } catch {
            return false
        }
        let isEmptied = entry.value.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
        toasts?.showOnReturn((isEmptied ? ClientRecordToast.removed : .saved).message)
        await reload()
        return true
    }
}
