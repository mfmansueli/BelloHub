//
//  VisitNavClient.swift
//  BelloHub
//

import SwiftUI

/// Who the visit is for, in the bar of "Register visit" (D172): her small face and name, and under them what to be
/// careful about in coral, one line cut at the end. It replaces the big header and the thin one that came while
/// scrolling, so the allergy never leaves the screen and the choices get the room (canvas registrar-compacto-2026-12).
/// VoiceOver reads the whole alert; a touch opens About, read only, over the draft.
struct VisitNavClient: View {
    let client: Client
    /// The allergies and sensitivities; nil when there are none.
    let alert: String?
    let onOpen: () -> Void

    @Environment(\.locale) private var locale

    private static let face: CGFloat = 24

    var body: some View {
        Button(action: onOpen) {
            VStack(spacing: 0) {
                ClientBarName(client: client, identifier: "visitForm.navClient.name", faceSize: Self.face)
                if let alert { alertLine(alert) }
            }
            .frame(minHeight: Spacing.touchTarget)
            .contentShape(Rectangle())
        }
        .buttonStyle(.belloRow)
        // The bar keeps its height: past this size the words would leave it. The large content viewer shows them.
        .dynamicTypeSize(...DynamicTypeSize.xxxLarge)
        .accessibilityElement(children: .combine)
        .accessibilityLabel(Text(verbatim: SpokenLabel.join([client.name, alert], locale: locale)))
        .accessibilityHint(Text("clientRecord.about.readOnly"))
        .accessibilityShowsLargeContentViewer {
            Text(verbatim: [client.name, alert].compactMap { $0 }.joined(separator: "\n"))
        }
        .accessibilityIdentifier("visitForm.navClient")
    }

    private func alertLine(_ alert: String) -> some View {
        HStack(spacing: Spacing.xxs) {
            Image(icon: .alert).iconFont(11, weight: .semibold)
            Text(verbatim: alert).lineLimit(1).truncationMode(.tail)
        }
        .font(Typography.footnoteStrong)
        .foregroundStyle(Palette.coralText)
    }
}

#if DEBUG
#Preview {
    NavigationStack {
        Color.clear
            .toolbar {
                ToolbarItem(placement: .principal) {
                    VisitNavClient(
                        client: Client(name: "Ana Costa", createdAt: Date()), alert: "Allergies: fragrance, latex"
                    ) {}
                }
            }
            .navigationBarTitleDisplayMode(.inline)
    }
}
#endif
