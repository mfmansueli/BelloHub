//
//  FieldDetail.swift
//  BelloHub
//

import Foundation

/// One part of the line under a field's name in "Ficha e atendimento" (D130): "Várias opções · 4 respostas ·
/// necessário · criado por você · só Limpeza de pele". The rule of which parts show, in which order, lives here; the
/// row only says each part in her language.
enum FieldDetail: Equatable, Sendable {
    case kind(RecordFieldKind)
    case answers(Int)
    /// Needed before a visit's record can be finalized.
    case required
    /// A visit field she created (the catalog's are not marked).
    case mine
    /// Asked only at visits of these services, named in her language.
    case onlyFor(String)
    /// A client field shown in "Importante saber".
    case important

    /// The parts for `field`, given how many answers it offers and the services it is narrowed to (nil: every one).
    static func parts(of field: RecordFieldSetting, answerCount: Int, services: String?) -> [FieldDetail] {
        var parts: [FieldDetail] = [.kind(field.kind)]
        if FieldAnswerRules.hasAnswers(field.kind), answerCount > 0 { parts.append(.answers(answerCount)) }
        switch field.place {
        case .visit:
            if field.isRequired { parts.append(.required) }
            if field.isCustom { parts.append(.mine) }
            if let services { parts.append(.onlyFor(services)) }
        case .client:
            if field.showsInImportant { parts.append(.important) }
        }
        return parts
    }

    /// "only Peel, Lash lift": the row shows it on its own line, under the others.
    var isServices: Bool {
        if case .onlyFor = self { true } else { false }
    }
}
