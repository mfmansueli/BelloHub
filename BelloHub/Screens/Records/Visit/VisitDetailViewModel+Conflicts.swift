//
//  VisitDetailViewModel+Conflicts.swift
//  BelloHub
//

import Foundation

/// "Changed on two devices" (D209): a version of this visit her other device saved, which a save here replaced. She
/// keeps one of the two; the rule of what differs and how the other version is taken is `RecordConflictRules`.
extension VisitDetailViewModel {
    /// The version waiting for her choice, oldest first.
    var conflict: RecordConflict? { conflicts.first }

    /// What the other version says differently. Empty: the two say the same, and the card is not shown.
    var conflictDifferences: [RecordConflictRules.Difference] {
        guard let record, let conflict else { return [] }
        return RecordConflictRules.differences(mine: record, other: conflict.other)
    }

    /// The other version can take this one's place only while the visit is edited directly; after the lock she adds
    /// a correction, like any change (D9).
    var canUseOtherVersion: Bool {
        guard let record else { return false }
        return RecordEditRules.path(for: record, now: now()) == .editDirectly
    }

    func keepThisVersion() {
        Task { await keepThisVersionAsync() }
    }

    func keepThisVersionAsync() async {
        guard !isWorking, let conflict, let repository = vault.repository else { return }
        isWorking = true
        defer { isWorking = false }
        do {
            try await repository.deleteRecordConflict(id: conflict.id)
            await loadAsync()
        } catch {
            failAction()
        }
    }

    func useOtherVersion() {
        Task { await useOtherVersionAsync() }
    }

    func useOtherVersionAsync() async {
        guard !isWorking, canUseOtherVersion, let conflict, let record, let repository = vault.repository else {
            return
        }
        isWorking = true
        defer { isWorking = false }
        do {
            try await repository.save(RecordConflictRules.takingOther(conflict.other, in: record))
            try await repository.deleteRecordConflict(id: conflict.id)
            await loadAsync()
        } catch {
            failAction()
        }
    }
}
