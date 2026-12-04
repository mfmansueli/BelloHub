//
//  ClientBarName.swift
//  BelloHub
//

import SwiftUI

/// The client in the bar once the top of a page has left the screen (C8): the small face and the name.
struct ClientBarName: View {
    let client: Client
    let identifier: String
    /// Smaller where a second line shares the bar (the visit form's alert).
    var faceSize: CGFloat = 28

    var body: some View {
        HStack(spacing: Spacing.sm) {
            PhotoAvatar(name: client.name, ownerID: client.id, size: faceSize)
                .fixedAvatarText()
                .accessibilityHidden(true)
            Text(verbatim: client.name)
                .font(Typography.barName)
                .foregroundStyle(Palette.ink)
                .lineLimit(1)
                .accessibilityAddTraits(.isHeader)
        }
        .accessibilityIdentifier(identifier)
    }
}

#if DEBUG
#Preview {
    ClientBarName(client: Client(name: "Marina Costa", createdAt: Date()), identifier: "preview")
}
#endif
