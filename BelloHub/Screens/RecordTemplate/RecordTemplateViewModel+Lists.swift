//
//  RecordTemplateViewModel+Lists.swift
//  BelloHub
//

import Foundation

// MARK: - The lists of "Ficha e atendimento" (D130)

extension RecordTemplateViewModel {
    /// "Atendimento › Em uso": the visit fields switched on, the catalog's and hers, in the form's order (D130).
    func fieldsInUse(for profession: ProfessionID) -> [RecordFieldSetting] {
        template.visitFields(for: profession).filter(\.isOn)
    }

    /// "Atendimento › Desligados": the visit fields switched off; what records hold for them stays.
    func switchedOffFields(for profession: ProfessionID) -> [RecordFieldSetting] {
        template.visitFields(for: profession).filter { !$0.isOn }
    }

    /// "Sobre o cliente › Seus campos": her client fields the record asks, in her order.
    func clientFieldsInUse(for profession: ProfessionID) -> [RecordFieldSetting] {
        clientFields(for: profession).filter(\.isOn)
    }

    /// "Sobre o cliente › Desligados": her client fields the record no longer asks; what was written stays (8I).
    func switchedOffClientFields(for profession: ProfessionID) -> [RecordFieldSetting] {
        clientFields(for: profession).filter { !$0.isOn }
    }

    /// Her client fields, on and off, in her order (D130).
    func clientFields(for profession: ProfessionID) -> [RecordFieldSetting] {
        template.clientFields(for: profession)
    }

    /// The answers a field offers now, for its row and its editor (`FieldAnswerRules.active`).
    func answers(of field: RecordFieldSetting) -> [String] {
        FieldAnswerRules.active(field, catalogTags: catalogTags(of: field))
    }

    /// The parts of the line under a field's name.
    func details(of field: RecordFieldSetting) -> [FieldDetail] {
        FieldDetail.parts(
            of: field, answerCount: answers(of: field).count, products: isProducts(field) ? productCount : 0,
            services: servicesSummary(of: field)
        )
    }

    /// "Only for Brow lamination, Lash lift", or nil when the field is asked for every service. Services that no
    /// longer exist are not named; switched-off ones are, since they still narrow the field (FT-03).
    func servicesSummary(of field: RecordFieldSetting) -> String? {
        servicesSummary(of: field.serviceIDs, locale: InterfaceLocale.current)
    }

    func servicesSummary(of serviceIDs: [UUID], locale: Locale) -> String? {
        let known = services + switchedOffServices
        let names = serviceIDs.compactMap { id in known.first { $0.id == id }?.name }
        guard !names.isEmpty else { return nil }
        return names.formatted(.list(type: .and, width: .short).locale(locale))
    }

    /// The services "Appears in" lists: the active ones, then the switched-off ones already chosen, so a save keeps
    /// them unless she unticks them (before FT-03 the sheet dropped them in silence).
    func servicesToChoose(chosen serviceIDs: [UUID]) -> [Service] {
        services + switchedOffServices.filter { serviceIDs.contains($0.id) }
    }

    /// The quick answers a catalog field offers on the visit form (`RecordFieldSetting.quickAnswers`).
    func quickAnswers(of field: RecordFieldSetting) -> [String] {
        field.quickAnswers(catalogTags: catalogTags(of: field))
    }

    /// Whether the field's answers are hers rather than the profession's, so Record fields offers to put those back.
    func hasOwnAnswers(_ field: RecordFieldSetting) -> Bool {
        field.kind == .text && (field.replacesCatalogAnswers || !field.options.isEmpty)
            && field.options != catalogTags(of: field)
    }

    /// The profession's suggested answers for a field, from the catalog.
    func catalogTags(of field: RecordFieldSetting) -> [String] {
        catalog.entry(for: field.profession)?.fields.first { $0.key == field.key }?.tags ?? []
    }
}
