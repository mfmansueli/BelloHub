//
//  SetupPreviewRow.swift
//  BelloHub
//

#if DEBUG
import SwiftUI

/// The row that opens `SetupPreviewView`, at the end of Account. Its words are not in the String Catalog on purpose:
/// it never ships, and no one but the team reads it.
struct SetupPreviewRow: View {
    @State private var isPresented = false

    var body: some View {
        ListCard(dividerInset: 72) {
            Button { isPresented = true } label: {
                SettingsRow(
                    icon: .sparkle, tint: .neutral, title: Text(verbatim: "Preview setup"),
                    subtitle: Text(verbatim: "Debug only. Walks the setup from step 1; nothing is saved."),
                    showsChevron: true
                )
            }
            .buttonStyle(.belloRow)
            .accessibilityIdentifier("account.previewSetupButton")
        }
        .belloFullScreenCover(isPresented: $isPresented) {
            SetupPreviewView()
        }
    }
}

#Preview {
    SetupPreviewRow().padding()
}
#endif
