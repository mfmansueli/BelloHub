//
//  SignaturePad.swift
//  BelloHub
//

import SwiftUI

/// The paper the client signs on (F9e-assinar): light in light and dark mode (`SignaturePalette`), 3:1 like the kept
/// picture, a line to sign on with her name under it. One finger draws; it is never inside a scroll, so nothing else
/// moves while she signs. VoiceOver reads it as the signature area, Empty or Signed; "I can't draw" is the way for
/// whoever cannot draw.
struct SignaturePad: View {
    @Binding var strokes: SignatureStrokes
    /// The name under the line; empty shows none.
    let caption: String
    let onActivity: () -> Void
    @State private var isDrawing = false

    private let shape = RoundedRectangle(cornerRadius: Radius.card, style: .continuous)

    var body: some View {
        GeometryReader { proxy in
            let size = proxy.size
            ZStack {
                SignaturePalette.paper
                Path { line in
                    line.move(to: CGPoint(x: Spacing.lg, y: size.height * 0.72))
                    line.addLine(to: CGPoint(x: size.width - Spacing.lg, y: size.height * 0.72))
                }
                .stroke(SignaturePalette.guide, lineWidth: 1)
                if strokes.strokes.isEmpty {
                    Text("clientMode.signature.hint")
                        .font(Typography.meta)
                        .foregroundStyle(SignaturePalette.caption)
                        .position(x: size.width / 2, y: size.height * 0.4)
                }
                if !caption.isEmpty {
                    Text(verbatim: caption)
                        .font(Typography.meta)
                        .foregroundStyle(SignaturePalette.caption)
                        .lineLimit(1)
                        .position(x: size.width / 2, y: size.height * 0.84)
                }
                strokes.path(in: size)
                    .stroke(SignaturePalette.ink, style: StrokeStyle(lineWidth: 3, lineCap: .round, lineJoin: .round))
            }
            .contentShape(Rectangle())
            .gesture(
                DragGesture(minimumDistance: 0)
                    .onChanged { value in
                        strokes.add(value.location, in: size, startsStroke: !isDrawing)
                        isDrawing = true
                        onActivity()
                    }
                    .onEnded { _ in isDrawing = false }
            )
        }
        .aspectRatio(SignatureImageRenderer.aspectRatio, contentMode: .fit)
        .clipShape(shape)
        .overlay { shape.strokeBorder(SignaturePalette.guide, lineWidth: 1) }
        .accessibilityElement()
        .accessibilityLabel(Text("clientMode.signature.pad"))
        .accessibilityValue(Text(strokes.hasInk ? "clientMode.signature.pad.signed" : "clientMode.signature.pad.empty"))
        .accessibilityHint(Text("clientMode.signature.pad.hint"))
        .accessibilityIdentifier("clientMode.signature.pad")
    }
}
