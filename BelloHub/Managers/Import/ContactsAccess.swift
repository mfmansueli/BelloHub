//
//  ContactsAccess.swift
//  BelloHub
//



/// Whether the system lets the app show its contact picker on this iPhone.
enum ContactsAccess: Equatable, Sendable {
    case available
    /// A restriction (Screen Time, a device-management profile) keeps every app out of the contacts. She cannot change
    /// it inside Bello Hub, so the screen explains it and offers Settings and the spreadsheet instead.
    case restricted
}
