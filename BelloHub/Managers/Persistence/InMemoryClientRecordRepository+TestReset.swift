//
//  InMemoryClientRecordRepository+TestReset.swift
//  BelloHub
//

import Foundation

#if DEBUG
extension InMemoryClientRecordRepository {
    /// Test builds only: Plan's reset of the free registrations (`ClientRepository.clearRegistrationLedger`).
    func clearRegistrationLedger() {
        ledger.removeAll()
        changes.notify()
    }
}
#endif
