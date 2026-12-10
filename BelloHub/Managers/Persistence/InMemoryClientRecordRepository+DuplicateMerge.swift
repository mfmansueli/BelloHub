//
//  InMemoryClientRecordRepository+DuplicateMerge.swift
//  BelloHub
//

#if DEBUG
import Foundation

extension InMemoryClientRecordRepository {
    func mergeService(_ extra: UUID, into kept: UUID) {
        guard extra != kept else { return }
        let now = Date()
        for visit in appointmentsByID.values {
            if let changed = ServiceMerge.appointment(visit, from: extra, to: kept, now: now) {
                appointmentsByID[changed.id] = changed
            }
        }
        for plan in plansByID.values {
            if let changed = ServiceMerge.plan(plan, from: extra, to: kept) { plansByID[changed.id] = changed }
        }
        for package in servicesByID.values {
            if let changed = ServiceMerge.package(package, from: extra, to: kept) { servicesByID[changed.id] = changed }
        }
        for addOn in addOnsByID.values {
            if let changed = ServiceMerge.addOn(addOn, from: extra, to: kept) { addOnsByID[changed.id] = changed }
        }
        if let template = storedTemplate, let changed = ServiceMerge.template(template, from: extra, to: kept) {
            storedTemplate = changed
        }
        servicesByID[extra] = nil
        changes.notify()
    }

    func mergeTag(_ extra: UUID, into kept: UUID) -> Int {
        guard extra != kept else { return 0 }
        let retagged = clientsByID.values.compactMap { TagMerge.client($0, from: extra, to: kept, now: Date()) }
        retagged.forEach { clientsByID[$0.id] = $0 }
        tagsByID[extra] = nil
        changes.notify()
        return retagged.count
    }
}
#endif
