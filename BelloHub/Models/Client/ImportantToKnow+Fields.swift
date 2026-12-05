//
//  ImportantToKnow+Fields.swift
//  BelloHub
//

import Foundation

extension ImportantToKnow {
    /// Everything important about the client, her marked fields included, written in `locale`.
    init(
        _ client: Client, template: RecordTemplate?, professions: [ProfessionID], formatters: Formatters, locale: Locale
    ) {
        let fields = ImportantClientFields.entries(client: client, template: template, professions: professions)
        self.init(client, fields: fields.map { field in
            FieldEntry(
                label: field.label, value: RecordEntryText.text(field.entry, formatters: formatters, locale: locale)
            )
        })
    }
}
