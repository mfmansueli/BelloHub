//
//  SwiftDataClientRecordRepository+DuplicateMerge.swift
//  BelloHub
//

import Foundation
import SwiftData

extension SwiftDataClientRecordRepository {
    func mergeService(_ extra: UUID, into kept: UUID) throws {
        guard extra != kept else { return }
        let now = clock()
        // A row that cannot be read is skipped (see `values`): it keeps the old id, which readers treat as a
        // service no longer on her list, with the name it saved.
        for visit in try values(Appointment.self, from: items(kind: .appointment)) {
            if let changed = ServiceMerge.appointment(visit, from: extra, to: kept, now: now) { try upsert(changed) }
        }
        for plan in try values(SessionPlan.self, from: items(kind: .sessionPlan)) {
            if let changed = ServiceMerge.plan(plan, from: extra, to: kept) { try upsert(changed) }
        }
        for package in try values(Service.self, from: items(kind: .service)) {
            if let changed = ServiceMerge.package(package, from: extra, to: kept) { try upsert(changed) }
        }
        for addOn in try values(AddOn.self, from: items(kind: .addOn)) {
            if let changed = ServiceMerge.addOn(addOn, from: extra, to: kept) { try upsert(changed) }
        }
        if let template = try recordTemplate(), var changed = ServiceMerge.template(template, from: extra, to: kept) {
            changed.updatedAt = now
            try upsert(changed)
        }
        try deleteEveryCopy(kind: .service, id: extra)
        // Everything and the deletion in one context save: one transaction.
        try commit()
    }

    func mergeTag(_ extra: UUID, into kept: UUID) throws -> Int {
        guard extra != kept else { return 0 }
        let now = clock()
        var changed = 0
        // Through `upsert`, not `save(_ client:)`, so the registration ledger is not touched (as a tag deletion).
        for client in try values(Client.self, from: items(kind: .client)) {
            guard let retagged = TagMerge.client(client, from: extra, to: kept, now: now) else { continue }
            try upsert(retagged)
            changed += 1
        }
        try deleteEveryCopy(kind: .tag, id: extra)
        try commit()
        return changed
    }
}
