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
    /// What the field shows. A stored number she does not touch is never read again.
    private(set) var phone: PhoneFieldValue
    private(set) var failure: PhoneFailureReason?
    /// Counts the saves a wrong number stopped, so the field takes the focus.
    private(set) var focusRequest = 0
    private(set) var isSaving = false
    private(set) var didSave = false

    let editor: BookingSetupEditor
    private let signInPhone: String?
    let phoneEditor: PhoneFieldEditor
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
        let phoneEditor = PhoneFieldEditor(phones: phones, purpose: .business, suggestedCountry: regionCode)
        self.phoneEditor = phoneEditor
        let number = ClientWhatsApp.prefill(stored: editor.setup.clientWhatsAppE164, signInPhone: signInPhone)
        phone = number.isEmpty ? phoneEditor.empty() : phoneEditor.showing(number)
        // A number kept from before that her page cannot show stays here, with why, until she changes it.
        failure = notShownReason
    }

    // MARK: - Reading

    /// Whether her page shows a WhatsApp button now.
    var isShown: Bool {
        ClientWhatsApp.isShown(stored: editor.setup.clientWhatsAppE164, signInPhone: signInPhone)
    }

    var saveErrorMessage: String? { editor.saveErrorMessage }

    /// Why her page cannot show the number in the untouched field; nil when it can, or with none there.
    private var notShownReason: PhoneFailureReason? {
        guard let stored = phone.stored, !ClientWhatsApp.canPublish(stored) else { return nil }
        guard case .failure(let refused) = phoneEditor.phones.parse(
            stored, country: phoneEditor.suggestedCountry, purpose: .business
        ) else { return PhoneShape.isCanonical(stored) ? .tooShort : .unsupportedText }
        return refused.reason
    }

    /// The number to save: an untouched one as it is, when her page can show it.
    private var number: Result<String, PhoneFailureReason> {
        if let notShownReason { return .failure(notShownReason) }
        return phoneEditor.number(in: phone).flatMap { number in
            guard let number else { return .failure(.empty) }
            // A short line the rules know but her page cannot show yet: never saved and then left out in silence.
            if phone.stored == nil, !ClientWhatsApp.canPublish(number) { return .failure(.tooShort) }
            return .success(number)
        }
    }

    // MARK: - Actions

    func save() {
        Task { await saveAsync() }
    }

    /// Checks the number and saves it in E.164; a wrong number stays in the field with why.
    func saveAsync() async {
        guard !isSaving else { return }
        phone = phoneEditor.refreshed(phone)
        switch number {
        case .failure(.engineUnavailable):
            // The phone rules could not be read, so the number cannot be checked: the field says to try again, and
            // the toast that nothing was saved.
            failure = .engineUnavailable
            didSave = false
            toasts?.show(BookingSettingsToast.whatsAppNotSaved.message, kind: .problem)
        case .failure(let reason):
            failure = reason
            focusRequest += 1
            didSave = false
        case .success(let e164):
            failure = nil
            isSaving = true
            defer { isSaving = false }
            didSave = await editor.apply { $0.clientWhatsAppE164 = e164 }
            if didSave {
                phone = phoneEditor.showing(e164)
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
            phone = phoneEditor.empty()
            didSave = true
            toasts?.announce(BookingSettingsToast.whatsAppHidden.message, haptic: true)
        }
    }

    /// Typing again clears the old verdict.
    /// The thumbnail's WhatsApp part asks for the field (BB4): the keyboard opens on it.
    func requestFocus() {
        focusRequest += 1
    }

    func edit(_ value: PhoneFieldValue) {
        phone = value
        failure = nil
        didSave = false
    }
}
