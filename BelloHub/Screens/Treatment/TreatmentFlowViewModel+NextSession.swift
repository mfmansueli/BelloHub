//
//  TreatmentFlowViewModel+NextSession.swift
//  BelloHub
//

import Foundation

/// The next visit: a suggested interval and date on the form (written into the record as a note), and "Book return"
/// in the confirmation, which opens the new-appointment sheet. Nothing here sends anything to the client.
extension TreatmentFlowViewModel {
    var weekChoices: [Int] { NextSessionRules.choices(including: NextSessionRules.suggestedWeeks(
        serviceFollowUpWeeks: service?.followUpWeeks
    )) }

    /// The interval the service asks for, or the general default when it has none.
    var defaultWeeks: Int { NextSessionRules.suggestedWeeks(serviceFollowUpWeeks: service?.followUpWeeks) }

    var hasServiceDefault: Bool { (service?.followUpWeeks ?? 0) > 0 }

    /// "Book return" books the same service as this visit; New appointment falls back when it is gone.
    var returnVisitPrefill: NewAppointmentPrefill {
        NewAppointmentPrefill(serviceID: service?.id ?? appointment?.serviceID ?? savedRecord?.serviceID)
    }

    func suggestedDate(calendar: Calendar) -> Date {
        NextSessionRules.date(afterVisit: visitDate, weeks: nextWeeks, now: now(), calendar: calendar)
    }

    /// Sets the interval of the next visit ("4 wk"), written into the record as its next-session note.
    func setNextWeeks(_ weeks: Int) {
        nextWeeks = weeks
        extras.saidNoReturn = false
        extras.returnDay = nil
        set(formatters.weeks(weeks), for: TreatmentFormField.nextSessionKey)
    }

    /// A day she picked for the return, written as she reads it.
    func setNextDay(_ day: Date) {
        extras.saidNoReturn = false
        extras.returnDay = day
        set(formatters.dayMonth(day), for: TreatmentFormField.nextSessionKey)
    }

    /// The next-session note on the form, if she set one.
    var nextSessionNote: String {
        draft.value(for: TreatmentFormField.nextSessionKey)
    }

    /// The weeks of the chip she chose, stored as a number for the return reminders. Nil when the note is empty or
    /// in her own words (dictated, typed), so the queue never reads a number she did not pick.
    var chosenReturnWeeks: Int? {
        let note = nextSessionNote
        guard !note.isEmpty else { return nil }
        if note == formatters.weeks(nextWeeks) { return nextWeeks }
        return weekChoices.first { formatters.weeks($0) == note }
    }
}
