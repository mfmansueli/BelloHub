//
//  TreatmentFlowViewModel+Closing.swift
//  BelloHub
//

import Foundation

/// Older visits saved before the visit form had everything on one screen could be left "to finish later" with their
/// photos, aftercare and next visit open (routine-a item 7). The form now holds all of that, so no closing is started
/// any more; a resumed one opens its record in the form and is marked done when she finalizes or leaves it, so it
/// leaves the follow-up queue.
extension TreatmentFlowViewModel {
    /// Reads the closing of the record being resumed, if any.
    func resumeClosingIfRequested() {
        guard let resumeID = request.resumeRecordID else { return }
        closing = closings?.closing(for: resumeID)
    }

    /// Settles every step of a resumed closing.
    func markClosingDone() {
        guard var current = closing ?? request.resumeRecordID.flatMap({ closings?.closing(for: $0) }) else { return }
        current.settled = Set(VisitClosing.Step.allCases)
        current.isDeferred = false
        closing = current
        closings?.save(current)
    }
}

// MARK: - After the visit (P8, F14, D248)

extension TreatmentFlowViewModel {
    /// Her form that asks for photos, for "Ask for follow-up photos"; nil leaves the step out.
    var photoForm: CustomForm? {
        FollowUpPhotoRules.form(in: CustomFormRules.currentVersions(of: careSource.versions))
    }

    /// The day the follow-up photos would go to "To send", `days` after the visit.
    func photosDueDay(days: Int) -> Date {
        FollowUpPhotoRules.dueDay(after: performedAt, days: days, calendar: formatters.calendar)
    }

    /// "Ask for follow-up photos": on that day the request shows in "To send" with her form's link (D248). Nothing
    /// goes to the client now.
    func planFollowUpPhotos(days: Int, in queue: SendQueueService) {
        guard let record = savedRecord, let form = photoForm else { return }
        let plan = FollowUpPhotoPlan(
            recordID: record.id, clientID: clientID, formID: form.formID, serviceName: record.serviceName,
            plannedAt: now(), dueDay: photosDueDay(days: days)
        )
        queue.planPhotos(plan)
        savedProgress.photosDue = plan.dueDay
    }

    /// What she planned for this visit before (another opening of the Saved step).
    func readPhotoPlan(in queue: SendQueueService) {
        guard let record = savedRecord else { return }
        savedProgress.photosDue = queue.photoPlan(recordID: record.id)?.dueDay
    }
}
