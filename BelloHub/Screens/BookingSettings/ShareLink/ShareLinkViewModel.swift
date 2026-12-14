//
//  ShareLinkViewModel.swift
//  BelloHub
//

import CoreGraphics
import Foundation
import Observation

/// State and actions of Share your link (6.8): her address (typed, suggested, checked and saved), the link, its QR
/// code and the texts she copies. Nothing is published here: the address is her choice, the server confirms it when
/// she goes online (S8), and until then the screen says so instead of pretending the link works.
@MainActor
@Observable
final class ShareLinkViewModel {
    /// Which copy button just worked, so it can say "Copied" for a moment.
    enum Copied: Equatable {
        case link
        case instagram
        case whatsApp
    }

    /// The address field: what she typed and what the server said (`LinkAddressChecker`, shared with the setup).
    let checker: LinkAddressChecker
    /// What she typed in the address field, always already clean (lowercase, no accents, hyphens for spaces).
    var draft: String { checker.draft }
    var status: AddressStatus { checker.status }
    private(set) var copied: Copied?
    private(set) var isSavingAddress = false
    /// The QR code of the saved link, drawn once per address (making one is not free), or nil without an address.
    private(set) var qrImage: CGImage?

    let editor: BookingSetupEditor
    let suggestions: [String]
    let localization: AppLocalization
    let professionalName: String

    private let booking: any BookingRepository
    private let clipboard: any ClipboardWriting
    private let baseURL: URL
    private let copiedDuration: Duration
    /// The app's toasts; nil in previews and older tests. Every result here shows in place (Saved, Copied), so it is
    /// said to VoiceOver only (S16, S25).
    private let toasts: ToastService?
    private var copiedTask: Task<Void, Never>?

    init(
        editor: BookingSetupEditor,
        displayName: String,
        businessName: String,
        localization: AppLocalization,
        booking: any BookingRepository = OfflineBookingRepository(),
        clipboard: any ClipboardWriting = SystemClipboard(),
        baseURL: URL = BookingLink.defaultBaseURL,
        debounce: Duration = .milliseconds(400),
        copiedDuration: Duration = .seconds(2),
        toasts: ToastService? = nil
    ) {
        self.editor = editor
        self.toasts = toasts
        self.localization = localization
        self.booking = booking
        self.clipboard = clipboard
        self.baseURL = baseURL
        self.copiedDuration = copiedDuration
        professionalName = displayName.split(separator: " ").first.map(String.init) ?? displayName
        suggestions = BookingSlug.suggestions(displayName: displayName, businessName: businessName)
        checker = LinkAddressChecker(draft: editor.setup.slug ?? "", debounce: debounce) { [booking] slug in
            try await booking.isSlugAvailable(slug)
        }
        refreshQR()
    }

    // MARK: - Reading

    /// The address she saved, as a link; nil until she saved one.
    var savedLink: BookingLink? {
        editor.setup.slug.map { BookingLink(slug: $0, baseURL: baseURL) }
    }

    /// The host that stands in front of the field (`bellohub.app`).
    var host: String {
        BookingLink(slug: "", baseURL: baseURL).host
    }

    /// The texts she shares, for the saved link; nil until she saved an address.
    var texts: ShareTexts? {
        savedLink.map {
            ShareTexts(
                localization: localization, professionalName: professionalName, displayLink: $0.display,
                messageLink: $0.messageText
            )
        }
    }

    /// Whether the text in the field can be saved: valid, different from what is saved, and not known to be taken.
    var canSaveAddress: Bool {
        checker.isUsable && draft != editor.setup.slug
    }

    /// The saved address is the one in the field: the Save button turns into "Saved".
    var isAddressSaved: Bool {
        editor.setup.slug != nil && editor.setup.slug == draft
    }

    /// A booking-setup save that failed elsewhere and still waits for her; the page shows it.
    var errorMessage: String? { editor.saveErrorMessage }
    /// Why the last address save failed. Only the "Your link" sheet shows it, so a failure reads once, where she typed
    /// (FD-67), and it goes with the sheet.
    private(set) var addressSaveError: String?

    // MARK: - Address

    func appear() {
        editor.adoptStored()
        if draft.isEmpty, let slug = editor.setup.slug { checker.show(slug) }
        refreshQR()
    }

    /// Back to the saved address once the "Your link" sheet closes, so what she typed and did not save goes with it.
    func resetDraft() {
        checker.show(editor.setup.slug ?? "")
        addressSaveError = nil
    }

    /// Called as she types: cleans the text, and checks it after a short pause.
    func updateDraft(_ raw: String) {
        checker.update(raw)
    }

    /// Asks the server whether `slug` is free. Used by the typing pause and by tests.
    func checkAddress(_ slug: String) async {
        await checker.checkNow(slug)
    }

    /// Saves the address in the field. Returns whether it was saved.
    @discardableResult
    func saveAddress() async -> Bool {
        guard canSaveAddress, !isSavingAddress else { return false }
        isSavingAddress = true
        defer { isSavingAddress = false }
        let slug = draft
        let saved = await editor.apply { $0.slug = slug }
        // The editor's message would also show on the page behind the sheet: the sheet keeps it alone.
        addressSaveError = saved ? nil : editor.saveErrorMessage
        if !saved { editor.dismissSaveError() }
        refreshQR()
        if saved { toasts?.announce(BookingSettingsToast.addressSaved.message, haptic: true) }
        return saved
    }

    func dismissError() {
        editor.dismissSaveError()
    }

    // MARK: - Copying

    func copyLink() {
        guard let link = savedLink else { return }
        copy(link.url.absoluteString, as: .link)
    }

    func copyInstagram() {
        guard let text = texts?.instagramBio else { return }
        copy(text, as: .instagram)
    }

    func copyWhatsApp() {
        guard let text = texts?.whatsAppGreeting else { return }
        copy(text, as: .whatsApp)
    }

    // MARK: - Private

    private func refreshQR() {
        qrImage = savedLink.flatMap { QRCodeRenderer.image(for: $0.url.absoluteString) }
    }

    private func copy(_ text: String, as kind: Copied) {
        clipboard.write(text)
        copied = kind
        toasts?.announce(kind == .link ? SettingsToastText.linkCopied : SettingsToastText.copied, haptic: true)
        copiedTask?.cancel()
        copiedTask = Task { [copiedDuration] in
            try? await Task.sleep(for: copiedDuration)
            guard !Task.isCancelled else { return }
            copied = nil
        }
    }
}
