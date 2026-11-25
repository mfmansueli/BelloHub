//
//  ReadyNextSteps.swift
//  BelloHub
//

/// What the Ready screen says is left before clients can book her (ENTRY-01): her page is the next step, always, and
/// the WhatsApp number when the setup ends with none (Apple sign-in and the field left empty). Home takes over after
/// "Go to Home". Pure.
enum ReadyNextSteps {
    enum Item: Equatable, Sendable {
        /// Choose the booking address and go online (More, Booking page).
        case goOnline
        /// No number for clients to write to yet (WhatsApp for clients, same screen).
        case whatsApp
    }

    /// `whatsAppChoice` is what the setup stores (`ClientWhatsApp.setupChoice`), `signInPhone` her sign-in phone.
    static func items(whatsAppChoice: String?, signInPhone: String?) -> [Item] {
        let hasNumber = ClientWhatsApp.isShown(stored: whatsAppChoice, signInPhone: signInPhone)
        return hasNumber ? [.goOnline] : [.goOnline, .whatsApp]
    }
}
