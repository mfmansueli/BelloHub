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

    /// The error paths of a client's writes: every save throws while `fails` is true.
    func setFailsClientWrites(_ fails: Bool) {
        failsClientWrites = fails
    }
}
#endif
