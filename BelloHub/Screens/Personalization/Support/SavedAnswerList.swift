//
//  SavedAnswerList.swift
//  BelloHub
//

import Foundation

/// One list of "Respostas salvas" (D130): a field's answers, or one of the lists of words she saved to reuse on her
/// clients and visits (allergies, techniques…). The prototype's rule is one list per field; the saved-word lists are
/// the lists of the fields that have no template entry of their own.
enum SavedAnswerList: Hashable, Identifiable, Sendable {
    case saved(OptionContext)
    case field(profession: ProfessionID, key: String)

    var id: String {
        switch self {
        case .saved(let context): "saved.\(context.rawValue)"
        case .field(let profession, let key): "field.\(profession.rawValue).\(key)"
        }
    }

    /// Which group of "Respostas salvas" it sits in.
    enum Group: String, CaseIterable, Sendable {
        /// "Sobre o cliente": what the client's record offers.
        case client
        /// "Em cada atendimento": what a visit offers.
        case visit

        /// The same two groups as "O que anotar" (board 8K).
        var place: RecordFieldPlace {
            switch self {
            case .client: .client
            case .visit: .visit
            }
        }
    }

    /// The saved-word lists of each group, in the order the screen lists them after the fields.
    static func savedContexts(in group: Group) -> [OptionContext] {
        switch group {
        case .visit: [.technique, .reaction, .aftercare]
        case .client: [.allergy, .sensitivity, .preference, .recurringRequest]
        }
    }

    /// Whether its answers are counted on clients (a client's lists and fields) rather than on visit records.
    var countsClients: Bool {
        switch self {
        case .saved(let context): Self.savedContexts(in: .client).contains(context)
        case .field: false
        }
    }
}
