//
//  TemplateFieldRow.swift
//  BelloHub
//

import SwiftUI

/// One field in "Ficha e atendimento" (D130): its tile (a pencil for a visit field she created, a list otherwise), its
/// name and the line of details ("Várias opções · 4 respostas · necessário"), and a chevron into the field editor. The
/// services a field is limited to get a line of their own: their names are hers, often in another script than the
/// app's (Latin names in Arabic), and a mixed line that wraps breaks badly at AX sizes. The label of a `Button`; the
/// caller gives that the identifier.
struct TemplateFieldRow: View {
    let name: String
    let details: [FieldDetail]
    /// In a list she can put in order: the handle says so, except at the accessibility sizes, where it would stand
    /// alone above the name (13I); the row's menu and actions move it there too.
    var isMovable = false

    @Environment(\.locale) private var locale
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    private var summary: String {
        details.filter { !$0.isServices }.map { $0.text(in: locale) }.joined(separator: " · ")
    }

    private var services: String? {
        details.first(where: \.isServices)?.text(in: locale)
    }

    var body: some View {
        // At the accessibility sizes the chevron would stand alone on a line above the name (13I).
        ListRowContent(
            title: Text(verbatim: name), accessories: dynamicTypeSize.isAccessibilitySize ? [] : [.chevron],
            leadingIsGlyph: true
        ) {
            if isMovable, !dynamicTypeSize.isAccessibilitySize {
                Image(icon: .grip)
                    .font(Typography.body)
                    .foregroundStyle(Palette.ink3)
                    .accessibilityHidden(true)
            }
        } details: {
            if !summary.isEmpty { Text(verbatim: summary) }
            if let services { Text(verbatim: services) }
        }
        .padding(.vertical, Spacing.sm)
        .frame(minHeight: 64)
        .contentShape(Rectangle())
        .accessibilityElement(children: .combine)
    }
}

extension FieldDetail {
    /// The part in the reader's language.
    func text(in locale: Locale) -> String {
        switch self {
        case .kind(let kind): kind.title.resolved(in: locale)
        case .answers(let count):
            LocalizedStringResource("savedAnswers.count", defaultValue: "\(count) options")
                .resolved(in: locale)
        case .required: LocalizedStringResource("recordTemplate.detail.required").resolved(in: locale)
        case .mine: LocalizedStringResource("recordTemplate.detail.mine").resolved(in: locale)
        case .onlyFor(let names):
            LocalizedStringResource("recordTemplate.detail.onlyFor", defaultValue: "only \(names)")
                .resolved(in: locale)
        case .important: LocalizedStringResource("recordTemplate.detail.important").resolved(in: locale)
        }
    }
}

#Preview {
    List {
        TemplateFieldRow(name: "Produtos e ativos", details: [.kind(.multiChoice), .answers(4), .required],
                         isMovable: true)
        TemplateFieldRow(name: "Sensação relatada", details: [.kind(.choice), .answers(3), .mine])
    }
}
