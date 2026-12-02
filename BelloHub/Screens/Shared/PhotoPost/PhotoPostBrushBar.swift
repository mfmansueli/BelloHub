//
//  PhotoPostBrushBar.swift
//  BelloHub
//

import SwiftUI

/// What the brush does, with Undo and Clear.
struct PhotoPostBrushBar: View {
    let canUndo: Bool
    let undo: () -> Void
    let clear: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.sm) {
            StatusLine(text: Text("photoPost.brush.hint"))
                .accessibilityIdentifier("photoPost.brush.hint")
            FittingRow(spacing: Spacing.lg) {
                Button(action: undo) { Text("photoPost.brush.undo") }
                    .accessibilityIdentifier("photoPost.brush.undo")
                Button(action: clear) { Text("photoPost.brush.clear") }
                    .accessibilityIdentifier("photoPost.brush.clear")
            }
            .buttonStyle(.belloTertiary)
            .disabled(!canUndo)
        }
    }
}
