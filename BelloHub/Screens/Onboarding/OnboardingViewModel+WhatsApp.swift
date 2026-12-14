//
//  OnboardingViewModel+WhatsApp.swift
//  BelloHub
//

import Foundation

/// "WhatsApp for clients" on About you (D62-1): optional, with a country of its own.
extension OnboardingViewModel {
    /// What the field shows: what she typed, else her sign-in phone, else nothing, in her business country.
    var clientWhatsApp: PhoneFieldValue {
        guard let typed = draft.clientWhatsApp else {
            if draft.clientWhatsAppRegionCode == nil, let signInPhone { return phoneEditor.showing(signInPhone) }
            return phoneEditor.empty(in: draft.clientWhatsAppRegionCode ?? draft.regionCode)
        }
        let isChosen = draft.clientWhatsAppCountryChosen ?? false
        if let shown = shownClientWhatsApp, shown.text == typed, shown.country == draft.clientWhatsAppRegionCode,
           shown.isCountryChosen == isChosen {
            return shown
        }
        let shown = phoneEditor.typed(typed, country: draft.clientWhatsAppRegionCode, isCountryChosen: isChosen)
        shownClientWhatsApp = shown
        return shown
    }

    func setClientWhatsApp(_ value: PhoneFieldValue) {
        shownClientWhatsApp = value
        updateDraft {
            $0.clientWhatsApp = value.text
            $0.clientWhatsAppRegionCode = value.country
            $0.clientWhatsAppCountryChosen = value.isCountryChosen
        }
        clientWhatsAppFailure = nil
    }

    /// Progress saved before the number had its own country read it in the business country: that one, once.
    func keepCountryOfOldWhatsApp() {
        guard draft.clientWhatsApp?.isEmpty == false, draft.clientWhatsAppCountryChosen == nil,
              draft.clientWhatsAppRegionCode == nil else { return }
        updateDraft { $0.clientWhatsAppRegionCode = $0.regionCode }
    }

    /// False (with the reason on the field) when she typed a number that cannot be right.
    func checkClientWhatsApp() -> Bool {
        let refreshed = phoneEditor.refreshed(clientWhatsApp)
        if refreshed != clientWhatsApp { setClientWhatsApp(refreshed) }
        guard draft.clientWhatsApp != nil, case .failure(let reason) = phoneEditor.number(in: clientWhatsApp) else {
            clientWhatsAppFailure = nil
            return true
        }
        clientWhatsAppFailure = reason
        clientWhatsAppFocusRequest += 1
        return false
    }

    /// The number her page will offer, as clients read it: the line under the field (MR-O4) and Ready's row. Nil while
    /// what she types is not a whole number yet, and when the page shows no button.
    var clientWhatsAppOnPage: String? {
        if let typed = draft.clientWhatsApp, !typed.trimmingCharacters(in: .whitespaces).isEmpty,
           (try? phoneEditor.number(in: clientWhatsApp).get()) == nil {
            return nil
        }
        return ClientWhatsApp.published(stored: clientWhatsAppChoice, signInPhone: signInPhone)
            .map(PhoneFormatter.shown)
    }

    /// What goes into her booking setup (`ClientWhatsApp.setupChoice`); nil stores nothing.
    var clientWhatsAppChoice: String? {
        guard draft.clientWhatsApp != nil else { return nil }
        let number = try? phoneEditor.number(in: clientWhatsApp).get()
        return ClientWhatsApp.setupChoice(
            typed: draft.clientWhatsApp, normalized: number, signInPhone: signInPhone
        )
    }
}
