//
//  FormTemplateStrip.swift
//  BelloHub
//

import SwiftUI

/// The templates of her profession side by side (D163, F2), one under the other at the accessibility sizes.
struct FormTemplateStrip: View {
    let title: LocalizedStringKey
    let templates: [FormTemplate]
    let needsPro: Bool
    let use: (FormTemplate) -> Void

    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.row) {
            SectionHeader(title: Text(title), placement: .inline)
            if dynamicTypeSize.isAccessibilitySize {
                VStack(spacing: Spacing.row) { cards }
            } else {
                ScrollView(.horizontal) {
                    HStack(alignment: .top, spacing: Spacing.row) { cards }
                        .fixedSize(horizontal: false, vertical: true)
                        .padding(.horizontal, Spacing.gutter)
                }
                .scrollIndicators(.hidden)
                .padding(.horizontal, -Spacing.gutter)
            }
            Text("forms.templates.footer")
                .font(Typography.footnote)
                .foregroundStyle(Palette.ink2)
                .fixedSize(horizontal: false, vertical: true)
        }
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("forms.templates")
    }

    private var cards: some View {
        ForEach(templates) { template in
            Button { use(template) } label: { FormTemplateCard(template: template, needsPro: needsPro) }
                .buttonStyle(.belloRow)
                .accessibilityHint(Text("forms.template.use.hint"))
                .accessibilityIdentifier("forms.template.\(template.key)")
        }
    }
}
