//
//  FormTemplateCard.swift
//  BelloHub
//

import SwiftUI

/// A template of her profession as a card of the strip (D163, F2; D188, A3): the form's icon, its name, "4 questions ·
/// adds up points", its first two questions so she knows what is inside, and "See and use". The whole card is the
/// button, which opens the template whole before she uses it.
struct FormTemplateCard: View {
    let template: FormTemplate
    let needsPro: Bool

    @Environment(\.locale) private var locale
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    @ScaledMetric(relativeTo: .body) private var width: CGFloat = 196

    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.sm) {
            IconTile(icon: .document, area: .forms)
            Text(verbatim: template.form.title)
                .font(Typography.bodyStrong)
                .foregroundStyle(Palette.ink)
            Text(verbatim: FormsWording.formSummary(template.form, locale: locale))
                .font(Typography.footnote)
                .foregroundStyle(Palette.ink2)
            VStack(alignment: .leading, spacing: Spacing.xs) {
                ForEach(FormsWording.peek(template.form), id: \.self) { question in
                    Text(verbatim: question)
                        .font(Typography.meta)
                        .foregroundStyle(Palette.ink)
                        .lineLimit(2)
                }
            }
            Spacer(minLength: 0)
            FlowLayout(spacing: Spacing.xs, lineSpacing: Spacing.xs) {
                LabelBadge(text: Text("forms.template.seeAndUse"))
                if needsPro { LabelBadge(text: Text("forms.pro.badge"), isQuiet: true, icon: .lock) }
            }
        }
        .multilineTextAlignment(.leading)
        .fixedSize(horizontal: false, vertical: true)
        .padding(Spacing.md)
        // Every card of the strip is as tall as the tallest.
        .frame(maxHeight: .infinity, alignment: .top)
        .frame(width: dynamicTypeSize.isAccessibilitySize ? nil : width, alignment: .leading)
        .frame(maxWidth: dynamicTypeSize.isAccessibilitySize ? .infinity : nil, alignment: .leading)
        .belloCard(cornerRadius: Radius.card)
        .contentShape(Rectangle())
        .accessibilityElement(children: .combine)
    }
}
