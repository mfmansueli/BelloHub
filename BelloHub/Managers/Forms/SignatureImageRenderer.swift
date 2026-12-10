//
//  SignatureImageRenderer.swift
//  BelloHub
//

import UIKit

/// Draws the client's signature in client mode (F9e-assinar) as the PNG a consent or a form's signature step keeps
/// (`ConsentSignature.drawing`, `FormSignatureAnswer.png`): dark strokes on a clear background, 3:1 like the pad, well
/// under `ConsentSignature.maxDrawingBytes`. "I can't draw" writes her typed name in a handwriting face instead, as
/// the page does. Never written to a file or the photo library.
enum SignatureImageRenderer {
    /// The picture's size in pixels; the pad keeps the same 3:1 shape, so strokes keep their proportions.
    static let size = CGSize(width: 900, height: 300)
    static let aspectRatio: CGFloat = 3

    /// The strokes, in pad units (0 to 1 on each side). Nil when there is nothing to draw or the PNG would be too big.
    static func png(strokes: [[CGPoint]]) -> Data? {
        let drawn = strokes.filter { !$0.isEmpty }
        guard !drawn.isEmpty else { return nil }
        let data = renderer.pngData { context in
            let cg = context.cgContext
            cg.setStrokeColor(UIColor.black.cgColor)
            cg.setLineWidth(6)
            cg.setLineCap(.round)
            cg.setLineJoin(.round)
            for stroke in drawn {
                let points = stroke.map { CGPoint(x: $0.x * size.width, y: $0.y * size.height) }
                guard let first = points.first else { continue }
                cg.move(to: first)
                // A tap is a dot: a line to itself draws the round cap.
                for point in points.dropFirst() { cg.addLine(to: point) }
                if points.count == 1 { cg.addLine(to: first) }
                cg.strokePath()
            }
        }
        return data.count <= ConsentSignature.maxDrawingBytes ? data : nil
    }

    /// Her typed name, centered, in a handwriting face (the system's Snell Roundhand; italics where it is missing).
    static func png(typedName name: String) -> Data? {
        let words = name.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !words.isEmpty else { return nil }
        let data = renderer.pngData { _ in
            let paragraph = NSMutableParagraphStyle()
            paragraph.alignment = .center
            paragraph.lineBreakMode = .byTruncatingTail
            var fontSize: CGFloat = 120
            var attributes = Self.attributes(size: fontSize, paragraph: paragraph)
            while fontSize > 40, (words as NSString).size(withAttributes: attributes).width > size.width - 60 {
                fontSize -= 8
                attributes = Self.attributes(size: fontSize, paragraph: paragraph)
            }
            let height = (words as NSString).size(withAttributes: attributes).height
            let rect = CGRect(x: 30, y: (size.height - height) / 2, width: size.width - 60, height: height)
            (words as NSString).draw(in: rect, withAttributes: attributes)
        }
        return data.count <= ConsentSignature.maxDrawingBytes ? data : nil
    }

    // MARK: - Private

    private static var renderer: UIGraphicsImageRenderer {
        let format = UIGraphicsImageRendererFormat()
        format.scale = 1
        format.opaque = false
        return UIGraphicsImageRenderer(size: size, format: format)
    }

    private static func attributes(size: CGFloat, paragraph: NSParagraphStyle) -> [NSAttributedString.Key: Any] {
        let face = UIFont(name: "SnellRoundhand", size: size) ?? UIFont.italicSystemFont(ofSize: size)
        return [.font: face, .foregroundColor: UIColor.black, .paragraphStyle: paragraph]
    }
}
