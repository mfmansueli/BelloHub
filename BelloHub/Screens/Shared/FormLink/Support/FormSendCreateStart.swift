//
//  FormSendCreateStart.swift
//  BelloHub
//

import Foundation

/// The doors at the end of "Send form" (D188, A4; canvas formularios-refino item 5, "Or create one now"): a blank
/// form straight into the builder, or her profession's templates first. Saving comes back with the new form chosen.
enum FormSendCreateStart: Hashable, Sendable, Identifiable {
    case blank
    case template
    /// "Ask for a signature": a new consent from her own words (D188 G).
    case consent

    var id: Self { self }
}
