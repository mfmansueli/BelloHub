//
//  PhotoPostPreview.swift
//  BelloHub
//

import SwiftUI

/// The post as it will be shared, scaled down; a carousel's two pictures side by side. With the brush on it takes the
/// page's width, so there is room for a finger, and draws.
struct PhotoPostPreview: View {
    let pages: [PostPage]
    let format: PostFormat
    let isBrushOn: Bool
    @Binding var isDrawing: Bool
    let onStroke: (BrushStroke) -> Void

    /// As tall as the approved canvas shows it, and taller to draw on.
    private static let height: CGFloat = 320
    private static let brushHeight: CGFloat = 460

    @Environment(\.locale) private var locale
    @State private var width: CGFloat = 0

    private var scale: CGFloat {
        guard width > 0, !pages.isEmpty else { return 0 }
        let gaps = Spacing.sm * CGFloat(pages.count - 1)
        let room = (width - gaps) / CGFloat(pages.count)
        let height = isBrushOn ? Self.brushHeight : Self.height
        return min(room / format.size.width, height / format.size.height)
    }

    var body: some View {
        HStack(spacing: Spacing.sm) {
            ForEach(pages, id: \.number) { page in
                PhotoPostPreviewPage(
                    page: page, scale: scale, isBrushOn: isBrushOn, isDrawing: $isDrawing, onStroke: onStroke
                )
            }
        }
        .frame(maxWidth: .infinity)
        .onGeometryChange(for: CGFloat.self, of: \.size.width) { width = $0 }
    }
}
