//
//  ClientCoverActionTests.swift
//  BelloHubTests
//

@testable import BelloHub
import Foundation
import Testing

@Suite("ClientCoverAction")
struct ClientCoverActionTests {
    private let visit = UUID()

    @Test("The order never changes; only the orange one follows the day")
    func order() {
        let book = ClientRecordNextStep(primary: .book, secondary: [.registerVisit])
        let today = ClientRecordNextStep(primary: .registerVisit, secondary: [])
        let ahead = ClientRecordNextStep(primary: .messageAbout(appointmentID: visit), secondary: [.registerVisit])

        let booked = ClientCoverAction.make(step: book, hasPhone: true)
        #expect(booked.actions == [.book, .register, .message(appointmentID: nil), .call])
        #expect(booked.main == .book)
        #expect(ClientCoverAction.make(step: today, hasPhone: true).main == .register)
        let message = ClientCoverAction.make(step: ahead, hasPhone: true)
        #expect(message.actions == [.book, .register, .message(appointmentID: visit), .call])
        #expect(message.main == .message(appointmentID: visit))
    }

    @Test("With no phone, Message and Call are not shown and Register is the orange one")
    func noPhone() {
        let ahead = ClientRecordNextStep(primary: .messageAbout(appointmentID: visit), secondary: [.registerVisit])
        let made = ClientCoverAction.make(step: ahead, hasPhone: false)
        #expect(made.actions == [.book, .register])
        #expect(made.main == .register)
    }
}
