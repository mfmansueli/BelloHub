//
//  ClientBarHeader.swift
//  BelloHub
//

import SwiftUI

/// The client a screen is about, in its system bar (D172, D175): her small face and name, and under them what to be
/// careful about in coral, one line cut at the end. "Register visit" shows it from the start; the client record shows
/// it once its top has folded away. The allergy never leaves the screen, and the page keeps the room a big header
/// would take (canvases registrar-compacto-2026-12, ficha-abas-2026-12). VoiceOver reads the whole alert; a touch
/// opens About (read only over a visit draft, the About tab on the record).
struct ClientBarHeader: View {
    let client: Client
    /// The allergies and sensitivities; nil when there are none.
    let alert: String?
    /// On the button; the name inside it carries `<identifier>.name`.
    let identifier: String
    /// What a touch opens, for VoiceOver.
    let hint: LocalizedStringKey
    let onOpen: () -> Void

    @Environment(\.locale) private var locale

    private static let face: CGFloat = 24

    var body: some View {
        Button(action: onOpen) {
            VStack(spacing: 0) {
                ClientBarName(client: client, identifier: "\(identifier).name", faceSize: Self.face)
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
        .accessibilityHint(Text(hint))
        .accessibilityShowsLargeContentViewer {
            Text(verbatim: [client.name, alert].compactMap { $0 }.joined(separator: "\n"))
        }
        .accessibilityIdentifier(identifier)
    }

    private func alertLine(_ alert: String) -> some View {
        HStack(spacing: Spacing.xxs) {
            Image(icon: .alert).iconFont(11, weight: .semibold)
            // Spoken too: the system still exposes this text inside the combined button, isolates and " · " included.
            Text(spoken: alert, locale: locale).lineLimit(1).truncationMode(.tail)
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
                    ClientBarHeader(
                        client: Client(name: "Ana Costa", createdAt: Date()), alert: "Allergies: fragrance, latex",
                        identifier: "preview.navClient", hint: "clientRecord.about.readOnly"
                    ) {}
                }
            }
            .navigationBarTitleDisplayMode(.inline)
    }
}
#endif
