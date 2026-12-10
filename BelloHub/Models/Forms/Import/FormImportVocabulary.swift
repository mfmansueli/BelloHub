//
//  FormImportVocabulary.swift
//  BelloHub
//

import Foundation

/// The words the import recognizes in a document, in the app's languages and the ones forms arrive in (form import
/// fidelity, C3 to C6): answer sets, labels of personal lines, the start of a professional block, signatures, photos,
/// scales and paper-only instructions. Folded (lowercase, no accents), compared as whole words or phrases. One owner:
/// the parser and its tests read them here.
nonisolated enum FormImportVocabulary {
    static let yes: Set<String> = ["yes", "sim", "si", "sí", "sì", "oui", "ja", "evet", "ya", "نعم", "हाँ", "हां"].folded
    static let no: Set<String> = ["no", "não", "nao", "non", "nein", "hayır", "hayir", "tidak", "لا", "नहीं"].folded
    /// Answers that sit beside yes and no in a set of one answer: "don't know", "to be arranged", "not applicable".
    static let besideYesNo: Set<String> = [
        "não sei", "nao sei", "no sé", "no se", "don't know", "dont know", "i don't know", "not sure", "non so",
        "je ne sais pas", "weiß nicht", "bilmiyorum", "tidak tahu", "لا أعرف", "पता नहीं", "a combinar",
        "to be arranged", "to be agreed", "a convenir", "da concordare", "à convenir", "não se aplica",
        "not applicable", "n/a", "no aplica", "no se aplica", "non applicabile", "non applicable", "às vezes", "talvez",
        "maybe", "quizás", "forse", "peut-être", "não lembro", "nao lembro", "no recuerdo", "non ricordo",
        "don't remember", "je ne sais plus"
    ].folded

    /// "Details:" after the options: the choice takes a few words too.
    static let details: Set<String> = [
        "detalhes", "details", "detalles", "dettagli", "détails", "einzelheiten", "detaylar", "rincian",
        "التفاصيل", "विवरण", "especifique", "specify", "especifica", "specificare", "précisez", "qual", "quais",
        "which", "cuál", "cual", "quale", "quali", "lequel", "welche"
    ].folded

    /// The start of a block for the professional (C6).
    static let professional: [String] = [
        "preenchimento profissional", "preenchimento do profissional", "uso interno", "uso exclusivo do profissional",
        "para uso do profissional", "para o profissional", "reservado ao profissional", "for office use",
        "office use only", "for professional use", "professional use only", "staff use only", "for staff use",
        "solo para uso profesional", "uso exclusivo del profesional", "para uso del profesional", "uso interno del",
        "riservato al professionista", "ad uso interno", "uso interno dello", "réservé au professionnel",
        "réservé à l'usage", "nur für den internen gebrauch", "nur für fachpersonal", "للاستخدام المهني",
        "للاستعمال الداخلي", "خاص بالمختص", "केवल पेशेवर उपयोग", "sadece uzman kullanımı", "khusus profesional"
    ].map(FormLayoutText.folded)

    /// The opening of a declaration she signs (C5): "I declare", "Declaro".
    static let declarations: [String] = [
        "i declare", "i confirm", "i hereby", "i agree", "i authorize", "i authorise", "declaro", "eu declaro",
        "confirmo que", "autorizo", "je declare", "je soussigne", "je confirme", "ich erklare", "ich bestatige",
        "dichiaro", "confermo", "acuerdo", "beyan ederim", "saya menyatakan", "أقر", "أصرح", "मैं घोषणा"
    ].map(FormLayoutText.folded)

    /// Words that ask for a text answer, however much room the paper leaves.
    static let longAnswers: Set<String> = [
        "observacoes", "observacao", "observaciones", "osservazioni", "observations", "remarks", "notes", "comments",
        "comentarios", "commenti", "commentaires", "anmerkungen", "notlar", "catatan", "ملاحظات", "टिप्पणी",
        "descreva", "describe", "describa", "descrivi", "decrivez", "beschreiben", "aciklayin", "jelaskan", "صفي"
    ].folded

    /// Nouns that make a short question a number ("Qual a sua idade?").
    static let numberNouns: Set<String> = [
        "idade", "age", "edad", "eta", "alter", "peso", "weight", "altura", "height", "estatura", "yas", "usia"
    ].folded

    static let signature: [String] = [
        "assinatura", "signature", "firma", "التوقيع", "توقيع", "हस्ताक्षर", "unterschrift", "imza", "tanda tangan",
        "signed", "assinado"
    ].map(FormLayoutText.folded)

    static let initials: [String] = [
        "rubrica", "initials", "iniciales", "sigla", "paraphe", "paraf", "inisial", "الأحرف الأولى", "kürzel"
    ].map(FormLayoutText.folded)

    static let date: [String] = [
        "data", "date", "fecha", "datum", "tarih", "tanggal", "التاريخ", "تاريخ", "तारीख", "दिनांक",
        "data de nascimento", "date of birth", "fecha de nacimiento", "data di nascita", "date de naissance",
        "geburtsdatum", "doğum tarihi", "tanggal lahir", "تاريخ الميلاد", "जन्म तिथि", "nascimento", "birthday"
    ].map(FormLayoutText.folded)

    static let phone: [String] = [
        "telefone", "phone", "teléfono", "telefono", "téléphone", "telefon", "celular", "whatsapp", "mobile",
        "cell", "móvil", "cellulare", "portable", "handy", "nomor telepon", "الهاتف", "هاتف", "फ़ोन", "फोन", "telemóvel"
    ].map(FormLayoutText.folded)

    static let email: [String] = [
        "e-mail", "email", "correo", "correo electrónico", "e-posta", "surel", "البريد الإلكتروني", "ईमेल"
    ].map(FormLayoutText.folded)

    static let name: [String] = [
        "nome", "name", "nombre", "nom", "nome completo", "full name", "nombre completo", "nom complet",
        "nome e cognome", "cognome", "surname", "vorname", "ad soyad", "ad", "nama", "nama lengkap", "الاسم",
        "الاسم الكامل", "नाम", "पूरा नाम", "client name", "nome da cliente", "nome do cliente"
    ].map(FormLayoutText.folded)

    static let address: [String] = [
        "endereço", "address", "dirección", "indirizzo", "adresse", "anschrift", "adres", "alamat", "العنوان", "पता",
        "morada"
    ].map(FormLayoutText.folded)

    /// Where a document is signed ("Local", "Local e data"): an administrative label, matched whole only, since
    /// "Local da aplicação" asks about the body.
    static let place: [String] = [
        "local", "lugar", "place", "city", "cidade", "ciudad", "luogo", "lieu", "ort", "yer", "tempat",
        "local e data", "lugar y fecha", "place and date", "luogo e data", "lieu et date", "ort und datum"
    ].map(FormLayoutText.folded)

    /// The start of a question asking for a count, answered on a short line (C3).
    static let numberCues: [String] = [
        "how many", "how much", "how old", "quantos", "quantas", "cuántos", "cuántas", "cuantos", "cuantas", "quante",
        "quanti", "combien", "wie viele", "wie alt", "kaç", "berapa", "كم", "कितने", "कितनी"
    ].map(FormLayoutText.folded)

    /// Asking for photos (C4): a verb to send or take, and a word for photo.
    static let photoVerbs: [String] = [
        "envie", "enviar", "mande", "anexe", "tire", "send", "upload", "attach", "take", "share", "envíe", "envía",
        "adjunte", "adjunta", "manda", "invia", "inviare", "allega", "scatta", "envoyez", "joignez", "senden",
        "gönderin", "kirim", "unggah", "أرسل", "أرسلي", "भेजें"
    ].map(FormLayoutText.folded)
    static let photoNouns: [String] = [
        "foto", "fotos", "photo", "photos", "imagem", "imagens", "picture", "pictures", "image", "images",
        "fotografia", "fotografias", "imagen", "imágenes", "immagine", "immagini", "fotografie", "fotoğraf",
        "gambar", "صور", "صورة", "फ़ोटो", "फोटो", "selfie"
    ].map(FormLayoutText.folded)
    /// Asking whether she has photos ("Do you have photos from before?"): kept as a question, with a photo request.
    static let havePhotos: [String] = [
        "tem fotos", "você tem fotos", "do you have photos", "do you have any photos", "have photos",
        "tiene fotos", "tienes fotos", "hai foto", "ha delle foto", "avez-vous des photos", "haben sie fotos"
    ].map(FormLayoutText.folded)

    /// Numbers written as words, for "send three photos".
    static let numberWords: [String: Int] = [
        "um": 1, "uma": 1, "one": 1, "un": 1, "una": 1, "uno": 1, "une": 1, "ein": 1, "eine": 1,
        "dois": 2, "duas": 2, "two": 2, "dos": 2, "due": 2, "deux": 2, "zwei": 2, "iki": 2, "dua": 2,
        "tres": 3, "três": 3, "three": 3, "tre": 3, "trois": 3, "drei": 3, "üç": 3, "tiga": 3,
        "quatro": 4, "four": 4, "cuatro": 4, "quattro": 4, "quatre": 4, "vier": 4, "dört": 4, "empat": 4,
        "cinco": 5, "five": 5, "cinque": 5, "cinq": 5, "fünf": 5, "beş": 5, "lima": 5,
        "seis": 6, "six": 6, "sei": 6, "sechs": 6, "altı": 6, "enam": 6
    ].reduce(into: [:]) { $0[FormLayoutText.folded($1.key)] = $1.value }

    /// "Mark on the drawing" (C7: flagged, offered as a photo request, never dropped).
    static let diagram: [String] = [
        "marque no desenho", "marque na figura", "marque na imagem", "assinale no desenho", "indique no desenho",
        "mark on the diagram", "mark on the drawing", "mark on the picture", "mark on the body", "circle the area",
        "shade the area", "marque en el dibujo", "indique en el dibujo", "señale en el dibujo", "segna sul disegno",
        "indica sul disegno", "indiquez sur le schéma", "marquez sur le dessin", "markieren sie", "حددي على الرسم",
        "ضعي علامة على الرسم"
    ].map(FormLayoutText.folded)

    /// What only makes sense on paper or in a PDF reader (C2): left out.
    static let pdfInstructions: [String] = [
        "salve o arquivo", "salvar o arquivo", "salve este arquivo", "adobe", "acrobat", "save the file",
        "save this file", "digite nos campos", "type in the fields", "fill in the blank fields", "resumo automático",
        "automatic summary", "imprima", "print this form", "print and", "guarde el archivo", "guarda el archivo",
        "salva il file", "enregistrez le fichier", "documento preenchível", "fillable document", "pdf reader",
        "leitor de pdf", "datei speichern"
    ].map(FormLayoutText.folded)
    /// A heading that starts a block only a PDF reader fills ("Automatic summary"): the block is left out.
    static let pdfBlocks: [String] = [
        "resumo automático", "automatic summary", "resumen automático", "riepilogo automatico", "résumé automatique"
    ].map(FormLayoutText.folded)

    /// Sets whose answers exclude each other (C3): skin types, frequencies, intensities.
    static let exclusiveSets: [Set<String>] = [
        [
            "seca", "seco", "oleosa", "oleoso", "mista", "misto", "normal", "equilibrada", "dry", "oily",
            "combination", "grasa", "graso", "mixta", "mixto", "secca", "secco", "grassa", "grasso", "normale",
            "sèche", "grasse", "mixte", "trocken", "fettig", "jafa", "جافة", "دهنية", "مختلطة", "عادية", "kuru",
            "yağlı", "karma", "kering", "berminyak", "kombinasi", "शुष्क", "तैलीय", "मिश्रित", "sensível", "sensitive"
        ].folded,
        [
            "nunca", "às vezes", "as vezes", "sempre", "raramente", "frequentemente", "never", "sometimes", "often",
            "always", "rarely", "a veces", "siempre", "mai", "a volte", "spesso", "jamais", "parfois", "souvent",
            "toujours", "nie", "manchmal", "oft", "immer", "asla", "bazen", "sık sık", "her zaman"
        ].folded,
        [
            "leve", "moderada", "moderado", "intensa", "intenso", "grave", "forte", "mild", "moderate", "severe",
            "lieve", "moderata", "moderato", "léger", "légère", "modéré", "modérée", "sévère", "leicht", "mittel",
            "stark", "hafif", "orta", "şiddetli", "ringan", "sedang", "berat"
        ].folded
    ]

    /// A sentence that asks for one answer by how it starts: "Was it … or …?", "Foi gradual ou …?".
    static let singleStarts: [String] = [
        "foi ", "was it ", "is it ", "fue ", "era ", "e stato ", "è stato ", "etait-ce ", "est-ce ", "qual ", "cual ",
        "quale ", "principal ", "main "
    ].map(FormLayoutText.folded)
    /// Words anywhere that ask for one answer: "what predominates", "on most days", "mainly".
    static let singleAnywhere: [String] = [
        "predomina", "na maioria dos dias", "principalmente", "mainly", "most days", "predominates",
        "la mayoria de los dias", "la maggior parte dei giorni", "la plupart des jours", "mostly", "sobretudo"
    ].map(FormLayoutText.folded)
    /// Words that ask for several: "which ones", "where", "include", "all that apply".
    static let severalWords: Set<String> = [
        "quais", "which", "cuales", "quali", "quelles", "quels", "welche", "hangi", "onde", "where", "donde",
        "dove", "inclua", "include", "incluya", "includi", "zonas", "zones", "areas", "regioes", "regions",
        "zone", "regiones"
    ].folded
    static let severalPhrases: [String] = [
        "all that apply", "todas que", "todas as que", "assinale todas", "marque todas", "selecione todas",
        "marque todos", "assinale todos", "selecione todos", "marca todas", "seleccione todas",
        "todas las que", "tutte quelle", "toutes celles", "check all", "select all", "pode marcar mais",
        "puede marcar mas"
    ].map(FormLayoutText.folded)

    /// Common words of the languages photo labels are written in, to say the views in the document's language.
    static let languageWords: [String: Set<String>] = [
        "pt": ["voce", "nao", "sua", "seu", "com", "uma", "para", "tem", "qual", "quais", "foi", "esta", "ou"],
        "es": ["usted", "su", "con", "una", "para", "tiene", "cual", "el", "los", "las", "es", "del", "o"],
        "en": ["you", "your", "the", "and", "do", "have", "what", "how", "any", "of", "or", "is"],
        "it": ["di", "che", "il", "sei", "hai", "una", "per", "con", "la", "tua", "quale", "non", "o"],
        "fr": ["vous", "votre", "le", "les", "des", "est", "avec", "une", "pour", "quel", "ou", "et"]
    ]

    /// The language most of the document's words belong to, among those with photo labels; "en" when unsure.
    static func language(of text: String) -> String {
        let words = FormLayoutText.words(of: text)
        let scores = languageWords.mapValues { set in words.filter { set.contains($0) }.count }
        return scores.max { lhs, rhs in lhs.value == rhs.value ? lhs.key > rhs.key : lhs.value < rhs.value }?
            .key ?? "en"
    }

    /// Views of a face or body a photo request names, by language (C4), as the request's labels.
    /// Front, left side, right side.
    static let views: [String: [String]] = [
        "pt": ["De frente", "Lateral esquerda", "Lateral direita"],
        "en": ["Front", "Left side", "Right side"],
        "es": ["De frente", "Lado izquierdo", "Lado derecho"],
        "it": ["Di fronte", "Lato sinistro", "Lato destro"],
        "fr": ["De face", "Côté gauche", "Côté droit"]
    ]
    static let frontWords: [String] = [
        "de frente", "frente", "front", "frontal", "di fronte", "de face"
    ].map(FormLayoutText.folded)
    static let sideWords: [String] = [
        "cada lateral", "cada lado", "each side", "both sides", "ogni lato", "chaque côté", "laterais", "laterales"
    ].map(FormLayoutText.folded)
    /// Regions a photo request may ask for besides the face.
    static let regions: [String] = [
        "colo", "costas", "pescoço", "ombros", "braços", "pernas", "barriga", "glúteos", "chest", "back", "neck",
        "shoulders", "arms", "legs", "belly", "pecho", "espalda", "cuello", "hombros", "petto", "schiena", "collo",
        "décolleté", "cou"
    ].map(FormLayoutText.folded)
}

private extension Array where Element == String {
    var folded: Set<String> { Set(map(FormLayoutText.folded)) }
}
