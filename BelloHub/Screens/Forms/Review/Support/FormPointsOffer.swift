//
//  FormPointsOffer.swift
//  BelloHub
//

/// Whether an answer to a form that adds up no points offers to set them up. The answer keeps the version it was given
/// on, so the points can only count from the next sends. No IO.
enum FormPointsOffer {
    /// The form to set up, as it is now; nil when there is nothing to offer: the answer's version adds up points or
    /// asks nothing that could, or the form today is gone, archived, already adds them up, or asks nothing that could.
    static func form(answered: CustomForm, current: CustomForm?, access: FormsAccess) -> CustomForm? {
        guard access.canEdit, canStart(answered), let current, !current.isArchived, canStart(current) else {
            return nil
        }
        return current
    }

    private static func canStart(_ form: CustomForm) -> Bool {
        !form.scoresPoints && form.questions.contains(where: \.kind.canScore)
    }
}
