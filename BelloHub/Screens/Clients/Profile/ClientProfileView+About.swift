//
//  ClientProfileView+About.swift
//  BelloHub
//

import SwiftUI

extension ClientProfileView {
    /// The rows of About. A field she switched off keeps its answer and opens the field itself (8P).
    func aboutActions(clientID: UUID) -> AboutClientActions {
        AboutClientActions(
            editList: { about.editingList = $0 },
            editNote: { about.showsNote = true },
            open: { row in
                if let field = row.switchedOff { about.editingField = field } else { about.filling = row }
            },
            add: { about.showsAdd = true }
        )
    }
}
