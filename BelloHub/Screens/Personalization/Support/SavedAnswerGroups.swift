//
//  SavedAnswerGroups.swift
//  BelloHub
//

import Foundation

/// Which lists "Respostas salvas" shows, in which group and order (D130). Pure, so the rule is tested without a view:
/// every visit field that has answers (a choice always, a written field once it offers any or has archived ones), then
/// the visit's saved-word lists; on the client side her client fields with answers, then the client's lists. Fields of
/// every profession she has are listed, in her order.
enum SavedAnswerGroups {
    static func lists(
        in group: SavedAnswerList.Group, template: RecordTemplate, professions: [ProfessionID],
        answersOf: (RecordFieldSetting) -> [String]
    ) -> [SavedAnswerList] {
        let fields = professions.flatMap { profession in
            switch group {
            case .visit: template.visitFields(for: profession)
            case .client: template.clientFields(for: profession)
            }
        }
        let withAnswers = fields.filter { field in
            guard FieldAnswerRules.hasAnswers(field.kind) else { return false }
            return field.kind.hasOptions || !answersOf(field).isEmpty || !field.archivedOptions.isEmpty
        }
        return withAnswers.map { .field(profession: $0.profession, key: $0.key) }
            + SavedAnswerList.savedContexts(in: group).map(SavedAnswerList.saved)
    }
}
