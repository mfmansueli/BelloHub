//
//  SuggestedService.swift
//  BelloHub
//

/// A service the catalog suggests for a profession in a country. The key names the technique (`esthetician.hydra`) and
/// is stored only in a setup in progress, never on a saved service.
struct SuggestedService: Identifiable, Hashable, Codable, Sendable {
    let key: String
    let name: String
    /// The key of its ready-made category ("body"), which groups the setup's list; the same in every language.
    let categoryKey: String
    /// That category's name in the app's language ("Body"), the category the saved service gets.
    let category: String
    let minutes: Int
    /// Weeks until a client is due for a follow-up. Nil for services that are one-off.
    let followUpWeeks: Int?
    /// Preselected in the onboarding list.
    let selected: Bool
    /// Whether the service reminds the professional to take before and after photos.
    let photos: Bool
    /// The options it starts with, in the app's language; empty for a plain service (D183).
    var options: [SuggestedOption] = []
    /// One option or one or more; nil reads as one.
    var optionChoice: OptionChoice?

    var id: String { key }

    /// The same service under another wording.
    func named(_ name: String) -> SuggestedService {
        SuggestedService(
            key: key, name: name, categoryKey: categoryKey, category: category, minutes: minutes,
            followUpWeeks: followUpWeeks, selected: selected, photos: photos, options: options,
            optionChoice: optionChoice
        )
    }
}
