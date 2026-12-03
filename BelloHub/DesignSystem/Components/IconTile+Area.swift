//
//  IconTile+Area.swift
//  BelloHub
//

import SwiftUI

extension IconTile {
    /// The area of the app a subject belongs to (D158). A screen says the area and never a color, so one subject has
    /// one color everywhere; the symbol and the words still say what it is. A state (missing, overdue, refused) goes in
    /// the row's chip, never in this color.
    enum Area: String, CaseIterable, Sendable {
        /// Bookings, requests, reschedule, waitlist, hours, no-shows, the booking page with its link and QR.
        case agenda
        /// The record: health and consents, visits, photos, tags, saved options, record fields, import, merge, export.
        case clients
        /// Forms, answers, the health form, documents.
        case forms
        /// WhatsApp, reminders, check-in, quick replies.
        case messages
        /// Services, products, credentials, plan, account, preferences, privacy, help.
        case rest

        var icon: Color {
            switch self {
            case .agenda: AreaPalette.agendaIcon
            case .clients: AreaPalette.clientsIcon
            case .forms: AreaPalette.formsIcon
            case .messages: AreaPalette.messagesIcon
            case .rest: AreaPalette.restIcon
            }
        }

        var wash: Color {
            switch self {
            case .agenda: AreaPalette.agendaWash
            case .clients: AreaPalette.clientsWash
            case .forms: AreaPalette.formsWash
            case .messages: AreaPalette.messagesWash
            case .rest: AreaPalette.restWash
            }
        }

        var badge: Color {
            switch self {
            case .agenda: AreaPalette.agendaBadge
            case .clients: AreaPalette.clientsBadge
            case .forms: AreaPalette.formsBadge
            case .messages: AreaPalette.messagesBadge
            case .rest: AreaPalette.restBadge
            }
        }
    }
}
