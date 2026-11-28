//
//  LinkAddressChecker.swift
//  BelloHub
//

import Foundation
import Observation

/// How a screen asks the server whether an address is free (`BookingRepository.isSlugAvailable`).
typealias SlugCheck = @MainActor (_ slug: String) async throws -> SlugAvailability

/// The address part of her link as she types it: cleaned on every letter, checked against the app's rules at once and
/// against the server after a short pause. Share your link and the setup's Ready step (D115) share it, so the field
/// says the same thing in both.
@MainActor
@Observable
final class LinkAddressChecker {
    /// What she typed, always already clean (lowercase, no accents, hyphens for spaces).
    private(set) var draft: String
    private(set) var status = AddressStatus.idle

    @ObservationIgnored private let check: SlugCheck
    @ObservationIgnored private let debounce: Duration
    @ObservationIgnored private var checkTask: Task<Void, Never>?

    init(draft: String = "", debounce: Duration = .milliseconds(400), check: @escaping SlugCheck) {
        self.draft = draft
        self.debounce = debounce
        self.check = check
    }

    /// An address that can be used: valid by the app's rules and not known to be taken.
    var isUsable: Bool {
        guard BookingSlug.validate(draft) == nil else { return false }
        switch status {
        case .taken, .reserved, .invalid, .checking: return false
        case .idle, .available, .unchecked: return true
        }
    }

    /// Shows `slug` without checking it (her saved address).
    func show(_ slug: String) {
        checkTask?.cancel()
        draft = slug
        status = .idle
    }

    /// Called as she types: cleans the text, and checks it after a short pause.
    func update(_ raw: String) {
        let cleaned = BookingSlug.sanitizedWhileTyping(raw)
        draft = cleaned
        checkTask?.cancel()
        guard !cleaned.isEmpty else {
            status = .idle
            return
        }
        if let issue = BookingSlug.validate(cleaned) {
            // A trailing hyphen is how she separates words: not an error while she may still be typing.
            status = issue == .hyphenEdges && cleaned.hasSuffix("-") ? .idle : .invalid(issue)
            return
        }
        status = .checking
        checkTask = Task { [debounce] in
            try? await Task.sleep(for: debounce)
            guard !Task.isCancelled else { return }
            await checkNow(cleaned)
        }
    }

    /// Checks the address shown now (`show`), at once: the Ready step's suggestion.
    func checkShown() async {
        checkTask?.cancel()
        if let issue = BookingSlug.validate(draft) {
            status = .invalid(issue)
            return
        }
        status = .checking
        await checkNow(draft)
    }

    /// Asks the server whether `slug` is free. Used by the typing pause and by tests; an answer for an address she has
    /// typed over since is dropped.
    func checkNow(_ slug: String) async {
        do {
            let result = try await check(slug)
            guard slug == draft else { return }
            switch result {
            case .available: status = .available
            case .taken: status = .taken
            case .reserved: status = .reserved
            case .invalid: status = BookingSlug.validate(slug).map(AddressStatus.invalid) ?? .reserved
            }
        } catch {
            guard slug == draft else { return }
            // Not online yet, or the network failed: the address is valid, it just could not be checked.
            status = .unchecked
        }
    }
}
