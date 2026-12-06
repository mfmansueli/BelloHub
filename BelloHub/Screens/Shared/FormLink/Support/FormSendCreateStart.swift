//
//  FormSendCreateStart.swift
//  BelloHub
//

import Foundation

/// The two doors at the end of "Send form" (D188, A4; canvas formularios-refino item 5, "Or create one now"): a blank
/// form straight into the builder, or her profession's templates first. Saving comes back with the new form chosen.
enum FormSendCreateStart: Hashable, Sendable, Identifiable {
    case blank
    case template

    var id: Self { self }
}
