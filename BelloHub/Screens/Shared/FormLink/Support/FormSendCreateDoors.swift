//
//  FormSendCreateDoors.swift
//  BelloHub
//

import Foundation

/// Which "Or create one now" doors the send sheet offers (forms-flows P0 item 2). Asking for a signature makes a
/// consent: Blank opens the consent editor (her words and the signature), never the form builder. There are no
/// consent templates, so a signature has no "From a template" door; a form gets both.
enum FormSendCreateDoors {
    static func doors(for purpose: FormSendPurpose) -> [FormSendCreateStart] {
        switch purpose {
        case .forms: [.blank, .template]
        case .signature: [.consent]
        }
    }
}
