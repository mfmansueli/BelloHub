//
//  FormImportStart.swift
//  BelloHub
//

/// Where her paper comes from, as the door's menu offers it (forms plan decision 7, F1-ia): the document camera, a
/// photo from her library, or a file (PDF, Word or a picture). The same three in the import's fallback list.
enum FormImportStart: String, CaseIterable, Identifiable, Sendable {
    case scan
    case photos
    case files

    var id: String { rawValue }
}
