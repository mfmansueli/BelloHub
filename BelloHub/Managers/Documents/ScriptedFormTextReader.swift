//
//  ScriptedFormTextReader.swift
//  BelloHub
//

#if DEBUG
import UniformTypeIdentifiers

/// `-uiFormImport sample|slow|health|empty`: a reader that answers with a fixed paper form at once, whatever source she
/// picks, because a UI test can drive neither the document camera nor the file importer. DEBUG only.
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

    /// The reader the app uses: the real one, or the scripted one for a UI test that asked for it.
    @MainActor
    static func make(options: LaunchOptions = .current) -> (any FormTextReading)? {
        options.formImport.fixture.map { ScriptedFormTextReader(fixture: $0) }
    }
}
#endif
