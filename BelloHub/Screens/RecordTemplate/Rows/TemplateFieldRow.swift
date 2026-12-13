//
//  TemplateFieldRow.swift
//  BelloHub
//

import SwiftUI

/// One thing in What to record (MR-C2, D294): its name and the status line ("Pick one · 4 suggestions · added by
/// you"), and a chevron into its sheet when it has one (the observations and the next visit only say what they are).
/// The services a field is limited to get a line of their own: their names are hers, often in another script
/// than the app's (Latin names in Arabic), and a mixed line that wraps breaks badly at AX sizes. The label of a
/// `Button`; the caller gives that the identifier.
struct TemplateFieldRow: View {
    let name: String
    let details: [FieldDetail]
    /// In a list she can put in order: the handle says so, except at the accessibility sizes, where it would stand
    /// alone above the name (13I); the row's menu and actions move it there too.
    var isMovable = false
    /// Off for a thing with nothing to change (it opens no sheet).
    var opensSheet = true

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
            title: Text(verbatim: name),
            accessories: dynamicTypeSize.isAccessibilitySize || !opensSheet ? [] : [.chevron],
            leadingIsGlyph: true
        ) {
            if isMovable, !dynamicTypeSize.isAccessibilitySize {
                Image(icon: .grip)
                    .font(Typography.body)
                    .foregroundStyle(Palette.ink3)
                    .accessibilityHidden(true)
            }
        } details: {
            if !summary.isEmpty { Text(spoken: summary, locale: locale) }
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
        case .dateRange: LocalizedStringResource("recordTemplate.kind.dateRange").resolved(in: locale)
        case .suggestions, .noSuggestions, .products: countText(in: locale)
        case .required: LocalizedStringResource("recordField.status.requiredToFinalize").resolved(in: locale)
        case .alwaysImportant: LocalizedStringResource("recordField.status.alwaysImportant").resolved(in: locale)
        case .off: LocalizedStringResource("recordField.status.off").resolved(in: locale)
        case .mine: LocalizedStringResource("recordTemplate.detail.mine").resolved(in: locale)
        case .onlyFor(let names):
            LocalizedStringResource("recordTemplate.detail.onlyFor", defaultValue: "only \(names)")
                .resolved(in: locale)
        case .important: LocalizedStringResource("recordTemplate.detail.important").resolved(in: locale)
        }
    }

    /// The parts that count something.
    private func countText(in locale: Locale) -> String {
        switch self {
        case .suggestions(let count):
            LocalizedStringResource("recordField.status.suggestions", defaultValue: "\(count) suggestions")
                .resolved(in: locale)
        case .products(let count):
            LocalizedStringResource("recordField.status.yourProducts", defaultValue: "\(count) of your products")
                .resolved(in: locale)
        default: LocalizedStringResource("recordField.status.noSuggestions").resolved(in: locale)
        }
    }
}

#Preview {
    List {
        TemplateFieldRow(name: "Produtos e ativos", details: [.kind(.text), .products(9), .suggestions(11)],
                         isMovable: true)
        TemplateFieldRow(name: "Sensação relatada", details: [.kind(.choice), .suggestions(3), .mine])
        TemplateFieldRow(name: "Pedidos frequentes", details: [.kind(.text), .noSuggestions])
    }
}
