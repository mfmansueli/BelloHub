// Usage: swift clean-acne.swift <source.pdf> <out-fillable.pdf> <out-scanned.pdf>
// Clears every typed value and checked box of a fillable PDF and its metadata (author, title, dates), so the corpus keeps
// the document's structure and never what someone typed in it; then draws each page as a gray picture into a PDF with
// no text layer (the scanned copy of the OCR path). macOS only.
import AppKit
import PDFKit

let args = CommandLine.arguments
guard args.count == 4, let document = PDFDocument(url: URL(fileURLWithPath: args[1])) else {
    fatalError("usage: clean-acne.swift <source.pdf> <out-fillable.pdf> <out-scanned.pdf>")
}
var cleared = 0
for index in 0..<document.pageCount {
    guard let page = document.page(at: index) else { continue }
    for annotation in page.annotations where annotation.type == "Widget" {
        switch annotation.widgetFieldType {
        case .text:
            if !(annotation.widgetStringValue ?? "").isEmpty { cleared += 1 }
            annotation.widgetStringValue = ""
        case .button:
            if annotation.buttonWidgetState == .onState { cleared += 1 }
            annotation.buttonWidgetState = .offState
        default:
            break
        }
    }
}
document.documentAttributes = [:]
guard document.write(to: URL(fileURLWithPath: args[2])) else { fatalError("could not write") }

// The scanned copy: 1.5x, gray, JPEG, one picture per page.
let scanned = PDFDocument()
for index in 0..<document.pageCount {
    guard let page = document.page(at: index) else { continue }
    let bounds = page.bounds(for: .mediaBox)
    let image = page.thumbnail(of: CGSize(width: bounds.width * 1.5, height: bounds.height * 1.5), for: .mediaBox)
    guard let tiff = image.tiffRepresentation, let bitmap = NSBitmapImageRep(data: tiff),
          let gray = bitmap.converting(to: .genericGray, renderingIntent: .default),
          let jpeg = gray.representation(using: .jpeg, properties: [.compressionFactor: 0.55]),
          let picture = NSImage(data: jpeg), let pdfPage = PDFPage(image: picture) else { fatalError("page \(index)") }
    scanned.insert(pdfPage, at: scanned.pageCount)
}
guard scanned.write(to: URL(fileURLWithPath: args[3])) else { fatalError("could not write the scanned copy") }
print("cleared \(cleared) value(s); \(document.pageCount) pages")
