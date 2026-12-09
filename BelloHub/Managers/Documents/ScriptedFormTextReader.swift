//
//  ScriptedFormTextReader.swift
//  BelloHub
//

#if DEBUG
import CoreGraphics
import UniformTypeIdentifiers

/// `-uiFormImport sample|slow|health|consent|empty`: a reader that answers with a fixed paper form at once, whatever
/// source she picks, because a UI test can drive neither the document camera nor the file importer. The consent is a
/// scan with one line Vision was unsure of ("rednes", read "redness" too) and signature, initials and date lines
/// (F5c). DEBUG only.
struct ScriptedFormTextReader: FormTextReading {
    let fixture: String

    var allowedContentTypes: [UTType] { [.pdf, .image] }

    func read(
        _ source: FormImportSource, progress: @escaping @MainActor @Sendable (FormImportProgress) -> Void
    ) async throws(FormTextReadError) -> FormReadText {
        switch fixture {
        case "empty": throw .noText
        case "slow":
            // A long document read page by page, so the progress bar can be seen and stopped (C10).
            for page in 0...Self.slowPages {
                if Task.isCancelled { throw .cancelled }
                progress(FormImportProgress(stage: .reading, done: page, total: Self.slowPages))
                if page < Self.slowPages { try? await Task.sleep(for: .milliseconds(700)) }
            }
            return FormReadText(lines: Self.sampleLines, pageCount: Self.slowPages, fileName: "Skin form.pdf")
        case "health": return FormReadText(lines: Self.healthLines, pageCount: 2, fileName: "Anamnesis form.pdf")
        case "consent": return FormReadText(layout: Self.consentLayout, pageCount: 1)
        default: return FormReadText(lines: Self.sampleLines, pageCount: 1, fileName: "Skin form.pdf")
        }
    }

    static let slowPages = 13

    static let sampleLines = [
        "SKIN ASSESSMENT",
        "Name: ______________",
        "Do you use any acids on your skin? ( ) Yes ( ) No",
        "Skin type: dry, oily, combination",
        "Products you use at home:",
        "Treatments you had: ( ) Peeling ( ) Laser ( ) Microneedling",
        "Signature: ____________"
    ]

    static let healthLines = [
        "ANAMNESIS FORM",
        "Name: ______________   Date: __/__/____",
        "Do you have any allergies? ( ) Yes ( ) No",
        "Do you take any medication? ( ) Yes ( ) No",
        "Do you use acids on your skin? ( ) Yes ( ) No",
        "Are you pregnant or breastfeeding? ( ) Yes ( ) No",
        "Have you ever had keloids? ( ) Yes ( ) No",
        "What is your skin type? ( ) dry ( ) oily ( ) combination",
        "Signature: ____________"
    ]

    /// A scanned consent: a title, three paragraphs (the second line of the first read with low confidence), then the
    /// lines a signing records itself.
    static var consentLayout: FormLayout {
        func line(_ text: String, top: Double, height: Double = 11, width: Double = 500, alternative: String? = nil)
            -> FormLayout.Line {
            let frame = CGRect(x: 40, y: top, width: width, height: height)
            let run = FormLayout.Run(
                text: text, frame: frame, confidence: alternative == nil ? 1 : 0.3,
                alternatives: alternative.map { [$0] } ?? []
            )
            return FormLayout.Line(text: text, frame: frame, runs: [run], fontSize: height, isBold: height > 11)
        }
        let lines = [
            line("CONSENT FOR A SKIN CLEANSING", top: 40, height: 14, width: 260),
            line("I declare that I was told about the skin cleansing, its aftercare and the reactions it may cause,",
                 top: 70),
            line("such as passing rednes. I told her about my allergies and the medicines I take.",
                 top: 86, width: 470,
                 alternative: "such as passing redness. I told her about my allergies and the medicines I take."),
            line("I know that results vary from person to person and that I can ask to stop at any time during the",
                 top: 120),
            line("session, without having to give a reason.", top: 136, width: 220),
            line("I authorize the professional to keep this consent in my record.", top: 170, width: 340),
            line("Client signature: ______________________", top: 220, width: 300),
            line("Initials: ________", top: 250, width: 140),
            line("Date: __/__/____", top: 280, width: 120)
        ]
        return FormLayout(pages: [FormLayout.Page(lines: lines)], source: .recognized)
    }

    /// The reader the app uses: the real one, or the scripted one for a UI test that asked for it.
    @MainActor
    static func make(options: LaunchOptions = .current) -> (any FormTextReading)? {
        options.formImport.fixture.map { ScriptedFormTextReader(fixture: $0) }
    }
}
#endif
