//
//  BookingSettingsToast.swift
//  BelloHub
//

import Foundation

/// The words of the booking settings toasts and announcements (docs/plans/toasts.md S16-S26): the booking page itself,
/// Where you work, WhatsApp for clients and Share your link. Most of these screens show the result in place (a label
/// that says Saved, a switch, a card), so most of these words are said to VoiceOver only; the pause sheet closes, so
/// its toast is drawn. The words two settings screens share live in `SettingsToastText`.
enum BookingSettingsToast: CaseIterable {
    /// Go online or a retried publish went through: the link works.
    case pageOnline
    /// Take page offline went through.
    case pageOffline
    /// The switch or the button opened bookings again after a pause.
    case bookingsOpen
    /// The pause sheet closed with the page paused; Undo opens bookings again.
    case bookingsPaused
    case workplaceSaved
    case workplaceRemoved
    case whatsAppSaved
    case whatsAppHidden
    /// The number could not be checked or saved (the phone rules could not be read).
    case whatsAppNotSaved
    case addressSaved

    var message: String {
        String(interface: resource)
    }

    private var resource: LocalizedStringResource {
        switch self {
        case .pageOnline:
            LocalizedStringResource("toast.bookingSettings.pageOnline", defaultValue: "Your booking page is online")
        case .pageOffline:
            LocalizedStringResource("toast.bookingSettings.pageOffline", defaultValue: "Your booking page is offline")
        case .bookingsOpen:
            LocalizedStringResource("toast.bookingSettings.bookingsOpen", defaultValue: "Bookings open again")
        case .bookingsPaused:
            LocalizedStringResource("toast.bookingSettings.bookingsPaused", defaultValue: "Bookings paused")
        case .workplaceSaved: LocalizedStringResource("toast.workplace.saved", defaultValue: "Address saved")
        case .workplaceRemoved: LocalizedStringResource("toast.workplace.removed", defaultValue: "Address removed")
        case .whatsAppSaved: LocalizedStringResource("toast.clientWhatsApp.saved", defaultValue: "Number saved")
        case .whatsAppHidden:
            LocalizedStringResource("toast.clientWhatsApp.hidden", defaultValue: "Number hidden from your page")
        case .whatsAppNotSaved:
            LocalizedStringResource("toast.clientWhatsApp.notSaved", defaultValue: "Couldn't save the number")
        case .addressSaved: LocalizedStringResource("toast.shareLink.addressSaved", defaultValue: "Address saved")
        }
    }
}
