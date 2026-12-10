//
//  InMemoryClientRecordRepository+Wipe.swift
//  BelloHub
//

#if DEBUG
import Foundation

extension InMemoryClientRecordRepository {
    /// Empties every table, the ledger and the singletons. Nothing syncs, so the scope changes nothing here.
    func wipeEverything(_ scope: VaultWipeScope) {
        clientsByID = [:]
        appointmentsByID = [:]
        servicesByID = [:]
        addOnsByID = [:]
        productsByID = [:]
        optionsByID = [:]
        credentialsByID = [:]
        recordsByID = [:]
        correctionsByID = [:]
        recordConflictsByID = [:]
        sharedEntriesByID = [:]
        incidentsByID = [:]
        checkinsByID = [:]
        photosByID = [:]
        photoDataByID = [:]
        avatarPhotosByOwner = [:]
        avatarDataByOwner = [:]
        avatarOriginalsByOwner = [:]
        healthFormsByID = [:]
        consentsByID = [:]
        plansByID = [:]
        ledger = [:]
        storedProfile = nil
        tagsByID = [:]
        storedTemplate = nil
        healthFormTemplatesByVersion = [:]
        patchTestsByID = [:]
        customFormsByID = [:]
        customFormDraftsByID = [:]
        bookingSetupMemory = BookingSetupMemory()
        formLinkMemory = FormLinkMemory()
        changes.notify()
    }
}
#endif
