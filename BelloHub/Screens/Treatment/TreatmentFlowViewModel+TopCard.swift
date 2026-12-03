//
//  TreatmentFlowViewModel+TopCard.swift
//  BelloHub
//

import Foundation

/// The visit form's top card and actions (the approved prototype, VISIT-1): the service row with when and which
/// booking, the plan row, "Use as base" from the client's last visit, and the names of what is still missing to
/// finalize.
extension TreatmentFlowViewModel {
    /// The service can be picked, or made when she has none yet: a visit with no booking, on a record still open. Also
    /// when the booking took the place of one she had chosen, so she can put hers back.
    var canPickService: Bool { (appointment == nil || replacedService != nil) && !isLocked }

    /// The service she had chosen, while the booking's is there in its place.
    private var replacedName: String? {
        guard let replacedService, let booked = appointment?.serviceName, serviceName == booked else { return nil }
        return BidiIsolate.wrap(replacedService.name)
    }

    /// The service row opens its sheet when anything in it can change: the service, the booking or the day.
    var canChangeServiceRow: Bool { !isLocked }

    /// Nothing says which service this was: the row asks, and "Choose" opens the same sheet.
    var asksService: Bool {
        VisitServiceLine.asksService(
            hasBooking: appointment != nil, chosen: service?.name, saved: savedRecord?.serviceName,
            fallback: names.serviceFallback, isLocked: isLocked
        )
    }

    /// The row's title: the service, or the question.
    var serviceRowTitle: String {
        asksService ? LocalizedStringResource("visitForm.service.ask").resolved(in: locale) : serviceName
    }

    /// "Today · booked for 16:00".
    var serviceSubtitle: String {
        let bookingTime = appointment.map { BidiIsolate.wrapLeftToRight(formatters.time($0.startsAt)) }
        let locale = locale
        return VisitServiceLine.make(
            day: formatters.recentDay(performedAt, now: now()),
            time: BidiIsolate.wrapLeftToRight(formatters.time(performedAt)), bookingTime: bookingTime,
            replaced: replacedName, asksBooking: canChangeBooking && !bookingChoices.isEmpty,
            words: VisitServiceLine.Words(
                bookedFor: { time in
                    LocalizedStringResource("visitForm.when.booking", defaultValue: "booked for \(time)")
                        .resolved(in: locale)
                },
                chooseBooking: LocalizedStringResource(
                    "visitForm.when.chooseBooking", defaultValue: "choose the appointment"
                ).resolved(in: locale),
                insteadOf: { service in
                    LocalizedStringResource("visitForm.when.insteadOf", defaultValue: "instead of \(service)")
                        .resolved(in: locale)
                }
            )
        )
    }

    /// "Monthly cleansing", or "No plan".
    var planRowTitle: String {
        chosenPlan?.plan.title ?? LocalizedStringResource("visitForm.plan.none").resolved(in: locale)
    }

    /// "Session 3 of 6" for the chosen plan.
    var planRowSubtitle: String? { chosenPlan.map(sessionText) }

    /// "Session 3 of 6".
    func sessionText(_ choice: SessionPlanChoice) -> String {
        let number = session(in: choice)
        let total = choice.progress.totalSessions
        return LocalizedStringResource("visitForm.plan.session", defaultValue: "Session \(number) of \(total)")
            .resolved(in: locale)
    }

    // MARK: - Use as base

    /// The visit "Use as base" copies from: her last visit of this service, else the client's last finalized visit.
    var reuseSource: TreatmentRecord? { isLocked ? nil : lastVisit ?? latestVisit }

    /// Copies the parts she chose into the fields still empty; nothing she wrote is replaced. Photos, the result, the
    /// reaction and the day are never copied (`VisitReuse`).
    func applyReuse(_ parts: Set<VisitReuse.Part>) {
        guard let source = reuseSource else { return }
        let before = draft
        applyBase(source, parts: parts)
        // A new visit starts with no result; here she may have chosen one already, and it stays.
        draft.result = before.result
        // On a form she already started, what was copied is hers to keep: it saves like anything she typed.
        for (key, value) in draft.values where before.value(for: key) != value { startingValues[key] = nil }
        draftChanged()
    }

    // MARK: - Missing

    /// The names of the fields her template needs to finalize that are still empty, in form order.
    var missingFieldNames: [String] {
        let missing = Set(issues.compactMap { issue -> String? in
            if case .missingRequired(let key) = issue { return key }
            return nil
        })
        return fields.filter { missing.contains($0.key) }.map(\.name)
    }
}

// MARK: - Loading

extension TreatmentFlowViewModel {
    /// The visits "Use as base" can copy from: her last one of this service, and the client's last one of any.
    func rememberPastVisits(_ records: [TreatmentRecord], serviceID: UUID?) {
        let finalized = records.filter { !$0.isDraft && $0.id != recordID }
        lastVisit = LastVisitPrefill.source(
            records: finalized, serviceID: serviceID, serviceName: serviceName, excluding: recordID
        )
        latestVisit = finalized.max { ($0.performedAt ?? $0.createdAt) < ($1.performedAt ?? $1.createdAt) }
    }
}
