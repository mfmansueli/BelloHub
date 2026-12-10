//
//  DraftService.swift
//  BelloHub
//

import Foundation

/// The values of a service in the setup before it becomes a `Service`: one she created, or a suggestion as she sees it.
/// The setup asks no value: every service is saved in "Show" with none, and she sets the values in Services (D259).
struct DraftService: Identifiable, Equatable, Codable, Sendable {
    var id: UUID
    var name: String
    var category: String
    var minutes: Int
    var followUpWeeks: Int?
    var remindsPhotos: Bool
    var sharesAftercare: Bool
    /// The options it starts with (areas, lengths, session lengths); nil for a plain service (D183).
    var options: [DraftOption]?
    /// One option or one or more; nil reads as one.
    var optionChoice: OptionChoice?

    init(
        id: UUID = UUID(), name: String = "", category: String = "", minutes: Int = 60,
        followUpWeeks: Int? = 4, remindsPhotos: Bool = true, sharesAftercare: Bool = true,
        options: [DraftOption]? = nil, optionChoice: OptionChoice? = nil
    ) {
        self.id = id
        self.name = name
        self.category = category
        self.minutes = minutes
        self.followUpWeeks = followUpWeeks
        self.remindsPhotos = remindsPhotos
        self.sharesAftercare = sharesAftercare
        self.options = options
        self.optionChoice = optionChoice
    }

    /// A suggestion's values, with its options. Its aftercare starts off. The id is not
    /// kept: the saved service gets its own (`OnboardingBuilder`).
    init(_ suggestion: SuggestedService, id: UUID = DraftService.suggestionID) {
        let options = suggestion.options.map { DraftOption(name: $0.name, minutes: $0.minutes) }
        self.init(
            id: id, name: suggestion.name, category: suggestion.category, minutes: suggestion.minutes,
            followUpWeeks: suggestion.followUpWeeks, remindsPhotos: suggestion.photos, sharesAftercare: false,
            options: options.isEmpty ? nil : options, optionChoice: options.isEmpty ? nil : suggestion.optionChoice
        )
    }

    /// Stands for "no id yet", so two readings of one suggestion are equal.
    static let suggestionID = UUID(uuid: (0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0))

    /// Whether both say the same, whatever their ids.
    func hasSameValues(as other: DraftService) -> Bool {
        var copy = other
        copy.id = id
        return self == copy
    }
}
