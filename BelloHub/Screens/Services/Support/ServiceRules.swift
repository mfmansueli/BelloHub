//
//  ServiceRules.swift
//  BelloHub
//

import Foundation

/// The rules of the service list and form that have no UI: which names and prices are accepted, how a draft becomes a
/// `Service`, which choices each control offers and how the list is numbered. One owner for each rule (CLAUDE.md
/// section 2); the View and the ViewModel only ask.
enum ServiceRules {
    /// The visits still to come per service: booked or confirmed, not started yet (SET-14). A visit with no service id
    /// (an old one) counts for none.
    static func upcomingVisits(in appointments: [Appointment], now: Date) -> [UUID: Int] {
        appointments.filter { $0.status.holdsTime && $0.startsAt >= now }
            .reduce(into: [:]) { counts, visit in
                if let id = visit.serviceID { counts[id, default: 0] += 1 }
            }
    }

    /// How many people on her waitlist asked for each service (SET-14), waiting or offered a time; the server names a
    /// service by its lowercased id, read here whatever its case. People who booked are no longer waiting.
    static func waitingPeople(in waitlist: [WaitlistRequest]) -> [UUID: Int] {
        waitlist.filter { $0.status != .booked }
            .reduce(into: [:]) { counts, entry in
                if let id = entry.serviceId.flatMap(UUID.init(uuidString:)) { counts[id, default: 0] += 1 }
            }
    }

    /// How long before the first visit a patch test can be asked for, in hours.
    static let patchTestHourOptions = [24, 48, 72]

    // MARK: - Checking

    /// Whether `raw` can be the name of a service. Names are unique ignoring case and accents; `id` is the service
    /// being edited, whose own name does not count as taken.
    /// A package takes its service's name, so packages do not count here (D184).
    static func nameCheck(_ raw: String, among services: [Service], editing id: UUID? = nil) -> CatalogNameCheck {
        CatalogNameRules.check(raw, among: services.filter { $0.id != id && !$0.isPackage }.map(\.name))
    }

    /// Everything wrong with the draft, in the order the form shows it. Empty means it can be saved.
    static func issues(
        in draft: ServiceDraft, among services: [Service], editing id: UUID? = nil, locale: Locale
    ) -> [ServiceFormIssue] {
        var found: [ServiceFormIssue] = []
        switch nameCheck(draft.name, among: services, editing: id) {
        case .accepted: break
        case .empty: found.append(.nameEmpty)
        case .tooLong: found.append(.nameTooLong)
        case .duplicate: found.append(.nameTaken)
        }
        // With options the price field is hidden (D183): each option has its own.
        if draft.options.isEmpty, PriceInput(draft.priceText, locale: locale).isInvalid { found.append(.priceInvalid) }
        if let timing = timing(for: draft), !timing.processingFits(visibleMinutes: draft.minutes) {
            found.append(.processingDoesNotFit)
        }
        return found
    }

    // MARK: - Building

    /// The service the draft describes, or nil when it has an issue. `existing` is the service being edited: it keeps
    /// its id and its place in the list; a new one goes after the last.
    static func build(
        _ draft: ServiceDraft, among services: [Service], editing existing: Service? = nil, locale: Locale,
        makeID: () -> UUID = UUID.init
    ) -> Service? {
        guard issues(in: draft, among: services, editing: existing?.id, locale: locale).isEmpty,
              let name = nameCheck(draft.name, among: services, editing: existing?.id).acceptedName else { return nil }
        let aftercare = draft.aftercareText.trimmingCharacters(in: .whitespacesAndNewlines)
        let options = PositionRules.renumbered(draft.options)
        return Service(
            id: existing?.id ?? makeID(),
            name: name,
            category: OnboardingRules.cleaned(draft.category),
            // With options her length and price are the options' (D183); the service keeps the shortest and the
            // lowest, so anything that reads only these fields still reads sense.
            durationMinutes: options.map(\.minutes).min() ?? draft.minutes,
            priceAmount: options.isEmpty ? PriceInput(draft.priceText, locale: locale).amount
                : options.compactMap(\.priceAmount).min(),
            priceDisplay: draft.priceDisplay,
            followUpWeeks: draft.followUpWeeks,
            remindBeforeAfterPhotos: draft.remindsPhotos,
            aftercareTemplate: draft.sharesAftercare ? aftercare : nil,
            suggestedConsentID: draft.suggestedConsentID,
            isActive: draft.isActive,
            position: existing?.position ?? PositionRules.next(after: services),
            contraindications: unique(draft.contraindications),
            requiresPatchTest: draft.requiresPatchTest,
            patchTestHoursBefore: draft.patchTestHoursBefore,
            timing: timing(for: draft),
            options: options.isEmpty ? nil : options,
            optionChoice: options.isEmpty ? nil : draft.optionChoice
        )
    }

    /// The draft after its options changed: the length the form keeps for the time around the visit becomes the
    /// shortest option (D183), and processing moves to fit it.
    static func fittingOptions(_ draft: ServiceDraft) -> ServiceDraft {
        guard let shortest = draft.options.map(\.minutes).min() else { return draft }
        var fitted = draft
        fitted.minutes = shortest
        return fittingProcessing(fitted)
    }

    // MARK: - Time around the visit (D56)

    /// The processing lengths the menu offers.
    static let processingOptions = [10, 15, 20, 25, 30, 40, 45, 60, 75, 90, 120]

    /// The visit's shape from the form; nil when it has no extra or processing time (a plain service stays plain).
    static func timing(for draft: ServiceDraft) -> VisitTiming? {
        let timing = VisitTiming(
            prepMinutes: max(draft.prepMinutes, 0), cleanupMinutes: max(draft.cleanupMinutes, 0),
            processingStartMinutes: draft.hasProcessing ? max(draft.processingStartMinutes, 0) : 0,
            processingMinutes: draft.hasProcessing ? max(draft.processingMinutes, 0) : 0
        )
        return timing.isPlain ? nil : timing
    }

    /// Prep and clean-up choices; a value that is not on the list stays a choice.
    static func extraMinuteOptions(including current: Int) -> [Int] {
        VisitTiming.extraMinuteOptions.contains(current)
            ? VisitTiming.extraMinuteOptions : (VisitTiming.extraMinuteOptions + [current]).sorted()
    }

    /// Processing lengths that leave at least 5 minutes of work in a visit of `minutes`, plus `current`.
    static func processingOptions(visitMinutes minutes: Int, including current: Int) -> [Int] {
        Set(processingOptions.filter { $0 <= minutes - 5 } + [current]).sorted()
    }

    /// When processing can start, every 5 minutes, so that it ends by the end of the visit; plus `current`.
    static func processingStartOptions(visitMinutes minutes: Int, processing: Int, including current: Int) -> [Int] {
        Set(Array(stride(from: 0, through: max(minutes - processing, 0), by: 5)) + [current]).sorted()
    }

    /// The draft with processing moved to fit after she changed the length: it keeps its length when it can, then
    /// its start moves earlier. Turned off when the visit is too short to hold any.
    static func fittingProcessing(_ draft: ServiceDraft) -> ServiceDraft {
        guard draft.hasProcessing else { return draft }
        var fitted = draft
        if fitted.processingMinutes > fitted.minutes - 5 {
            fitted.processingMinutes = processingOptions.last { $0 <= fitted.minutes - 5 } ?? 0
        }
        if fitted.processingMinutes <= 0 {
            fitted.hasProcessing = false
            return fitted
        }
        fitted.processingStartMinutes = min(fitted.processingStartMinutes, fitted.minutes - fitted.processingMinutes)
        return fitted
    }

    /// The tokens without blanks or repeats, in the order given.
    private static func unique(_ tokens: [String]) -> [String] {
        var seen: Set<String> = []
        return tokens.map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
            .filter { !$0.isEmpty && seen.insert($0).inserted }
    }

    // MARK: - Choices the form offers

    /// The categories she already uses, in the order they first appear, plus `current` when it is new. A category is
    /// the same one ignoring case and accents ("facial" and "Facial").
    static func categories(among services: [Service], including current: String = "") -> [String] {
        var seen: Set<String> = []
        return (services.filter { !$0.isPackage }.sorted { $0.position < $1.position }.map(\.category) + [current])
            .map { OnboardingRules.cleaned($0) }
            .filter { !$0.isEmpty && seen.insert(OnboardingRules.comparisonKey($0)).inserted }
    }

    /// The category a new service starts with: the one most services use, the earliest on a tie. Empty when there are
    /// no services yet.
    static func suggestedCategory(among services: [Service]) -> String {
        let counts = Dictionary(grouping: services.map { OnboardingRules.comparisonKey($0.category) }, by: { $0 })
            .mapValues(\.count)
        func uses(_ category: String) -> Int { counts[OnboardingRules.comparisonKey(category)] ?? 0 }
        return categories(among: services).max { uses($0) < uses($1) } ?? ""
    }

    /// The durations the menu offers; a duration that is not on the list (an imported 55 minutes) stays a choice.
    static func durationOptions(including current: Int) -> [Int] {
        OnboardingRules.durationOptions.contains(current)
            ? OnboardingRules.durationOptions : (OnboardingRules.durationOptions + [current]).sorted()
    }

    /// The follow-up choices; a value that is not on the list stays a choice.
    static func followUpOptions(including current: Int?) -> [Int] {
        guard let current, !OnboardingRules.followUpWeekOptions.contains(current) else {
            return OnboardingRules.followUpWeekOptions
        }
        return (OnboardingRules.followUpWeekOptions + [current]).sorted()
    }

    static func patchTestHourOptions(including current: Int) -> [Int] {
        patchTestHourOptions.contains(current) ? patchTestHourOptions : (patchTestHourOptions + [current]).sorted()
    }

    // MARK: - The list

    /// The list in display order: by position, then by name so equal positions never swap between loads.
    static func ordered(_ services: [Service]) -> [Service] {
        services.sorted { ($0.position, $0.name) < ($1.position, $1.name) }
    }

    /// `service` switched on or off. Nothing else changes.
    static func setting(_ service: Service, active: Bool) -> Service {
        var changed = service
        changed.isActive = active
        return changed
    }
}
