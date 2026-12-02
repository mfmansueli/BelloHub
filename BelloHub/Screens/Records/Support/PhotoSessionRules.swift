//
//  PhotoSessionRules.swift
//  BelloHub
//

import Foundation

/// Which visits make a treatment in sessions and which photo stands for each (D143j). Visits linked to a plan (by
/// their record or their booking) go together; the others by their service's name. A draft is not a session yet. Pure.
enum PhotoSessionRules {
    static let maxPhotos = 4

    /// Newest treatment first; only treatments with a photo in two sessions or more.
    static func series(
        visits: [VisitSummary], plans: [SessionPlan], appointments: [Appointment]
    ) -> [PhotoSessionSeries] {
        let planByAppointment = Dictionary(
            appointments.compactMap { booking in booking.sessionPlanID.map { (booking.id, $0) } },
            uniquingKeysWith: { first, _ in first }
        )
        let plansByID = Dictionary(plans.map { ($0.id, $0) }, uniquingKeysWith: { first, _ in first })
        let recorded = visits.filter { !$0.record.isDraft }
        let groups = Dictionary(grouping: recorded) { visit -> String in
            key(of: visit, plansByID: plansByID, planByAppointment: planByAppointment)
        }
        return groups
            .filter { !$0.key.isEmpty }
            .compactMap { _, members in
                make(members, plan: plan(of: members.first, in: plansByID, planByAppointment: planByAppointment))
            }
            .sorted { ($0.photos.last?.takenAt ?? .distantPast) > ($1.photos.last?.takenAt ?? .distantPast) }
    }

    /// Whether the sessions row already shows every photo of this visit: its own card would only repeat them.
    static func covers(_ group: PhotoGroup, in series: [PhotoSessionSeries]) -> Bool {
        guard group.visit != nil, !group.photos.isEmpty else { return false }
        let shown = Set(series.flatMap(\.photos).map(\.id))
        return group.photos.allSatisfy { shown.contains($0.id) }
    }

    /// The sessions shown when there are more than four: the first, the last and the ones evenly between.
    static func picked(_ count: Int, of total: Int) -> [Int] {
        guard total > count, count > 1 else { return Array(0..<total) }
        return (0..<count).map { Int((Double($0 * (total - 1)) / Double(count - 1)).rounded()) }
    }

    /// Two visits with the same key are of the same service, however she typed its name.
    static func serviceKey(_ record: TreatmentRecord) -> String {
        record.serviceName
            .trimmingCharacters(in: .whitespacesAndNewlines)
            .folding(options: [.caseInsensitive, .diacriticInsensitive], locale: Locale(identifier: "en_US_POSIX"))
    }

    // MARK: - Private

    private static func make(_ members: [VisitSummary], plan: SessionPlan?) -> PhotoSessionSeries? {
        let ordered = members.sorted { ($0.visitDate.date, $0.id.uuidString) < ($1.visitDate.date, $1.id.uuidString) }
        let withPhotos = ordered.filter { !$0.photos.isEmpty }
        guard withPhotos.count > 1, let newest = withPhotos.last else { return nil }
        let indices = picked(maxPhotos, of: withPhotos.count)
        let chosen = indices.compactMap { index in
            photo(of: withPhotos[index], isFirst: index == 0, isLast: index == withPhotos.count - 1)
                .map { (photo: $0, visitID: withPhotos[index].id) }
        }
        // Numbered among every recorded session, also the ones with no photo.
        let numberByVisit = Dictionary(
            ordered.enumerated().map { ($0.element.id, $0.offset + 1) }, uniquingKeysWith: { first, _ in first }
        )
        let numbers = Dictionary(
            chosen.compactMap { entry in numberByVisit[entry.visitID].map { (entry.photo.id, $0) } },
            uniquingKeysWith: { first, _ in first }
        )
        let planTitle = plan?.title ?? ""
        return PhotoSessionSeries(
            clientID: newest.record.clientID, title: planTitle.isEmpty ? newest.record.serviceName : planTitle,
            procedure: newest.record.serviceName, sessionCount: ordered.count, newestVisitID: newest.id,
            photos: chosen.map(\.photo), sessionNumbers: numbers
        )
    }

    /// The first session shows where she started, the last what it became, the ones between how it was going. The
    /// latest of the kind wins, as in a pair.
    private static func photo(of visit: VisitSummary, isFirst: Bool, isLast: Bool) -> Photo? {
        let order: [PhotoKind] = if isFirst {
            [.before, .progress, .after]
        } else if isLast {
            [.after, .progress, .before]
        } else {
            [.progress, .after, .before]
        }
        for kind in order {
            if let found = visit.photos.last(where: { $0.kind == kind }) { return found }
        }
        return nil
    }

    private static func plan(
        of visit: VisitSummary?, in plansByID: [UUID: SessionPlan], planByAppointment: [UUID: UUID]
    ) -> SessionPlan? {
        guard let record = visit?.record else { return nil }
        let id = record.sessionPlanID ?? record.appointmentID.flatMap { planByAppointment[$0] }
        return id.flatMap { plansByID[$0] }
    }

    private static func key(
        of visit: VisitSummary, plansByID: [UUID: SessionPlan], planByAppointment: [UUID: UUID]
    ) -> String {
        if let plan = plan(of: visit, in: plansByID, planByAppointment: planByAppointment) {
            return plan.id.uuidString
        }
        return serviceKey(visit.record)
    }
}
