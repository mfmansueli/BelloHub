//
//  QuickReplyValues.swift
//  BelloHub
//

import Foundation

/// What fills the words of a quick reply for one client. A value that is nil leaves its word in the message as written,
/// so she sees the gap when she reads the message before sending it (she always does, D14).
struct QuickReplyValues: Equatable, Sendable {
    var name: String?
    var service: String?
    /// The start of the visit: `{date}` and `{time}` both come from it, in the business time zone.
    var startsAt: Date?
    /// The full address of the link the message carries (`ClientLinkText.text`): her client's own link to change or
    /// cancel (`https://bellohub.app/m/…`) or her booking page (`https://bellohub.app/maria`). Never the short form.
    var link: String?
    /// `BusinessLocationFormat.messageBlock`: a few lines ending with a map link; nil or empty when she has no address,
    /// and then `{address}` disappears instead of staying as written.
    var address: String?
    /// `ProfessionalProfile.publicName`: the business name, or hers, for the farewell sign-off. Every message and every
    /// preview fills it; nil or empty and `{business}` disappears with its line instead of staying as written.
    var business: String?
    /// The service's standard aftercare text; nil or empty and `{aftercare}` disappears with its line.
    var aftercare: String?
    /// `{date}` said relative to the day the message goes ("today", "tomorrow, Friday"), written at send time by the
    /// send queue so it is always right; nil writes the visit's own date.
    var dateText: String?

    init(
        name: String? = nil, service: String? = nil, startsAt: Date? = nil, link: String? = nil,
        address: String? = nil, business: String? = nil, aftercare: String? = nil,
        dateText: String? = nil
    ) {
        self.name = name
        self.service = service
        self.startsAt = startsAt
        self.link = link
        self.address = address
        self.business = business
        self.aftercare = aftercare
        self.dateText = dateText
    }
}
