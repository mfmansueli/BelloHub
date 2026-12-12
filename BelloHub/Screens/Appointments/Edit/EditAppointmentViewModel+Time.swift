//
//  EditAppointmentViewModel+Time.swift
//  BelloHub
//

import Foundation

/// Date and time on Edit appointment (CV-NA8, D338): Reschedule's free days, times and lines in this sheet.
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
}
