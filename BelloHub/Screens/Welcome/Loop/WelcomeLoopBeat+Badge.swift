//
//  WelcomeLoopBeat+Badge.swift
//  BelloHub
//

import SwiftUI

extension WelcomeLoopBeat {
    /// The caption's icon, in the color of the area the beat shows (D158); the last beat has the Bello Hub mark instead
    /// (nil).
    var icon: Icon? {
        switch self {
        case .booking: .link
        case .form: .clipboard
        case .consent: .signature
        case .photos: .photoStack
        case .followUp: .chat
        case .record: nil
        }
    }

    var area: IconTile.Area? {
        switch self {
        case .booking: .agenda
        case .form, .consent: .forms
        case .photos: .clients
        case .followUp: .messages
        case .record: nil
        }
    }
}
