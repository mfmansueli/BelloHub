//
//  MoreOptionsDisclosure.swift
//  BelloHub
//

import SwiftUI

/// "Mais opções" (D130): the native disclosure that keeps a sheet's rare settings and its Delete out of the way, the
/// label in the link's rose. One component for every editor that has it (field, tag, saved answer). The identifier sits
/// on the label: on the group it would replace the identifiers of the buttons inside (a UI test could not find
/// Delete).
struct MoreOptionsDisclosure<Content: View>: View {
    @Binding var isExpanded: Bool
    let identifier: String
    @ViewBuilder var content: Content

    var body: some View {
        DisclosureGroup(isExpanded: $isExpanded) {
            content
        } label: {
            Text("fieldEditor.more").font(Typography.bodyStrong).foregroundStyle(Palette.roseText)
                .frame(minHeight: Spacing.touchTarget, alignment: .leading)
                .accessibilityIdentifier(identifier)
        }
        .tint(Palette.roseText)
    }
}

#Preview {
    @Previewable @State var isExpanded = true
    MoreOptionsDisclosure(isExpanded: $isExpanded, identifier: "preview.more") {
        Button(role: .destructive) {} label: { Text(verbatim: "Delete") }
            .buttonStyle(.belloDestructive)
    }
    .padding()
}
