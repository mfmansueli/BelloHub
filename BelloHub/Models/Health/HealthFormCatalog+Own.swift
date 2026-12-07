//
//  HealthFormCatalog+Own.swift
//  BelloHub
//

extension HealthFormCatalog {
    /// The catalog with her own questions after its own (12.2), so whatever reads questions by key (the answers list,
    /// the booking page) finds hers too. A key the catalog already has is never replaced.
    func including(_ own: [HealthOwnQuestion]) -> HealthFormCatalog {
        guard !own.isEmpty else { return self }
        let known = Set(questions.map(\.key))
        let added = own.filter { !known.contains($0.key) }.map(\.asQuestion)
        return HealthFormCatalog(localization: localization, status: status, questions: questions + added)
    }
}
