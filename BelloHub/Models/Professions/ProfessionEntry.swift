//
//  ProfessionEntry.swift
//  BelloHub
//

/// What the catalog knows about one profession in one language.
struct ProfessionEntry: Identifiable, Hashable, Codable, Sendable {
    let id: ProfessionID
    /// "Lash and brow artist", as a label on a choice: the person, not the field (D180).
    let name: String
    /// "lash and brow artists", lowercase, for sentences such as "Suggested for lash and brow artists".
    let plural: String
    /// The ready-made categories of its suggested services, in the order she sees them ("Lashes", "Brows").
    let categories: [ServiceCategorySuggestion]
    let tags: [SuggestedTag]
    let fields: [SuggestedField]
    /// Intake items that start switched on for this profession.
    let intake: [IntakeItem]
    /// Quick answers for how the client reacted, the ones this profession sees ("Watery eyes" for lashes, "Razor
    /// bumps" for barbers).
    var reactionTags: [String] = []
    /// Quick answers for the aftercare she gives, in this profession's words.
    var aftercareTags: [String] = []
    /// Whether a consent by link asks for a selfie taken at that moment (D191). Off when the catalog does not say.
    var consentSelfie: ConsentSelfieRule = .off
    /// The word the setup suggests for the people she sees ("patients" for injectors and foot care, forms plan 12.5);
    /// nil keeps "clients".
    var clientTerm: ClientTerm?
    /// "What to photograph" chips for a photo request; none for waxing.
    var photoPresets: [ProfessionPhotoPreset] = []
    /// Files this profession asks for or keeps ("Medical clearance").
    var fileSuggestions: [ProfessionFileSuggestion] = []

    /// The category a suggested service of this profession lands in.
    func category(_ key: String?) -> ServiceCategorySuggestion {
        ServiceCategorySuggestion.resolve(key, in: categories)
    }
}
