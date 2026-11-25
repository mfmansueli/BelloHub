//
//  ManualBookingRegistrationRule.swift
//  BelloHub
//

import Foundation

/// Whether a visit she adds by hand goes to the booking site (where the client gets her own link to change or cancel
/// it). Only when her booking page is online and the client has a phone: the server keeps no booking without a page
/// and needs the phone to recognize the client. Otherwise the visit simply stays on the iPhone, with no warning and no
/// retry (D-E, 2026-11-25), because using Bello Hub as an agenda only is a normal way to use it.
enum ManualBookingRegistrationRule {
    static func applies(pageIsLive: Bool, clientPhone: String?) -> Bool {
        guard pageIsLive, let clientPhone else { return false }
        return !clientPhone.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }
}
