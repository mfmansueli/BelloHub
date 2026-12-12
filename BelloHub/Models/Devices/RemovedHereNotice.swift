//
//  RemovedHereNotice.swift
//  BelloHub
//

/// What Welcome says once after this iPhone left her account on another device's word (D345): K21 after "It's not
/// me", or the removed notice after "Remove device".
enum RemovedHereNotice: String, Sendable, Identifiable {
    case refused
    case removed

    var id: String { rawValue }
}
