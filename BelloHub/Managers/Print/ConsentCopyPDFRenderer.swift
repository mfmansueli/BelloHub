//
//  ConsentCopyPDFRenderer.swift
//  BelloHub
//

import CoreText
import UIKit

/// The signed copy of a consent (D188 12.4, F17) as a PDF, drawn on the iPhone with UIKit (nothing leaves it): the
/// first page has who signed, how, when, the text code, the ticks (image use, initials), the signature and the selfie;
/// the words signed, then her image-use words, follow on as many pages as they need. It is shown, shared and printed
/// (`DocumentPrinting`) as it is. System fonts, so every script the app ships renders; right-to-left text is laid out
/// by Core Text.
struct ConsentCopyPDFRenderer: Sendable {
    private static let page = CGRect(x: 0, y: 0, width: 595, height: 842) // A4 at 72 dpi
    private static let margin: CGFloat = 48
    /// A paper is light and its type a fixed size: the system colors and text styles would follow her iPhone (dark
    /// mode drew white words on the white page, F17 #3, and a large text size would grow the paper's type).
    static var paperTraits: UITraitCollection {
        UITraitCollection(userInterfaceStyle: .light).modifyingTraits { traits in
            traits.preferredContentSizeCategory = .large
        }
    }

    /// A system color as it reads on paper, whatever the iPhone's appearance.
    static func ink(_ color: UIColor) -> UIColor { color.resolvedColor(with: paperTraits) }

    func render(_ copy: ConsentCopy) -> Data {
        let renderer = UIGraphicsPDFRenderer(bounds: Self.page, format: Self.format(for: copy))
        return renderer.pdfData { context in
            context.beginPage()
            var cursor = Self.margin
            cursor = draw(copy.title, style: .title2, bold: true, at: cursor)
            cursor = draw(copy.subtitle, style: .subheadline, color: .secondaryLabel, at: cursor)
            cursor += 12
            cursor = draw(copy.source, style: .headline, at: cursor)
            for line in copy.lines {
                cursor = draw(line.label, style: .footnote, color: .secondaryLabel, at: cursor, gap: 2)
                cursor = draw(line.value, style: .body, at: cursor)
            }
            cursor = draw(copy.agreement, style: .body, at: cursor)
            for choice in copy.choices {
                cursor = draw(choice, style: .body, at: cursor)
            }
            cursor += 8
            cursor = drawImage(copy.signature, label: copy.signatureLabel, maxHeight: 120, at: cursor)
            if let selfie = copy.selfie {
                cursor = drawImage(selfie, label: copy.selfieLabel, maxHeight: 220, at: cursor)
            }
            _ = draw(copy.footer, style: .caption1, color: .secondaryLabel, at: max(cursor, Self.page.height - 96))
            drawText(of: copy, in: context)
        }
    }

    // MARK: - Pages

    private static func format(for copy: ConsentCopy) -> UIGraphicsPDFRendererFormat {
        let format = UIGraphicsPDFRendererFormat()
        // No author or creator: the file says nothing about her or the client beyond what is printed.
        format.documentInfo = [kCGPDFContextTitle as String: copy.title]
        return format
    }

    private var width: CGFloat { Self.page.width - 2 * Self.margin }

    /// The words signed, flowing over new pages.
    private func drawText(of copy: ConsentCopy, in context: UIGraphicsPDFRendererContext) {
        let body = NSMutableAttributedString(attributedString: attributed(copy.textHeading, style: .headline))
        body.append(NSAttributedString(string: "\n\n"))
        let words = copy.text ?? copy.missingText
        body.append(attributed(words, style: .body, color: copy.text == nil ? .secondaryLabel : .label))
        if let imageUse = copy.imageUseText {
            body.append(NSAttributedString(string: "\n\n"))
            body.append(attributed(copy.imageUseHeading, style: .headline))
            body.append(NSAttributedString(string: "\n\n"))
            body.append(attributed(imageUse, style: .body))
        }
        let framesetter = CTFramesetterCreateWithAttributedString(body)
        let frameRect = CGRect(x: Self.margin, y: Self.margin, width: width, height: Self.page.height - 2 * Self.margin)
        var start = 0
        repeat {
            context.beginPage()
            let cg = context.cgContext
            cg.saveGState()
            // Core Text draws bottom-up: flip the page for it.
            cg.translateBy(x: 0, y: Self.page.height)
            cg.scaleBy(x: 1, y: -1)
            let flipped = CGRect(
                x: frameRect.minX, y: Self.page.height - frameRect.maxY,
                width: frameRect.width, height: frameRect.height
            )
            let frame = CTFramesetterCreateFrame(
                framesetter, CFRange(location: start, length: 0), CGPath(rect: flipped, transform: nil), nil
            )
            CTFrameDraw(frame, cg)
            cg.restoreGState()
            let shown = CTFrameGetVisibleStringRange(frame).length
            guard shown > 0 else { break }
            start += shown
        } while start < body.length
    }

    // MARK: - Drawing

    private func attributed(
        _ text: String, style: UIFont.TextStyle, bold: Bool = false, color: UIColor = .label
    ) -> NSAttributedString {
        var font = UIFont.preferredFont(forTextStyle: style, compatibleWith: Self.paperTraits)
        if bold, let descriptor = font.fontDescriptor.withSymbolicTraits(.traitBold) {
            font = UIFont(descriptor: descriptor, size: font.pointSize)
        }
        let paragraph = NSMutableParagraphStyle()
        paragraph.baseWritingDirection = .natural
        paragraph.alignment = .natural
        return NSAttributedString(string: text, attributes: [
            .font: font, .foregroundColor: Self.ink(color), .paragraphStyle: paragraph
        ])
    }

    /// Draws one block of words and returns where the next starts.
    private func draw(
        _ text: String, style: UIFont.TextStyle, bold: Bool = false, color: UIColor = .label, at top: CGFloat,
        gap: CGFloat = 10
    ) -> CGFloat {
        let words = attributed(text, style: style, bold: bold, color: color)
        let bounds = words.boundingRect(
            with: CGSize(width: width, height: .greatestFiniteMagnitude), options: [.usesLineFragmentOrigin],
            context: nil
        )
        words.draw(with: CGRect(x: Self.margin, y: top, width: width, height: ceil(bounds.height)),
                   options: [.usesLineFragmentOrigin], context: nil)
        return top + ceil(bounds.height) + gap
    }

    /// The signature or the selfie under its label, kept to its proportions.
    private func drawImage(_ data: Data, label: String, maxHeight: CGFloat, at top: CGFloat) -> CGFloat {
        var cursor = draw(label, style: .footnote, color: .secondaryLabel, at: top, gap: 4)
        guard let image = UIImage(data: data), image.size.width > 0, image.size.height > 0 else { return cursor }
        let scale = min(width / image.size.width, maxHeight / image.size.height, 1)
        let size = CGSize(width: image.size.width * scale, height: image.size.height * scale)
        image.draw(in: CGRect(origin: CGPoint(x: Self.margin, y: cursor), size: size))
        cursor += size.height + 14
        return cursor
    }
}
