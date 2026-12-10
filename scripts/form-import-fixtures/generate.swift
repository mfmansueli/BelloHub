// Usage: swift scripts/form-import-fixtures/generate.swift <spec.json> <out.pdf> [--fillable] [--image out.png]
//
// Draws one synthetic form of the form-import corpus (docs/plans/form-import-fidelity-2026-12.md) from a small spec, as
// a printed form would look: a title, headings in bold, numbered questions, boxes before options, fill-in lines and
// answer boxes, tables, two columns, a footer on every page. With --fillable the answer areas become AcroForm fields
// (text, checkbox, radio, signature), like a PDF made in an editor. With --image the first page is also saved as a
// picture (the "photographed page" of the OCR path). macOS only (AppKit); the app never runs this.
import AppKit
import PDFKit

struct Item: Decodable {
    var t: String
    var text: String?
    var options: [String]?
    var field: String?
    var radio: Bool?
    var name: String?
    var columns: [String]?
    var rows: [String]?
    var boxes: Bool?
    var inline: Bool?
}

struct Spec: Decodable {
    var title: String?
    var footer: String?
    var header: String?
    var rtl: Bool?
    var columns: Int?
    var detailsLabel: String?
    var items: [Item]
}

let args = CommandLine.arguments
guard args.count >= 3 else { fatalError("usage: generate.swift <spec.json> <out.pdf> [--fillable] [--image out.png]") }
let spec = try JSONDecoder().decode(Spec.self, from: Data(contentsOf: URL(fileURLWithPath: args[1])))
let outURL = URL(fileURLWithPath: args[2])
let fillable = args.contains("--fillable")
let imageOut: String? = args.firstIndex(of: "--image").map { args[$0 + 1] }

let pageSize = CGSize(width: 595, height: 842)
let margin: CGFloat = 48
let rtl = spec.rtl ?? false
let columnCount = spec.columns ?? 1
let gutter: CGFloat = 24
let columnWidth = (pageSize.width - 2 * margin - CGFloat(columnCount - 1) * gutter) / CGFloat(columnCount)

struct PendingWidget { var page: Int; var rect: CGRect; var kind: String; var name: String; var multiline: Bool }
var widgets: [PendingWidget] = []

let data = NSMutableData()
var mediaBox = CGRect(origin: .zero, size: pageSize)
let consumer = CGDataConsumer(data: data as CFMutableData)!
let context = CGContext(consumer: consumer, mediaBox: &mediaBox, nil)!
var pageIndex = -1
var column = 0
var y: CGFloat = 0 // distance from the top
var fieldCounter = 0

func font(_ size: CGFloat, bold: Bool = false) -> NSFont {
    bold ? NSFont.boldSystemFont(ofSize: size) : NSFont.systemFont(ofSize: size)
}

func attributes(_ size: CGFloat, bold: Bool = false) -> [NSAttributedString.Key: Any] {
    let style = NSMutableParagraphStyle()
    style.alignment = rtl ? .right : .left
    style.baseWritingDirection = rtl ? .rightToLeft : .leftToRight
    style.lineBreakMode = .byWordWrapping
    return [.font: font(size, bold: bold), .foregroundColor: NSColor.black, .paragraphStyle: style]
}

func columnX() -> CGFloat {
    let index = rtl ? (columnCount - 1 - column) : column
    return margin + CGFloat(index) * (columnWidth + gutter)
}

func beginPage() {
    if pageIndex >= 0 { endPage() }
    pageIndex += 1
    context.beginPDFPage(nil)
    NSGraphicsContext.current = NSGraphicsContext(cgContext: context, flipped: false)
    column = 0
    y = margin
    if let header = spec.header {
        draw(header, size: 8, x: margin, width: pageSize.width - 2 * margin, top: 22)
    }
}

func endPage() {
    if let footer = spec.footer {
        let text = footer.replacingOccurrences(of: "{n}", with: String(pageIndex + 1))
        draw(text, size: 8, x: margin, width: pageSize.width - 2 * margin, top: pageSize.height - 30)
    }
    context.endPDFPage()
}

/// Draws text with its top at `top` (from the page's top); returns its height.
@discardableResult
func draw(_ text: String, size: CGFloat, bold: Bool = false, x: CGFloat, width: CGFloat, top: CGFloat) -> CGFloat {
    let string = NSAttributedString(string: text, attributes: attributes(size, bold: bold))
    let bounds = string.boundingRect(with: CGSize(width: width, height: 10_000), options: [.usesLineFragmentOrigin])
    let height = ceil(bounds.height)
    string.draw(with: CGRect(x: x, y: pageSize.height - top - height, width: width, height: height),
                options: [.usesLineFragmentOrigin])
    return height
}

func ensureRoom(_ height: CGFloat) {
    if y + height > pageSize.height - margin - 20 {
        if column + 1 < columnCount {
            column += 1
            y = columnTop
        } else {
            beginPage()
            columnTop = margin
        }
    }
}

var columnTop: CGFloat = margin

func strokeBox(_ rect: CGRect) {
    context.setStrokeColor(NSColor.black.cgColor)
    context.setLineWidth(0.8)
    context.stroke(CGRect(x: rect.minX, y: pageSize.height - rect.maxY, width: rect.width, height: rect.height))
}

func underline(x: CGFloat, width: CGFloat, top: CGFloat) {
    context.setStrokeColor(NSColor.black.cgColor)
    context.setLineWidth(0.6)
    context.move(to: CGPoint(x: x, y: pageSize.height - top))
    context.addLine(to: CGPoint(x: x + width, y: pageSize.height - top))
    context.strokePath()
}

func nextName(_ base: String? = nil) -> String {
    fieldCounter += 1
    return base ?? "field_\(fieldCounter)"
}

/// An answer area under a question: a line, a box or a tall box. Fillable forms get a text field over it.
func answerArea(_ kind: String, name: String) {
    let x = columnX()
    switch kind {
    case "line":
        ensureRoom(20)
        underline(x: x, width: columnWidth, top: y + 16)
        if fillable { widgets.append(PendingWidget(page: pageIndex, rect: CGRect(x: x, y: y + 2, width: columnWidth, height: 14), kind: "text", name: name, multiline: false)) }
        y += 22
    case "box", "tall":
        let height: CGFloat = kind == "box" ? 34 : 66
        ensureRoom(height + 6)
        let rect = CGRect(x: x, y: y + 2, width: columnWidth, height: height)
        if !fillable { strokeBox(rect) }
        if fillable { widgets.append(PendingWidget(page: pageIndex, rect: rect, kind: "text", name: name, multiline: true)) }
        y += height + 8
    case "signature":
        ensureRoom(44)
        let rect = CGRect(x: x, y: y + 2, width: min(260, columnWidth), height: 36)
        if fillable {
            widgets.append(PendingWidget(page: pageIndex, rect: rect, kind: "signature", name: name, multiline: false))
        }
        underline(x: x, width: min(260, columnWidth), top: y + 38)
        y += 46
    default:
        break
    }
}

/// Options in a row (or several rows), each after a box. Fillable forms get a checkbox (or radio) per option.
func optionRows(_ options: [String], name: String, radio: Bool) {
    // Two to a row in a narrow column, so an option never wraps under its own box.
    let perRow = columnWidth < 300 ? 2 : 4
    let x0 = columnX()
    let cell = columnWidth / CGFloat(perRow)
    for (index, option) in options.enumerated() {
        let rowIndex = index % perRow
        if rowIndex == 0 { ensureRoom(16) }
        let x = rtl ? x0 + columnWidth - CGFloat(rowIndex + 1) * cell : x0 + CGFloat(rowIndex) * cell
        let box = CGRect(x: x, y: y + 3, width: 9, height: 9)
        if fillable {
            widgets.append(PendingWidget(page: pageIndex, rect: box, kind: radio ? "radio" : "checkbox", name: "\(name)_opcao_\(index + 1)", multiline: false))
            draw(option, size: 10, x: x + 14, width: cell - 16, top: y)
        } else {
            draw("☐ " + option, size: 10, x: x, width: cell - 4, top: y)
        }
        if rowIndex == perRow - 1 || index == options.count - 1 { y += 15 }
    }
    y += 3
}

beginPage()
if let title = spec.title {
    let height = draw(title, size: 16, bold: true, x: margin, width: pageSize.width - 2 * margin, top: y)
    y += height + 10
    columnTop = y
}

for item in spec.items {
    let x = columnX()
    switch item.t {
    case "pagebreak":
        beginPage()
        columnTop = margin
    case "column":
        column = min(column + 1, columnCount - 1)
        y = columnTop
    case "h", "h2":
        let size: CGFloat = item.t == "h" ? 13 : 11.5
        ensureRoom(40)
        y += 6
        y += draw(item.text ?? "", size: size, bold: true, x: x, width: columnWidth, top: y) + 6
    case "p":
        let height = draw(item.text ?? "", size: 10, x: x, width: columnWidth, top: y)
        ensureRoom(height)
        y += height + 6
    case "q":
        let name = nextName(item.name)
        var text = item.text ?? ""
        if item.inline == true, let options = item.options {
            text += "  " + options.map { "☐ " + $0 }.joined(separator: "  ")
        }
        let probe = NSAttributedString(string: text, attributes: attributes(10.5))
        let height = ceil(probe.boundingRect(with: CGSize(width: columnWidth, height: 10_000), options: [.usesLineFragmentOrigin]).height)
        ensureRoom(height + 4)
        y += draw(text, size: 10.5, x: columnX(), width: columnWidth, top: y) + 4
        if let options = item.options, item.inline != true {
            optionRows(options, name: name, radio: item.radio ?? false)
        }
        if let field = item.field {
            if field == "details" {
                ensureRoom(20)
                draw(spec.detailsLabel ?? "Detalhes:", size: 10, x: columnX(), width: 60, top: y)
                underline(x: columnX() + 60, width: columnWidth - 60, top: y + 13)
                if fillable { widgets.append(PendingWidget(page: pageIndex, rect: CGRect(x: columnX() + 60, y: y, width: columnWidth - 60, height: 14), kind: "text", name: name + "_detalhes", multiline: true)) }
                y += 20
            } else {
                answerArea(field, name: name)
            }
        }
        y += 4
    case "label":
        // "Date: ________" on one line, the blank drawn after the words.
        let name = nextName(item.name)
        ensureRoom(20)
        let label = item.text ?? ""
        let width = NSAttributedString(string: label, attributes: attributes(10.5)).size().width + 6
        draw(label, size: 10.5, x: columnX(), width: columnWidth, top: y)
        let lineX = rtl ? columnX() : columnX() + width
        let lineWidth = min(220, columnWidth - width)
        underline(x: lineX, width: lineWidth, top: y + 13)
        if fillable {
            let kind = item.field == "signature" ? "signature" : "text"
            widgets.append(PendingWidget(page: pageIndex, rect: CGRect(x: lineX, y: y - (kind == "signature" ? 20 : 0), width: lineWidth, height: kind == "signature" ? 34 : 14), kind: kind, name: name, multiline: false))
        }
        y += 24
    case "table":
        // One row per condition with the same boxes after it ("Diabetes ☐ Sim ☐ Não").
        let options = item.options ?? []
        for row in item.rows ?? [] {
            ensureRoom(16)
            draw(row, size: 10.5, x: columnX(), width: columnWidth * 0.55, top: y)
            var ox = columnX() + columnWidth * 0.6
            for option in options {
                draw("☐ " + option, size: 10.5, x: ox, width: 70, top: y)
                ox += 70
            }
            y += 17
        }
        y += 4
    case "grid":
        // Rows by the same column headings, a box in each cell.
        let columns = item.columns ?? []
        let labelWidth = columnWidth * 0.45
        let cell = (columnWidth - labelWidth) / CGFloat(max(columns.count, 1))
        ensureRoom(18)
        for (index, heading) in columns.enumerated() {
            draw(heading, size: 9.5, bold: true, x: columnX() + labelWidth + CGFloat(index) * cell, width: cell, top: y)
        }
        y += 16
        for row in item.rows ?? [] {
            ensureRoom(16)
            draw(row, size: 10.5, x: columnX(), width: labelWidth, top: y)
            for index in columns.indices {
                draw("☐", size: 10.5, x: columnX() + labelWidth + CGFloat(index) * cell + cell / 2 - 4, width: 14, top: y)
            }
            y += 17
        }
        y += 4
    case "scale":
        // "0 1 2 … 10" under a question, each number with a box.
        ensureRoom(18)
        let numbers = item.options ?? []
        let cell = columnWidth / CGFloat(max(numbers.count, 1))
        for (index, number) in numbers.enumerated() {
            draw(number, size: 10.5, x: columnX() + CGFloat(index) * cell, width: cell, top: y)
        }
        y += 20
    case "diagram":
        ensureRoom(170)
        let center = CGPoint(x: columnX() + columnWidth / 2, y: pageSize.height - y - 80)
        context.setStrokeColor(NSColor.black.cgColor)
        context.setLineWidth(1)
        context.strokeEllipse(in: CGRect(x: center.x - 18, y: center.y + 40, width: 36, height: 36))
        context.stroke(CGRect(x: center.x - 30, y: center.y - 50, width: 60, height: 88))
        context.stroke(CGRect(x: center.x - 52, y: center.y - 20, width: 20, height: 56))
        context.stroke(CGRect(x: center.x + 32, y: center.y - 20, width: 20, height: 56))
        y += 170
    default:
        fatalError("unknown item \(item.t)")
    }
}
endPage()
context.closePDF()

guard let document = PDFDocument(data: data as Data) else { fatalError("no document") }
if fillable {
    for widget in widgets {
        guard let page = document.page(at: widget.page) else { continue }
        let rect = CGRect(x: widget.rect.minX, y: pageSize.height - widget.rect.maxY, width: widget.rect.width, height: widget.rect.height)
        let annotation = PDFAnnotation(bounds: rect, forType: .widget, withProperties: nil)
        switch widget.kind {
        case "text":
            annotation.widgetFieldType = .text
            annotation.isMultiline = widget.multiline
            annotation.backgroundColor = NSColor(white: 0.95, alpha: 1)
        case "checkbox":
            annotation.widgetFieldType = .button
            annotation.widgetControlType = .checkBoxControl
            annotation.border = PDFBorder()
        case "radio":
            annotation.widgetFieldType = .button
            annotation.widgetControlType = .radioButtonControl
            annotation.buttonWidgetStateString = widget.name
            annotation.border = PDFBorder()
        case "signature":
            annotation.widgetFieldType = .signature
        default:
            break
        }
        annotation.fieldName = widget.kind == "radio" ? String(widget.name.split(separator: "_opcao_").first ?? "") : widget.name
        page.addAnnotation(annotation)
    }
}
guard document.write(to: outURL) else { fatalError("could not write \(outURL.path)") }

if let imageOut, let page = document.page(at: 0) {
    let scale: CGFloat = 2
    let image = page.thumbnail(of: CGSize(width: pageSize.width * scale, height: pageSize.height * scale), for: .mediaBox)
    guard let tiff = image.tiffRepresentation, let bitmap = NSBitmapImageRep(data: tiff),
          let png = bitmap.representation(using: .png, properties: [:]) else { fatalError("no image") }
    try png.write(to: URL(fileURLWithPath: imageOut))
}
print("wrote \(outURL.lastPathComponent): \(document.pageCount) page(s), \(widgets.count) field(s)")
