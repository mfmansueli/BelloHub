//
//  AddressRequestReply.swift
//  BelloHub
//

import Foundation

/// D116: "Ask for the address", the ready message the visit's message sheet offers first for a home visit whose
/// address has not arrived (D236: the client types it on the booking page and it comes sealed; a send that never got
/// through, or a visit she made herself, leaves her to ask). It is not one of her stored quick replies: it appears only
/// for a home visit that is still ahead, in her business language, and cannot be edited or deleted from the list
/// (`builtInKey` is set).
enum AddressRequestReply {
    /// What the message log keeps (the kind, never the text) and what marks the reply as not hers to edit.
    static let key = "askAddress"

    /// A fixed id, outside the built-in replies' range, so the sheet keeps the choice across reloads.
    static let id = UUID(uuidString: "B3110000-0000-4000-8000-000000000301") ?? UUID()

    /// The reply for this visit, or nil when it is not a home visit, its address is here, or it is no longer ahead.
    static func reply(for appointment: Appointment, in localization: AppLocalization, now: Date) -> QuickReply? {
        guard appointment.isHomeVisit, appointment.visitAddress == nil, appointment.status.holdsTime,
              appointment.endsAt > now
        else { return nil }
        return QuickReply(
            id: id, builtInKey: key, title: resolve(title, in: localization), text: resolve(text, in: localization),
            position: -1, updatedAt: now
        )
    }

    // MARK: - Catalog keys

    private static let title = LocalizedStringResource(
        "messageClient.askAddress.title", defaultValue: "Ask for the address"
    )

    private static let text = LocalizedStringResource(
        "appointment.message.askAddress.text",
        defaultValue: "Hi {name}! For your {service} on {date} at {time}, could you send me your address?"
    )

    private static func resolve(_ resource: LocalizedStringResource, in localization: AppLocalization) -> String {
        var localized = resource
        localized.locale = localization.locale
        return String(localized: localized)
    }
}
