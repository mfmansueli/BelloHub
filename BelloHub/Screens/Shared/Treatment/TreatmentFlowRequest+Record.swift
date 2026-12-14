//
//  TreatmentFlowRequest+Record.swift
//  BelloHub
//

import Foundation

extension TreatmentFlowRequest {
    /// The visit form on a record already saved, as it is: a draft she continues (the visit's details, and its line on
    /// History, CV-HI1), or one still open to complete. The flow never makes a second record.
    static func continuing(_ record: TreatmentRecord) -> TreatmentFlowRequest {
        TreatmentFlowRequest(
            clientID: record.clientID, appointmentID: record.appointmentID, serviceID: record.serviceID,
            recordID: record.id
        )
    }
}
