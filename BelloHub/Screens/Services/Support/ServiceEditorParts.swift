//
//  ServiceEditorParts.swift
//  BelloHub
//

import Foundation

/// Which optional parts the service form draws and which ones "Add to service" still offers (E10, E11). A part is drawn
/// once the service has something in it, or once she added it here and has not filled it yet (`added`). Pure.
enum ServiceEditorParts {
    /// Whether the draft already holds something of `part`.
    static func has(_ part: ServiceEditorPart, in draft: ServiceDraft) -> Bool {
        switch part {
        case .options: !draft.options.isEmpty
        case .extraTime: draft.prepMinutes > 0 || draft.cleanupMinutes > 0 || draft.hasProcessing
        }
    }

    /// The parts the form draws, in the form's order.
    static func shown(in draft: ServiceDraft, added: Set<ServiceEditorPart>) -> [ServiceEditorPart] {
        ServiceEditorPart.allCases.filter { added.contains($0) || has($0, in: draft) }
    }

    /// What "Add to service" offers: the parts not drawn yet. Empty hides the menu.
    static func offered(in draft: ServiceDraft, added: Set<ServiceEditorPart>) -> [ServiceEditorPart] {
        let drawn = shown(in: draft, added: added)
        return ServiceEditorPart.allCases.filter { !drawn.contains($0) }
    }

    /// The draft after she removed `part`: its options, or its extra time, go; the rest stays.
    static func removing(_ part: ServiceEditorPart, from draft: ServiceDraft) -> ServiceDraft {
        var changed = draft
        switch part {
        case .options:
            changed.options = []
            changed.optionChoice = .one
        case .extraTime:
            changed.prepMinutes = 0
            changed.cleanupMinutes = 0
            changed.hasProcessing = false
        }
        return changed
    }
}
