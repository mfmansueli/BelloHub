//
//  OnboardingFeedback.swift
//  BelloHub
//

import Foundation

/// The setup's toasts (docs/plans/toasts.md 2.2, E07 to E11): which words answer each ending, and what kind of pill
/// says them. One owner, so the view model, `RootView` (the toast that lands on Home) and the tests agree. Pure.
enum OnboardingFeedback: CaseIterable, Equatable {
    /// A profession turned off took the services she had picked for it (E07); offers Undo.
    case servicesTakenOff
    /// One of her own services was removed with one tap (E10); offers Undo.
    case serviceRemoved
    /// Undo put it back (VoiceOver only: the card is back on screen).
    case putBack
    /// The sheet's service could not be added (E09); the sheet stays open.
    case serviceNotAdded
    /// The workspace could not be saved (E11); offers Try again.
    case finishFailed
    /// The workspace is saved, but the WhatsApp number or the address did not reach Booking page (E11, the part that
    /// used to be swallowed); shown on Home, with Open.
    case bookingSetupNotSaved
    /// The Services step lists another country's suggestions than the ones she saw.
    case suggestionsUpdated
    /// The same, and the prices she had typed went with the old currency.
    case suggestionsUpdatedWithoutPrices

    /// The service keys a draft change dropped: what Undo has to put back.
    static func droppedServiceKeys(before: OnboardingDraft, after: OnboardingDraft) -> Set<String> {
        before.selectedServiceKeys.subtracting(after.selectedServiceKeys)
    }

    /// The result it stands for: the pill and the haptic (`FeedbackKind`).
    var feedback: FeedbackKind {
        switch self {
        case .servicesTakenOff, .serviceRemoved, .suggestionsUpdated, .suggestionsUpdatedWithoutPrices: .saved
        case .putBack: .undone
        case .serviceNotAdded, .finishFailed: .failed
        case .bookingSetupNotSaved: .needsAttention
        }
    }

    var text: String {
        String(interface: resource)
    }

    private var resource: LocalizedStringResource {
        switch self {
        case .servicesTakenOff:
            LocalizedStringResource("toast.onboarding.servicesTakenOff", defaultValue: "Its services removed too")
        case .serviceRemoved:
            LocalizedStringResource("toast.onboarding.serviceRemoved", defaultValue: "Service removed")
        case .putBack: LocalizedStringResource("toast.onboarding.putBack", defaultValue: "Restored")
        case .serviceNotAdded:
            LocalizedStringResource("toast.onboarding.serviceNotAdded", defaultValue: "Couldn't add the service")
        case .finishFailed:
            LocalizedStringResource("toast.onboarding.finishFailed", defaultValue: "Couldn't finish the setup")
        case .bookingSetupNotSaved:
            LocalizedStringResource(
                "toast.onboarding.bookingSetupNotSaved", defaultValue: "Couldn't save your booking page details"
            )
        case .suggestionsUpdated:
            LocalizedStringResource(
                "toast.onboarding.suggestionsUpdated",
                defaultValue: "Suggestions updated. What you added or edited stays."
            )
        case .suggestionsUpdatedWithoutPrices:
            LocalizedStringResource(
                "toast.onboarding.suggestionsUpdatedWithoutPrices",
                defaultValue: "Suggestions updated. Your services stay, without prices: the currency changed."
            )
        }
    }
}
