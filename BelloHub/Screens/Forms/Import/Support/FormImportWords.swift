//
//  FormImportWords.swift
//  BelloHub
//

/// The few words the import rule recognizes on a paper form, folded (lowercase, no accents), in the languages the
/// app ships. Data for `FormImportRules`, kept apart so the rule reads as the rule. A word list is a guess, never a
/// gate: anything it misses becomes a text question she can fix in the review.
enum FormImportWords {
    /// "Yes" in every shipped language, folded.
    static let yes: Set<String> = ["yes", "sim", "si", "oui", "ja", "evet", "ya", "हाँ", "हां", "نعم"]
    /// "No", folded.
    static let no: Set<String> = ["no", "nao", "non", "nein", "hayir", "tidak", "नहीं", "لا"]

    /// The start of a line that asks for a personal detail the app already has or records itself (name, date,
    /// signature, contact). Folded; matched against the first words of a line that is not a question.
    static let personalDetails: [String] = [
        // English
        "name", "full name", "first name", "last name", "surname", "date", "date of birth", "birth date",
        "signature", "signed", "client signature", "phone", "telephone", "mobile", "email", "e-mail", "address",
        // Portuguese
        "nome", "nome completo", "data", "data de nascimento", "assinatura", "telefone", "celular", "whatsapp",
        "endereco", "cpf", "rg", "profissional responsavel",
        // Spanish
        "nombre", "nombre completo", "apellido", "fecha", "fecha de nacimiento", "firma", "telefono", "correo",
        "direccion", "dni",
        // French
        "nom", "prenom", "date de naissance", "telephone", "courriel", "adresse",
        // German
        "vorname", "nachname", "datum", "geburtsdatum", "unterschrift", "telefon", "anschrift", "adresse",
        // Italian
        "cognome", "data di nascita", "indirizzo", "telefono", "firma del cliente"
    ]

    /// Openings that ask "how many": the question becomes a number.
    static let howMany: [String] = [
        "how many", "how much", "how old", "quantos", "quantas", "quanto", "cuantos", "cuantas", "cuanto",
        "combien", "wie viele", "wie oft", "quanti", "quante", "kac"
    ]

    /// Openings of a declaration or an instruction (not a question): "I declare", "Please fill in".
    static let declarations: [String] = [
        "i declare", "i confirm", "i agree", "please", "declaro", "eu declaro", "confirmo", "autorizo", "por favor",
        "preencha", "rellene", "je declare", "je soussigne", "veuillez", "ich erklare", "ich bestatige", "bitte",
        "dichiaro", "si prega"
    ]
}
