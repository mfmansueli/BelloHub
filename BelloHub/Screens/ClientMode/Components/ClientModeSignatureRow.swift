//
//  ClientModeSignatureRow.swift
//  BelloHub
//

import SwiftUI

/// "Signature and selfie" on a consent (F9e) or "Signature" on a form's step: a row that opens the signature on its own
/// screen, never a pad inside the scroll (D240: a finger scrolling must not draw). Once done, the drawing and the
/// selfie show as thumbnails, each with its own Redo.
struct ClientModeSignatureRow: View {
    let drawing: Data?
    let selfie: Data?
    let asksSelfie: Bool
    let onSign: () -> Void
    let onRedoSelfie: () -> Void

    var body: some View {
        if let drawing {
            done(drawing)
        } else {
            Button(action: onSign) {
                ListRowContent(
                    title: Text(asksSelfie ? "clientMode.signature.withSelfie" : "clientMode.signature.title"),
                    accessories: [.chevron]
                ) {
                    IconTile(icon: .signature, area: .forms)
                } details: {
                    Text(asksSelfie ? "clientMode.signature.tapWithSelfie" : "clientMode.signature.tap")
                }
                .padding(Spacing.md)
                .frame(maxWidth: .infinity, minHeight: Spacing.touchTarget, alignment: .leading)
                .contentShape(Rectangle())
            }
            .buttonStyle(.belloRow)
            .belloCard()
            .accessibilityElement(children: .combine)
            .accessibilityIdentifier("clientMode.signature.open")
        }
    }

    private func done(_ drawing: Data) -> some View {
        HStack(alignment: .top, spacing: Spacing.md) {
            thumbnail(drawing, isSignature: true)
            if asksSelfie, let selfie {
                thumbnail(selfie, isSignature: false)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    /// The signature on its paper, whole, or the selfie, cropped; each with its own Redo.
    private func thumbnail(_ data: Data, isSignature fit: Bool) -> some View {
        let identifier = fit ? "clientMode.signature" : "clientMode.selfie"
        let label: LocalizedStringKey = fit ? "clientMode.signature.thumbnail" : "clientMode.selfie.thumbnail"
        let redoLabel: LocalizedStringKey = fit ? "clientMode.redo.signature" : "clientMode.redo.selfie"
        let redo = fit ? onSign : onRedoSelfie
        return VStack(alignment: .leading, spacing: Spacing.xs) {
            DataImage(data: data, contentMode: fit ? .fit : .fill)
                .frame(width: fit ? 150 : 96, height: 96)
                .background(SignaturePalette.paper)
                .clipShape(RoundedRectangle(cornerRadius: Radius.input, style: .continuous))
                .contrastEdge(RoundedRectangle(cornerRadius: Radius.input, style: .continuous))
                .accessibilityLabel(Text(label))
                .accessibilityIdentifier("\(identifier).thumbnail")
            Button(action: redo) { Text("clientMode.redo").frame(minHeight: Spacing.touchTarget) }
                .buttonStyle(.belloLink)
                .accessibilityLabel(Text(redoLabel))
                .accessibilityIdentifier("\(identifier).redo")
        }
    }
}
