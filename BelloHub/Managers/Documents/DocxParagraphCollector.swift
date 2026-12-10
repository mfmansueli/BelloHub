//
//  DocxParagraphCollector.swift
//  BelloHub
//

import Foundation

/// The paragraphs of a document.xml: text, size, weight, and the cells of a table row.
nonisolated final class DocxParagraphCollector: NSObject, XMLParserDelegate {
    struct Paragraph {
        var cells: [String] = []
        var size = 11.0
        var isBold = false
        var spacingAfter = 0.0

        var text: String {
            FormLayoutText.spaced(cells.filter { !$0.isEmpty }.joined(separator: " "))
        }
    }

    private(set) var paragraphs: [Paragraph] = []
    private var current = Paragraph()
    private var cell = ""
    private var inText = false
    private var rowDepth = 0
    private var runSize: Double?
    private var runBold = false
    private var sizes: [Double] = []
    private var bolds: [Bool] = []

    func parser(
        _ parser: XMLParser, didStartElement name: String, namespaceURI: String?, qualifiedName: String?,
        attributes: [String: String] = [:]
    ) {
        switch name {
        case "w:tr": rowDepth += 1
            current = Paragraph()
        case "w:p" where rowDepth == 0: current = Paragraph()
            cell = ""
        case "w:r": runSize = nil
            runBold = false
        case "w:sz": runSize = attributes["w:val"].flatMap(Double.init).map { $0 / 2 }
        case "w:b": runBold = attributes["w:val"] != "0" && attributes["w:val"] != "false"
        case "w:spacing" where attributes["w:after"] != nil:
            current.spacingAfter = (attributes["w:after"].flatMap(Double.init) ?? 0) / 20
        case "w:t": inText = true
        case "w:tab": cell += " "
        default: break
        }
    }

    func parser(_ parser: XMLParser, foundCharacters string: String) {
        guard inText else { return }
        cell += string
        sizes.append(runSize ?? 11)
        bolds.append(runBold)
    }

    func parser(_ parser: XMLParser, didEndElement name: String, namespaceURI: String?, qualifiedName: String?) {
        switch name {
        case "w:t": inText = false
        case "w:tc": current.cells.append(FormLayoutText.spaced(cell))
            cell = ""
        case "w:p" where rowDepth == 0:
            current.cells = [FormLayoutText.spaced(cell)]
            finishParagraph()
        case "w:p": cell += " "
        case "w:tr": rowDepth -= 1
            finishParagraph()
        default: break
        }
    }

    private func finishParagraph() {
        current.size = sizes.max() ?? 11
        current.isBold = !bolds.isEmpty && bolds.allSatisfy { $0 }
        paragraphs.append(current)
        current = Paragraph()
        cell = ""
        sizes = []
        bolds = []
    }
}
