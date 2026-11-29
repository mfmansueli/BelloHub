//
//  SnapshotImages.swift
//  BelloHubTests
//

import Foundation
import UIKit

/// The snapshot harness's pictures, under `build/snapshots/<Component>/` in the checkout (never in a result bundle):
/// one PNG per finding, with its texts boxed in red, and with `BELLO_SNAPSHOT_SHEETS=1` one review sheet per
/// component. A component's folder is emptied when its sweep starts, so what is there is the last run's.
@MainActor
enum SnapshotImages {
    /// `build/snapshots` of the checkout this file was compiled from (the simulator reads and writes the Mac's disk).
    static let root: URL = URL(filePath: #filePath)
        .deletingLastPathComponent()
        .deletingLastPathComponent()
        .deletingLastPathComponent()
        .deletingLastPathComponent()
        .appending(path: "build/snapshots", directoryHint: .isDirectory)

    static func directory(_ component: String) -> URL {
        root.appending(path: component, directoryHint: .isDirectory)
    }

    static func reset(_ component: String) {
        try? FileManager.default.removeItem(at: directory(component))
    }

    /// The drawing with `rects` (component coordinates) outlined in red.
    static func writeFinding(_ capture: SnapshotRenderer.Capture, rects: [CGRect], to url: URL) -> URL? {
        guard let image = capture.image else { return nil }
        let size = CGSize(width: image.width, height: image.height)
        let format = UIGraphicsImageRendererFormat()
        format.scale = 1
        let png = UIGraphicsImageRenderer(size: size, format: format).pngData { context in
            UIImage(cgImage: image).draw(in: CGRect(origin: .zero, size: size))
            context.cgContext.setStrokeColor(UIColor.systemRed.cgColor)
            context.cgContext.setLineWidth(2)
            for rect in rects where !rect.isNull {
                let box = rect.offsetBy(dx: capture.origin.x, dy: capture.origin.y)
                    .applying(CGAffineTransform(scaleX: capture.scale, y: capture.scale))
                    .insetBy(dx: -2, dy: -2)
                context.cgContext.stroke(box)
            }
        }
        return write(png, to: url)
    }

    /// The cells side by side, `columns` to a row, each under its label.
    static func writeSheet(_ cells: [(label: String, image: CGImage)], columns: Int, to url: URL) -> URL? {
        guard !cells.isEmpty else { return nil }
        let labelHeight: CGFloat = 28
        let gap: CGFloat = 16
        let cellWidth = CGFloat(cells.map(\.image.width).max() ?? 0)
        let rows = stride(from: 0, to: cells.count, by: columns).map {
            Array(cells[$0..<min($0 + columns, cells.count)])
        }
        let rowHeights = rows.map { row in CGFloat(row.map(\.image.height).max() ?? 0) + labelHeight }
        let size = CGSize(
            width: CGFloat(min(columns, cells.count)) * (cellWidth + gap) + gap,
            height: rowHeights.reduce(gap) { $0 + $1 + gap }
        )
        let format = UIGraphicsImageRendererFormat()
        format.scale = 1
        let attributes: [NSAttributedString.Key: Any] = [
            .font: UIFont.monospacedSystemFont(ofSize: 14, weight: .semibold), .foregroundColor: UIColor.black
        ]
        let png = UIGraphicsImageRenderer(size: size, format: format).pngData { context in
            UIColor(white: 0.85, alpha: 1).setFill()
            context.fill(CGRect(origin: .zero, size: size))
            var top = gap
            for (row, height) in zip(rows, rowHeights) {
                for (column, cell) in row.enumerated() {
                    let left = gap + CGFloat(column) * (cellWidth + gap)
                    (cell.label as NSString).draw(at: CGPoint(x: left, y: top + 4), withAttributes: attributes)
                    let frame = CGRect(
                        x: left, y: top + labelHeight,
                        width: CGFloat(cell.image.width), height: CGFloat(cell.image.height)
                    )
                    UIImage(cgImage: cell.image).draw(in: frame)
                }
                top += height + gap
            }
        }
        return write(png, to: url)
    }

    private static func write(_ png: Data, to url: URL) -> URL? {
        do {
            try FileManager.default.createDirectory(
                at: url.deletingLastPathComponent(), withIntermediateDirectories: true
            )
            try png.write(to: url)
            return url
        } catch {
            return nil
        }
    }
}
