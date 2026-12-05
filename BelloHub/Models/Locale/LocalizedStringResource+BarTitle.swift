//
//  LocalizedStringResource+BarTitle.swift
//  BelloHub
//

import Foundation

extension LocalizedStringResource {
    /// A navigation bar's title ("Edit client", "About Ana") without the isolate marks around its argument: the bar
    /// draws the title as plain text for VoiceOver and braille too, so a spoken label would not reach it, and one
    /// argument at an end of a one-line title needs no isolate to stay in order.
    func barTitle(in locale: Locale) -> String {
        var copy = self
        copy.locale = locale
        return BidiIsolate.strip(String(localized: copy))
    }
}
