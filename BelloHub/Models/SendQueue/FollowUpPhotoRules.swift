//
//  FollowUpPhotoRules.swift
//  BelloHub
//

import Foundation

/// Follow-up photos after a visit (forms plan P8, canvas F14, D248), with no IO: which of her forms asks for them,
/// the days she may choose, and the day the request goes to "To send".
enum FollowUpPhotoRules {
    /// "In 3 days" to "In 30 days": a link lasts 30 days, so later than that it would be sent another way.
    static let dayOptions = [3, 7, 14, 30]
    static let defaultDays = 7

    /// Her form for follow-up photos: of her current forms (not consents, not archived) with a photo request, one that
    /// asks only for photos first, then the one she changed last. Nil when none asks for photos: the step is not
    /// offered.
    static func form(in forms: [CustomForm]) -> CustomForm? {
        let asking = forms.filter { form in
            form.kind != .consent && !form.isArchived && form.questions.contains { $0.kind == .photoRequest }
        }
        return asking.max { left, right in
            (onlyPhotos(left), left.updatedAt) < (onlyPhotos(right), right.updatedAt)
        }
    }

    /// The start of the day `days` after the visit, in her calendar.
    static func dueDay(after visit: Date, days: Int, calendar: Calendar) -> Date {
        let day = calendar.startOfDay(for: visit)
        return calendar.date(byAdding: .day, value: days, to: day) ?? day
    }

    private static func onlyPhotos(_ form: CustomForm) -> Int {
        form.questions.allSatisfy { $0.kind == .photoRequest || $0.kind == .section } ? 1 : 0
    }
}
