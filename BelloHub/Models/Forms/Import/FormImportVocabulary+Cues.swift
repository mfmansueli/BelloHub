//
//  FormImportVocabulary+Cues.swift
//  BelloHub
//

import Foundation

/// The words that tell the client how to fill the form in ("mark all that apply", "one answer per row", "* required"),
/// ask for words without a question mark ("describe", "list"), and set a photo or file request apart (optional or
/// required, before or after, a file). Folded, like the rest of the vocabulary (the owner's import test kit,
/// 2026-12-07).
extension FormImportVocabulary {
    /// A line that tells the client how to answer: an instruction, never a question.
    static let instructions: [String] = [
        "marque todas", "marque todos", "assinale todas", "assinale todos", "selecione todas", "pode marcar mais",
        "uma resposta por linha", "resposta obrigatoria", "respostas obrigatorias", "campo obrigatorio", "leia os",
        "leia as", "leia com", "preencha o", "preencha a", "preencha os", "preencha as", "preencha todo",
        "responda a", "responda as", "responda todas", "mark all", "check all", "select all", "tick all",
        "one answer per row", "one answer per line", "required answer", "required field", "read the", "fill in the",
        "fill in all", "answer all", "marque todas", "marca todas", "seleccione todas", "puede marcar mas",
        "una respuesta por fila", "una respuesta por linea", "respuesta obligatoria", "lea los", "lea las",
        "rellene", "segna tutte", "seleziona tutte", "una risposta per riga", "risposta obbligatoria", "leggi i",
        "compila il", "cochez toutes", "une reponse par ligne", "reponse obligatoire", "lisez les", "remplissez",
        "alle zutreffenden", "eine antwort pro zeile", "pflichtfeld"
    ].map(FormLayoutText.folded)

    /// Words a heading that wraps cannot end on ("Ficha rápida de depilação com" / "cera").
    static let headingConnectors: Set<String> = [
        "de", "da", "do", "das", "dos", "com", "e", "para", "em", "of", "and", "with", "for", "to", "the", "del",
        "la", "las", "los", "el", "y", "con", "di", "per", "des", "du", "et", "pour", "avec", "und", "mit", "fur"
    ]

    /// "One answer per row": the rows of the table under it take one answer each.
    static let oneAnswerPerRow: [String] = [
        "uma resposta por linha", "one answer per row", "one answer per line", "una respuesta por fila",
        "una respuesta por linea", "una risposta per riga", "une reponse par ligne", "eine antwort pro zeile"
    ].map(FormLayoutText.folded)

    /// "* Resposta obrigatória": the star marks the required questions.
    static let requiredLegend: [String] = [
        "obrigatori", "required", "mandatory", "obligatori", "obbligatori", "obligatoire", "pflicht", "zorunlu",
        "wajib"
    ].map(FormLayoutText.folded)

    /// Words of a "mark all" instruction that name no answers: what is left names the question it is about.
    static let instructionWords: Set<String> = [
        "marque", "marquem", "todas", "todos", "assinale", "selecione", "aplicam", "aplica", "aplicaveis",
        "desejadas", "desejados", "voce", "pode", "podem", "marcar", "resposta", "respostas", "obrigatoria",
        "opcoes", "opcao", "check", "select", "apply", "options", "answers", "seleccione", "aplican", "opciones",
        "segna", "seleziona", "opzioni", "cochez", "toutes", "appliquent", "zutreffenden", "nachfolgenden"
    ]

    /// "As perguntas continuam na página seguinte": paper only, left out.
    static let continuations: [String] = [
        "continuam na pagina seguinte", "continua na pagina seguinte", "continua na proxima pagina",
        "continuam na proxima pagina", "continued on the next page", "continues on the next page",
        "continued overleaf", "continua en la pagina siguiente", "continuan en la pagina siguiente",
        "continua alla pagina successiva", "continuano alla pagina successiva", "suite a la page suivante",
        "fortsetzung auf der nachsten seite", "please turn over", "vire a pagina"
    ].map(FormLayoutText.folded)

    /// Verbs that ask for words without a question mark: "Informe o produto", "Describe the reaction".
    static let requestVerbs: Set<String> = [
        "informe", "descreva", "registre", "liste", "conte", "explique", "indique", "anote", "especifique", "cite",
        "relate", "detalhe", "describe", "list", "tell", "explain", "specify", "indicate", "provide", "describa",
        "cuente", "detalle", "descrivi", "descriva", "indica", "indichi", "elenca", "spiega", "specifica",
        "racconta", "decrivez", "indiquez", "precisez", "listez", "expliquez", "beschreiben", "nennen"
    ]

    /// A request the client may skip, or must answer.
    static let optionalWords: [String] = [
        "opcional", "optional", "facoltativo", "facoltativa", "facultatif", "facultative", "freiwillig", "opsional"
    ].map(FormLayoutText.folded)
    static let requiredWords: [String] = [
        "obrigatorio", "obrigatoria", "required", "mandatory", "obligatorio", "obligatoria", "obbligatorio",
        "obbligatoria", "obligatoire", "erforderlich", "zorunlu", "wajib"
    ].map(FormLayoutText.folded)

    /// When a photo is taken: before the session, after it (the result), or to follow how it goes.
    static let beforeWords: [String] = [
        "antes", "before", "prima", "avant", "vorher", "sebelum"
    ].map(FormLayoutText.folded)
    static let afterWords: [String] = [
        "resultado", "depois", "after", "result", "despues", "dopo", "risultato", "apres", "resultat", "nachher",
        "ergebnis", "hasil"
    ].map(FormLayoutText.folded)
    static let progressWords: [String] = [
        "acompanhamento", "retorno", "evolucao", "progresso", "follow-up", "follow up", "progress", "seguimiento",
        "evolucion", "andamento", "evoluzione", "controllo", "suivi", "verlauf", "takip"
    ].map(FormLayoutText.folded)

    /// Asking for files (D188 C2): a verb to send, and a word for a file or a document.
    static let fileVerbs: Set<String> = Set(photoVerbs + [
        "anexar", "attach", "upload", "adjunte", "adjuntar", "allega", "allegare", "joignez", "hochladen", "lampirkan"
    ].map(FormLayoutText.folded))
    static let fileNouns: Set<String> = [
        "arquivo", "arquivos", "documento", "documentos", "exame", "exames", "laudo", "laudos", "file", "files",
        "document", "documents", "pdf", "report", "archivo", "archivos", "examen", "examenes", "referto", "referti",
        "fichier", "fichiers", "datei", "dateien", "dokument", "befund", "dosya", "berkas"
    ]
}
