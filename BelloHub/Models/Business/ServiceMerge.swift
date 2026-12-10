//
//  ServiceMerge.swift
//  BelloHub
//

import Foundation

/// What merging a copy of a service into the one she keeps changes (D211), one owner for both repositories: visits
/// (past and to come, so bookings too), session plans, packages, add-ons and the record template's "only for" lists
/// point at the kept one. A treatment record keeps the service it names: nothing clinical is rewritten. Each returns
/// nil when there is nothing to change.
enum ServiceMerge {
    static func appointment(_ visit: Appointment, from extra: UUID, to kept: UUID, now: Date) -> Appointment? {
        guard visit.serviceID == extra else { return nil }
        var changed = visit
        changed.serviceID = kept
        changed.updatedAt = now
        return changed
    }

    static func plan(_ plan: SessionPlan, from extra: UUID, to kept: UUID) -> SessionPlan? {
        guard plan.serviceID == extra else { return nil }
        var changed = plan
        changed.serviceID = kept
        return changed
    }

    static func package(_ package: Service, from extra: UUID, to kept: UUID) -> Service? {
        guard package.package?.serviceID == extra else { return nil }
        var changed = package
        changed.package?.serviceID = kept
        return changed
    }

    static func addOn(_ addOn: AddOn, from extra: UUID, to kept: UUID) -> AddOn? {
        guard let ids = addOn.showsWithServiceIDs, ids.contains(extra) else { return nil }
        var changed = addOn
        changed.showsWithServiceIDs = replacing(extra, with: kept, in: ids)
        return changed
    }

    static func template(_ template: RecordTemplate, from extra: UUID, to kept: UUID) -> RecordTemplate? {
        guard template.fields.contains(where: { $0.serviceIDs.contains(extra) }) else { return nil }
        var changed = template
        for index in changed.fields.indices where changed.fields[index].serviceIDs.contains(extra) {
            changed.fields[index].serviceIDs = replacing(extra, with: kept, in: changed.fields[index].serviceIDs)
        }
        return changed
    }

    /// `ids` with `extra` turned into `kept`, each once, in the order they were.
    static func replacing(_ extra: UUID, with kept: UUID, in ids: [UUID]) -> [UUID] {
        var seen = Set<UUID>()
        return ids.map { $0 == extra ? kept : $0 }.filter { seen.insert($0).inserted }
    }
}
