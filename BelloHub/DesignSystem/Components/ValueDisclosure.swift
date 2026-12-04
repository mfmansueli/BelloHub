//
//  ValueDisclosure.swift
//  BelloHub
//

import SwiftUI

/// A short row that opens its own list in place: the question in bold, what is chosen under it, and the system's
/// chevron (board 15, "Teve reação": What happened, Severity, Follow up). The native `DisclosureGroup`, so the
/// chevron, its turn and VoiceOver's expanded state come from iOS. The identifier sits on the label: on the group it
/// would replace the identifiers of the options inside (as in `MoreOptionsDisclosure`).
struct ValueDisclosure<Content: View>: View {
    let title: Text
    /// What is chosen; nil while nothing is.
    let value: String?
    @Binding var isExpanded: Bool
    let identifier: String
    @ViewBuilder var content: Content

    var body: some View {
        DisclosureGroup(isExpanded: $isExpanded) {
            content.padding(.top, Spacing.xs)
        } label: {
            VStack(alignment: .leading, spacing: Spacing.xxs) {
                title.font(Typography.bodyStrong).foregroundStyle(Palette.ink)
                if let value {
                    Text(verbatim: value).font(Typography.meta).foregroundStyle(Palette.ink2)
                }
            }
            .multilineTextAlignment(.leading)
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: .infinity, minHeight: Spacing.touchTarget, alignment: .leading)
            .accessibilityElement(children: .combine)
            .accessibilityIdentifier(identifier)
        }
        .tint(Palette.ink2)
    }
}

#if DEBUG
#Preview {
    @Previewable @State var isExpanded = false
    ValueDisclosure(
        title: Text(verbatim: "Severity"), value: "Mild", isExpanded: $isExpanded, identifier: "preview.severity"
    ) {
        Text(verbatim: "Mild · Moderate · Severe")
    }
    .padding()
    .background(Palette.bg)
}
#endif
