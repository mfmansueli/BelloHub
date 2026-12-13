//
//  SchedulingWarningText.swift
//  BelloHub
//

import Foundation

/// The words of each `SchedulingWarning`. Neutral wording: no "she" for the client, so the sentences need no
/// agreement in the languages that would require one. Names go through `BidiIsolate`, times through `Formatters`.
/// How much each one weighs (card or status line) is `SchedulingWarningNotices`'s (D125).
struct SchedulingWarningText {
    struct Entry: Equatable, Identifiable {
        let warning: SchedulingWarning
        let title: LocalizedStringResource
        let message: LocalizedStringResource?
        /// For the accessibility identifier: `<screen>.warning.<key>`.
        let key: String

        var id: SchedulingWarning { warning }
    }

    /// The visit this one runs into, as the overlap line names it ("Overlaps Beatriz Moura at 14:30.").
    struct Neighbour: Equatable {
        let name: String
        let startsAt: Date
    }

    let clientName: String
    let serviceName: String
    /// The visit this one clashes with, by its id; nil when it cannot be read (the line then names no one).
    let neighbour: (UUID) -> Neighbour?
    let catalog: HealthFormCatalog?
    let formatters: Formatters

    func entries(for warnings: [SchedulingWarning]) -> [Entry] {
        warnings.map(entry)
    }

    func entry(for warning: SchedulingWarning) -> Entry {
        if let entry = timeEntry(warning) { return entry }
        return clientEntry(warning)
    }

    // MARK: - The time

    private func timeEntry(_ warning: SchedulingWarning) -> Entry? {
        switch warning {
        case .inThePast:
            return entry(warning, "inThePast",
                         LocalizedStringResource("scheduling.warning.inThePast.title",
                                                 defaultValue: "This time has already passed."),
                         LocalizedStringResource("scheduling.warning.inThePast.message",
                                                 defaultValue: "You can still book it, for example a past visit."))
        case .overlap(let id):
            return entry(warning, "overlap", overlapTitle(id), nil)
        case .blocked(let label, let interval):
            return entry(warning, "blocked", blockedTitle(label, interval), nil)
        case .dayOff:
            return entry(warning, "dayOff",
                         LocalizedStringResource("scheduling.warning.dayOff.title",
                                                 defaultValue: "This day is closed."),
                         LocalizedStringResource("scheduling.warning.dayOff.message",
                                                 defaultValue: "It is one of your days off."))
        case .closedDay:
            return entry(warning, "closedDay",
                         LocalizedStringResource("scheduling.warning.closedDay.title",
                                                 defaultValue: "You do not work this day."),
                         LocalizedStringResource("scheduling.warning.closedDay.message",
                                                 defaultValue: "It is outside your weekly hours."))
        case .outsideHours(let kind):
            return outsideEntry(warning, kind)
        case .insideBreak(let label):
            return entry(warning, "break",
                         LocalizedStringResource("scheduling.warning.break.title",
                                                 defaultValue: "It runs into \(BidiIsolate.wrap(label))."),
                         LocalizedStringResource("scheduling.warning.break.message",
                                                 defaultValue: "That time is one of your breaks."))
        case .buffer(let minutes, _):
            return entry(warning, "buffer",
                         LocalizedStringResource("scheduling.warning.buffer.title",
                                                 defaultValue: "Tight with the appointment next to it."),
                         LocalizedStringResource(
                             "scheduling.warning.buffer.message",
                             defaultValue: "You like \(formatters.minutes(minutes)) between appointments."))
        default:
            return nil
        }
    }

    /// CV-NA4: "Overlaps Beatriz Moura at 14:30." The line under the time; the screen adds its ways out.
    private func overlapTitle(_ id: UUID) -> LocalizedStringResource {
        guard let other = neighbour(id) else {
            return LocalizedStringResource("scheduling.warning.overlap.titleGeneric",
                                           defaultValue: "Overlaps with another appointment.")
        }
        return LocalizedStringResource(
            "newAppointment.conflict.overlaps",
            defaultValue: "Overlaps \(BidiIsolate.wrap(other.name)) at \(formatters.time(other.startsAt))."
        )
    }

    /// CV-CX1: "Overlaps your block: Lunch, 12:00–13:00." A block she gave no name keeps the plain line.
    private func blockedTitle(_ label: String?, _ interval: DateInterval) -> LocalizedStringResource {
        let name = label?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        guard !name.isEmpty else {
            return LocalizedStringResource("scheduling.warning.blocked.title", defaultValue: "This time is blocked.")
        }
        let span = formatters.timeSpan(from: interval.start, to: interval.end)
        return LocalizedStringResource(
            "newAppointment.overlapsBlock", defaultValue: "Overlaps your block: \(BidiIsolate.wrap(name)), \(span)."
        )
    }

    /// CV-CX1 (decision 9): the time, the edge of her hours, and that she can still book it.
    private func outsideEntry(_ warning: SchedulingWarning, _ kind: SchedulingWarning.OutsideHours) -> Entry {
        switch kind {
        case .beforeOpening(let start, let opensAt):
            entry(warning, "outsideHours", LocalizedStringResource(
                "newAppointment.outsideHours.before",
                defaultValue: """
                \(formatters.time(start)) is before your hours (from \(formatters.time(opensAt))). You can still book \
                it; your page doesn't offer this time to clients.
                """
            ), nil)
        case .afterClosing(let start, let closesAt):
            entry(warning, "outsideHours", LocalizedStringResource(
                "newAppointment.outsideHours.after",
                defaultValue: """
                \(formatters.time(start)) is after your hours (until \(formatters.time(closesAt))). You can still book \
                it; your page doesn't offer this time to clients.
                """
            ), nil)
        case .betweenStretches:
            entry(warning, "outsideHours",
                  LocalizedStringResource("scheduling.warning.outside.between",
                                          defaultValue: "Falls between your working stretches."),
                  LocalizedStringResource("scheduling.warning.outside.message",
                                          defaultValue: "It is outside your working hours."))
        }
    }

    // MARK: - The client and the service

    private func clientEntry(_ warning: SchedulingWarning) -> Entry {
        let client = BidiIsolate.wrap(clientName)
        let service = BidiIsolate.wrap(serviceName)
        switch warning {
        case .missingPatchTest(let hours):
            return entry(warning, "patchTest",
                         LocalizedStringResource("scheduling.warning.patchTest.title",
                                                 defaultValue: "No patch test on record for \(client)."),
                         LocalizedStringResource(
                             "scheduling.warning.patchTest.message",
                             defaultValue: "\(service) asks for one at least \(formatters.hours(hours)) before."))
        case .patchTestReaction:
            return entry(warning, "patchTestReaction",
                         LocalizedStringResource(
                             "scheduling.warning.patchReaction.title",
                             defaultValue: "You noted a reaction on the latest patch test of \(client)."),
                         LocalizedStringResource("scheduling.warning.patchReaction.message",
                                                 defaultValue: "Your note is in Documents."))
        case .contraindicated(let matches):
            return entry(warning, "contraindication",
                         LocalizedStringResource("scheduling.warning.contraindication.title",
                                                 defaultValue: "The health form mentions something you flagged."),
                         LocalizedStringResource(
                             "scheduling.warning.contraindication.message",
                             defaultValue: "On the form: \(matchNames(matches)). Flagged for \(service)."))
        case .noHealthForm:
            return entry(warning, "noHealthForm",
                         LocalizedStringResource("scheduling.warning.noForm.title",
                                                 defaultValue: "No health form on record for \(client)."),
                         LocalizedStringResource(
                             "scheduling.warning.noForm.message",
                             defaultValue: "Nothing to compare with what you flagged for \(service)."))
        default:
            return entry(warning, "cancelsOften",
                         LocalizedStringResource("scheduling.warning.cancelsOften.title",
                                                 defaultValue: "\(client) cancels or misses appointments often."),
                         LocalizedStringResource("scheduling.warning.cancelsOften.message",
                                                 defaultValue: "A reminder the day before may help."))
        }
    }

    // MARK: - Private

    private func entry(
        _ warning: SchedulingWarning, _ key: String, _ title: LocalizedStringResource,
        _ message: LocalizedStringResource?
    ) -> Entry {
        Entry(warning: warning, title: title, message: message, key: key)
    }

    /// "Pregnancy, Allergies: Latex": the question (and choice) each matched token names, in the form's language.
    private func matchNames(_ matches: [ContraindicationReport.Match]) -> String {
        let names = matches.map { match -> String in
            guard let questionKey = match.questionKey, let question = catalog?.question(for: questionKey) else {
                return String(localized: LocalizedStringResource(
                    "scheduling.warning.contraindication.minor", defaultValue: "Under 18", locale: formatters.locale
                ))
            }
            guard let optionKey = match.optionKey, let option = question.optionName(for: optionKey) else {
                return question.name
            }
            return "\(question.name): \(option)"
        }
        return formatters.list(names)
    }
}
