//
//  VisitDetailViewModel+BookingLink.swift
//  BelloHub
//

import Foundation

/// "Link to a booking": a record written without its booking (a walk-in, or one started from the profile before
/// the link existed) can be tied to a booking of its own day that has no record, so "Visit with no record" clears and
/// the agenda finds it. Linking changes no clinical word, so the vault allows it once even on a locked record
/// (`TreatmentRecordSaveRule`).
extension VisitDetailViewModel {
    /// Reads the bookings this record could belong to (`BookingForVisit.candidates`); empty once it has one.
    func loadBookingCandidates() async {
        guard let record, record.appointmentID == nil, let repository = vault.repository,
              let appointments = try? await repository.appointments(for: record.clientID),
              let records = try? await repository.records(for: record.clientID) else {
            bookingCandidates = []
            return
        }
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(identifier: profile.profile?.timeZoneID ?? "") ?? .current
        bookingCandidates = BookingForVisit.candidates(
            appointments: appointments, records: records, day: record.performedAt ?? record.createdAt,
            excluding: record.id, calendar: calendar
        )
    }

    /// Ties the record to `booking`, which brings its service and its add-ons. Returns true when it was saved.
    @discardableResult
    func linkBooking(_ booking: Appointment) async -> Bool {
        guard !isWorking, let record, record.appointmentID == nil,
              let repository = vault.repository else { return false }
        isWorking = true
        defer { isWorking = false }
        do {
            try await repository.save(record.linked(to: booking, now: now()))
            actionErrorMessage = nil
            await loadAsync()
            // W52: the menu item that did it goes away; the pill says what happened.
            toasts.show(RecordToast.linked)
            return true
        } catch {
            failAction()
            return false
        }
    }
}
