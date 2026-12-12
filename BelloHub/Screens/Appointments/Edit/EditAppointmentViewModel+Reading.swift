//
//  EditAppointmentViewModel+Reading.swift
//  BelloHub
//

import Foundation

/// What Edit appointment reads from its state: Date and time (CV-NA8, D338: Reschedule's free days, times and lines in
/// this sheet), what can change, and the choices' summaries.
extension EditAppointmentViewModel {
    /// A day and time other than the visit's own is chosen.
    var changesTime: Bool { time?.changesTime ?? false }

    /// The chosen time can be moved to (a visit that holds its time, nothing being moved already).
    var canMove: Bool { time?.canConfirm ?? false }

    /// The free times fit the visit's length as edited: a longer service needs a longer gap.
    func syncTimeLength() {
        time?.lengthMinutes = preview?.totalMinutes
    }

    /// Reads the days and times, then chooses the visit's own. A failure stays in the time part (its own Try again);
    /// the rest of the visit can still be edited.
    func loadTime() async {
        guard let time else { return }
        await time.loadAsync()
        time.keepCurrentTime()
        syncTimeLength()
    }

    // MARK: - What can change

    var canChangeService: Bool { appointment.map(AppointmentEditRules.canChangeService) ?? false }

    var canChangeExtras: Bool { appointment.map(AppointmentEditRules.canChangeExtras) ?? false }

    var canAddGuest: Bool { canChangeExtras && guestNames.count < NewAppointmentViewModel.maximumGuests }

    /// The visit's own service is not among the active ones: the picker offers it by its name, as "keep it".
    var keepsUnlistedService: Bool {
        guard let appointment else { return false }
        return !services.contains { $0.id == appointment.serviceID }
    }

    /// D278: the note still reads as the client wrote it on the page (no "Only you see it.").
    var noteIsByClient: Bool {
        guard let appointment, appointment.isNoteByClient else { return false }
        return AppointmentEditRules.storedNote(note) == appointment.privateNote
    }

    var chosenService: Service? { services.first { $0.id == serviceID } }

    /// The add-ons she can tick: hers that show with the chosen service ("Shows with", D190; every one while the visit
    /// keeps a service no longer on her list), then the ones the visit was booked with that are not among them, kept
    /// as they were booked. The same rule as New appointment (`AddOnShowsWith`).
    var availableAddOns: [AppointmentAddOn] {
        let shown = AddOnShowsWith.offered(offeredAddOns, with: chosenService)
            .map { AppointmentAddOn(addOnID: $0.id, name: $0.name, minutes: $0.minutes) }
        let shownIDs = Set(shown.map(\.addOnID))
        return shown + (appointment?.addOns ?? []).filter { !shownIDs.contains($0.addOnID) }
    }

    /// The ones of `availableAddOns` that are on her list, so their rows offer Edit and Delete (PICK-2); the others are
    /// the visit's own, kept as they were booked.
    var offeredAddOnIDs: Set<UUID> { Set(offeredAddOns.map(\.id)) }

    /// Whether the chosen service still needs its options (a service with options asks for them, D183).
    var needsOptions: Bool { chosenService.map { !ServiceOptionRules.isValidChoice(optionIDs, for: $0) } ?? false }

    /// The service row's value: "Laser hair removal: Underarm + Upper lip".
    var serviceSummary: String? {
        chosenService.map { ServiceChooserRules.summary(of: $0, options: optionIDs) }
    }

    /// The session this visit is in `choice`: its own place when it already counts there, else the next one.
    func session(in choice: SessionPlanChoice) -> Int {
        choice.progress.sessionNumber(ofAppointment: appointmentID) ?? choice.nextSession
    }
}
