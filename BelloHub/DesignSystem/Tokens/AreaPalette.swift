//
//  AreaPalette.swift
//  BelloHub
//

import SwiftUI

/// The icon colors of the areas of the app (D158, docs/plans/area-colors.md): one family per area, so the same subject
/// has the same color on every screen. Screens never name these: they name the area (`IconTile.Area`). Orange stays for
/// what she can tap, and green, amber and red for states, so no area borrows them.
///
/// The icon reads on its wash at 3:1 or more (4.5:1 with Increase Contrast, where each icon has its own value), and the
/// wash is told apart from the card it sits on in both appearances (`AreaPaletteContrastTests`).
enum AreaPalette {
    // MARK: Agenda (blue): bookings, hours, no-shows, the booking page

    static let agendaIcon = Color(light: 0x1F4FA3, dark: 0xA9C7FF, lightIncreased: 0x163A7A, darkIncreased: 0xD0E0FF)
    static let agendaWash = Color(light: 0xE1EBFB, dark: 0x1B2C4F)
    /// The disc behind the icon on a solid tile of the area (`InsightTile`): white in light, a deeper tone in dark.
    static let agendaBadge = Color(light: 0xFFFFFF, dark: 0x13203A)

    // MARK: Clients (violet): record, health, visits, photos, tags

    static let clientsIcon = Color(light: 0x6A35A0, dark: 0xD2BBFF, lightIncreased: 0x4F247C, darkIncreased: 0xE6DAFF)
    static let clientsWash = Color(light: 0xEFE6FA, dark: 0x33245A)
    static let clientsBadge = Color(light: 0xFFFFFF, dark: 0x251A42)

    // MARK: Forms (pink): forms, answers, documents

    static let formsIcon = Color(light: 0xA1246B, dark: 0xFFB0D6, lightIncreased: 0x7C1650, darkIncreased: 0xFFD2E8)
    static let formsWash = Color(light: 0xFBE4F0, dark: 0x4A1A36)
    static let formsBadge = Color(light: 0xFFFFFF, dark: 0x361327)

    // MARK: Messages (teal): WhatsApp, reminders, check-in, quick replies

    static let messagesIcon = Color(light: 0x0B5D62, dark: 0x86D9D6, lightIncreased: 0x07454A, darkIncreased: 0xB4EBE8)
    static let messagesWash = Color(light: 0xD8F0F0, dark: 0x113C3F)
    static let messagesBadge = Color(light: 0xFFFFFF, dark: 0x0C2B2D)

    // MARK: The rest (gray): services, products, plan, account, help

    static let restIcon = Color(light: 0x4A4A48, dark: 0xD0D0CD, lightIncreased: 0x2E2E2C, darkIncreased: 0xEAEAE7)
    static let restWash = Color(light: 0xECECEA, dark: 0x2A2A2A)
    static let restBadge = Color(light: 0xFFFFFF, dark: 0x1E1E1E)
}
