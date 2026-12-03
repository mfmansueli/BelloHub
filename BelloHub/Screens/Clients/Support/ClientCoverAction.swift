//
//  ClientCoverAction.swift
//  BelloHub
//

import Foundation

/// The round actions of a client's record, always in this order (C4). Pure.
enum ClientCoverAction: Equatable, Sendable {
    case book
    case register
    /// About the visit ahead when there is one, else a greeting.
    case message(appointmentID: UUID?)
    case call

    /// Message and Call need her number. The orange one is the day's next step (`ClientRecordNextStep`); when that is a
    /// message she cannot get, Register takes its place, so there is always one.
    static func make(
        step: ClientRecordNextStep, hasPhone: Bool
    ) -> (actions: [ClientCoverAction], main: ClientCoverAction) {
        var about: UUID?
        if case .messageAbout(let id) = step.primary { about = id }
        let message = ClientCoverAction.message(appointmentID: about)
        let actions = [.book, .register] + (hasPhone ? [message, .call] : [])
        let main: ClientCoverAction = switch step.primary {
        case .book: .book
        case .registerVisit: .register
        case .messageAbout: hasPhone ? message : .register
        }
        return (actions, main)
    }
}
