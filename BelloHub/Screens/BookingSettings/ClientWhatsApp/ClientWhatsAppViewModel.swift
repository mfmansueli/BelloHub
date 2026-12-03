//
//  ClientWhatsAppViewModel.swift
//  BelloHub
//

import Foundation
import Observation

/// "WhatsApp for clients" (D62-1): the number her booking page opens when a client wants to write to her. It starts as
/// her sign-in phone; she can change it, or show none. Saved through the `BookingSetupEditor`, so the page is
/// republished with it.
@MainActor
@Observable
final class ClientWhatsAppViewModel {
    var number: String
    private(set) var failure: PhoneFailureReason?
    private(set) var isSaving = false
    private(set) var didSave = false

    let editor: BookingSetupEditor
    private let signInPhone: String?
    /// Her business region: the country a national number is read in.
    private let regionCode: String
    private let phones: PhoneNormalizer
    private let formatter: PhoneFormatter
    /// The app's toasts; nil in previews and older tests. The Save label already says Saved, so a save is said to
    /// VoiceOver only (S24).
    private let toasts: ToastService?

    init(
        editor: BookingSetupEditor, regionCode: String, signInPhone: String?,
        phones: any PhoneParsing = JSPhoneEngine.shared, toasts: ToastService? = nil
    ) {
        self.editor = editor
        self.toasts = toasts
        self.signInPhone = signInPhone
        self.regionCode = regionCode
        self.phones = PhoneNormalizer(phones: phones)
        let formatter = PhoneFormatter(phones: phones)
        self.formatter = formatter
        number = formatter.international(
            ClientWhatsApp.prefill(stored: editor.setup.clientWhatsAppE164, signInPhone: signInPhone)
        )
    }

    // MARK: - Reading

    /// Whether her page shows a WhatsApp button now.
    var isShown: Bool {
        ClientWhatsApp.isShown(stored: editor.setup.clientWhatsAppE164, signInPhone: signInPhone)
    }

    var saveErrorMessage: String? { editor.saveErrorMessage }

    // MARK: - Actions

    func save() {
        Task { await saveAsync() }
    }

    /// Checks the number in her business region and saves it in E.164; a wrong number stays in the field with why.
    func saveAsync() async {
        guard !isSaving else { return }
        switch phones.normalize(number, country: regionCode, purpose: .business) {
        case .failure(.engineUnavailable):
            // The phone rules could not be read, so the number cannot be checked: say it was not saved instead of a
            // button that does nothing.
            didSave = false
            toasts?.show(BookingSettingsToast.whatsAppNotSaved.message, kind: .problem)
        case .failure(let reason):
            failure = reason
            didSave = false
        case .success(let e164):
            failure = nil
            isSaving = true
            defer { isSaving = false }
            didSave = await editor.apply { $0.clientWhatsAppE164 = e164 }
            if didSave {
                number = formatter.international(e164)
                toasts?.announce(BookingSettingsToast.whatsAppSaved.message, haptic: true)
            }
        }
    }

    func hide() {
        Task { await hideAsync() }
    }

    /// Her page shows no WhatsApp button; "message her" exits then say they cannot write to her.
    func hideAsync() async {
        guard !isSaving else { return }
        isSaving = true
        defer { isSaving = false }
        failure = nil
        if await editor.apply({ $0.clientWhatsAppE164 = "" }) {
            number = ""
            didSave = true
            toasts?.announce(BookingSettingsToast.whatsAppHidden.message, haptic: true)
        }
    }

    /// Typing again clears the old verdict.
    func edited() {
        failure = nil
        didSave = false
    }
}
