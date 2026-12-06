//
//  FormImportHealthWords.swift
//  BelloHub
//

/// Words that name each health form question's topic on a paper form, folded, in the shipped languages: the import
/// matches a line to a question when the line uses one (`FormImportHealthRules`), besides the question's own name in
/// the catalog. Topics only, never one of a question's choices: a paper's "Have you had keloids?" stays her own
/// question, as the canvas shows, rather than switching on "Health conditions".
///
/// A word is matched as the start of a word of the line ("alerg" matches "alergia"); one with a space is matched as
/// written; one starting with "=" must be the whole word ("=sol" never matches "solução").
enum FormImportHealthWords {
    static let byKey: [String: [String]] = [
        "allergies": ["alerg", "allerg", "alerj"],
        "medication": ["medicat", "medicam", "medicin", "remed", "farmac", "medikament", "ilac", "obat", "tablet"],
        "pregnancy": [
            "pregn", "gravid", "gestac", "gestant", "embaraz", "enceinte", "grossesse", "schwanger", "amament",
            "lactan", "breastfe", "allait", "stillen", "hamil", "incinta", "gebelik", "emzir"
        ],
        "skinConditions": [
            "skin condition", "condicao de pele", "condicoes de pele", "problema de pele", "doenca de pele",
            "enfermedad de la piel", "maladie de peau", "hauterkrank", "eczem", "rosac", "psoria"
        ],
        "healthConditions": [
            "health condition", "condicoes de saude", "condicao de saude", "doenca", "disease", "enfermedad",
            "maladie", "krankheit", "malattia", "diabet", "hipertens", "hypertens", "pressao alta",
            "high blood pressure", "epilep"
        ],
        "recentProcedures": [
            "procedim", "procedur", "peeling", "laser", "botox", "preench", "filler", "isotret", "roacut",
            "microagulh", "microneedl", "toxina"
        ],
        "sunExposure": ["=sun", "sunburn", "=sol", "bronze", "tanning", "bronce", "soleil", "sonne", "=sole"],
        "eyeConditions": ["olho", "=eye", "=eyes", "=ojo", "=ojos", "=oeil", "=yeux", "augen", "lente", "occhi"],
        "nailConditions": ["unha", "=nail", "=nails", "ongle", "nagel", "nagl", "unghi"],
        "scalpConditions": [
            "couro cabel", "scalp", "cuero cabell", "cuir chevelu", "kopfhaut", "queda de cabelo", "hair loss",
            "caida del cabello", "perte de cheveux", "haarausfall"
        ],
        "hairTreatments": [
            "alisam", "progressiv", "descolor", "relaxer", "keratin", "=perm", "decolor", "hair treatment",
            "tratamento no cabelo", "tratamentos no cabelo", "quimica no cabelo", "tratamiento capilar"
        ],
        "dyeReaction": ["tintur", "hair dye", "=dye", "tinte", "teintur", "haarfarbe", "tinta per capelli"],
        "notes": ["observ", "anything else", "mais alguma", "algo mas", "autre chose", "sonst noch", "qualcos altro"]
    ]
}
