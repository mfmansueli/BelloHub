//
//  LegalTextRenderer+Build.swift
//  BelloHub
//

extension LegalTextRenderer.PendingStyle {
    /// A debug build shows an unfilled placeholder as `[[OPERATOR_NAME pending]]`, so nobody mistakes it for a
    /// finished text. Every value of a bundled notice is filled (`LegalTextValues.forNotice`); a release build still
    /// never shows a raw `{{TOKEN}}`, should a new placeholder ever arrive without its value.
    static var forThisBuild: LegalTextRenderer.PendingStyle {
        #if DEBUG
        .visible
        #else
        .hidden
        #endif
    }
}
