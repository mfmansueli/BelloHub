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
            thumbnail(
                data: drawing, label: "clientMode.signature.thumbnail", redoLabel: "clientMode.redo.signature",
                identifier: "clientMode.signature", fit: true, redo: onSign
            )
            if asksSelfie, let selfie {
                thumbnail(
                    data: selfie, label: "clientMode.selfie.thumbnail", redoLabel: "clientMode.redo.selfie",
                    identifier: "clientMode.selfie", fit: false, redo: onRedoSelfie
                )
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private func thumbnail(
        data: Data, label: LocalizedStringKey, redoLabel: LocalizedStringKey, identifier: String, fit: Bool,
        redo: @escaping () -> Void
    ) -> some View {
        VStack(alignment: .leading, spacing: Spacing.xs) {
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
