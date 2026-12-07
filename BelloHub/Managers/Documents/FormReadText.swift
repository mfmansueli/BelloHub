//
//  FormReadText.swift
//  BelloHub
//

/// The text read from her form, line by line in reading order, and how many pages it had; with the layout (where each
/// line and field sits, form import fidelity C8) the parser builds sections and questions from.
struct FormReadText: Hashable, Sendable {
    var lines: [String]
    var pageCount: Int
    /// The file's name ("Anamnesis form.pdf"), or nil for a scan or a photo.
    var fileName: String?
    var layout: FormLayout

    init(lines: [String], pageCount: Int, fileName: String? = nil, layout: FormLayout? = nil) {
        self.lines = lines
        self.pageCount = pageCount
        self.fileName = fileName
        self.layout = layout ?? FormLayout(lines: lines, fileName: fileName)
    }

    init(layout: FormLayout, pageCount: Int) {
        self.init(lines: layout.lines, pageCount: pageCount, fileName: layout.fileName, layout: layout)
    }
}
