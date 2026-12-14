//
//  TreatmentFlowRequestContinuingTests.swift
//  BelloHubTests
//

import Foundation
import Testing
@testable import BelloHub

@Suite("TreatmentFlowRequest.continuing")
struct TreatmentFlowRequestContinuingTests {
    private func makeRecord(appointmentID: UUID? = UUID(), serviceID: UUID? = UUID()) -> TreatmentRecord {
        TreatmentRecord(clientID: UUID(), appointmentID: appointmentID, serviceID: serviceID,
                        serviceName: "Brow design", createdAt: TestClock.now, status: .draft)
    }

    @Test func aDraftOpensItselfWithItsClientBookingAndService() {
        let record = makeRecord()
        let request = TreatmentFlowRequest.continuing(record)
        #expect(request.recordID == record.id)
        #expect(request.clientID == record.clientID)
        #expect(request.appointmentID == record.appointmentID)
        #expect(request.serviceID == record.serviceID)
        #expect(request.base == nil)
        #expect(request.resumeRecordID == nil)
    }

    @Test func aDraftWithNoBookingOpensWithNone() {
        let record = makeRecord(appointmentID: nil, serviceID: nil)
        let request = TreatmentFlowRequest.continuing(record)
        #expect(request.appointmentID == nil)
        #expect(request.serviceID == nil)
        #expect(request.recordID == record.id)
    }
}
