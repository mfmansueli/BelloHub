//
//  ShareTexts+Profile.swift
//  BelloHub
//

import Foundation

extension ShareTexts {
    /// The texts for her link as her profile says them: in the language of her messages, with her first name. The one
    /// way a screen outside the booking page settings builds them (Home's quick access, the Calendar's free day), so
    /// the language and the name cannot drift between them.
    init(profile: ProfessionalProfile?, link: BookingLink?) {
        let name = profile?.displayName ?? ""
        self.init(
            localization: profile.flatMap { AppLocalization(rawValue: $0.appLocaleID) } ?? .en,
            professionalName: name.split(separator: " ").first.map(String.init) ?? name,
            displayLink: link?.display ?? "",
            messageLink: link?.messageText ?? ""
        )
    }
}
