//
//  ConsentPaperFindingsSection.swift
//  BelloHub
//

import SwiftUI

/// Under the text of a consent read from paper (F5c, D226): the words to check, each shown where it stands with the
/// word marked, opening a native menu with Vision's other readings and "Keep as it is"; then what was found on the
/// paper and not copied ("Client signature: ____" → the signature is always asked). A text editor cannot hold a menu on
/// one word, so the words are listed here, each one tap from its fix.
struct ConsentPaperFindingsSection: View {
    let viewModel: ConsentEditorViewModel

    var body: some View {
        if !viewModel.wordsToCheck.isEmpty {
            Section {
                ForEach(viewModel.wordsToCheck) { word in
                    wordRow(word)
                }
            } header: {
                header("consentScan.words.title")
            }
        }
        if let marks = viewModel.paper?.marks, !marks.isEmpty {
            Section {
                ForEach(marks) { mark in
                    ListRowContent(title: Text(verbatim: "“\(mark.source)”"), titleFont: Typography.callout) {
                        Text(Self.outcome(mark.kind))
                    }
                    .padding(.horizontal, Spacing.md)
                    .listRowBackground(Palette.surface)
                    .listRowInsets(EdgeInsets())
                    .accessibilityElement(children: .combine)
                    .accessibilityIdentifier("consentEditor.mark.\(mark.kind.rawValue)")
                }
            } header: {
                header("consentScan.found.title")
            }
        }
    }

    private func wordRow(_ word: ConsentUncertainWord) -> some View {
        Menu {
            ForEach(word.suggestions, id: \.self) { suggestion in
                Button { viewModel.fix(word, with: suggestion) } label: { Text(verbatim: suggestion) }
                    .accessibilityIdentifier("consentEditor.check.fix")
            }
            Button { viewModel.keep(word) } label: { Text("consentScan.keep") }
                .accessibilityIdentifier("consentEditor.check.keep")
        } label: {
            HStack(spacing: Spacing.sm) {
                Text(snippet(word))
                    .font(Typography.callout)
                    .foregroundStyle(Palette.ink)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .fixedSize(horizontal: false, vertical: true)
                Image(icon: .chevronUpDown)
                    .foregroundStyle(Palette.ink2)
                    .accessibilityHidden(true)
            }
            .padding(.horizontal, Spacing.md)
            .frame(minHeight: Spacing.touchTarget)
            .contentShape(Rectangle())
        }
        .listRowBackground(Palette.surface)
        .listRowInsets(EdgeInsets())
        .accessibilityHint(Text("consentScan.words.hint"))
        .accessibilityIdentifier("consentEditor.check.\(word.id)")
    }

    /// "…possible reactions, such as **rednes**. I told you…", the word in the coral of what needs her eye.
    private func snippet(_ word: ConsentUncertainWord) -> AttributedString {
        let around = ConsentPaperWords.context(of: word, in: viewModel.text) ?? ("", "")
        var marked = AttributedString(word.word)
        marked.inlinePresentationIntent = .stronglyEmphasized
        marked.foregroundColor = Palette.coralText
        return AttributedString(around.before) + marked + AttributedString(around.after)
    }

    private func header(_ key: LocalizedStringKey) -> some View {
        FieldHeader(key)
            .textCase(nil)
            .listRowInsets(EdgeInsets(top: 0, leading: 0, bottom: Spacing.sm, trailing: 0))
    }

    /// What takes the place of a line not copied.
    static func outcome(_ kind: ConsentPaperMark.Kind) -> LocalizedStringResource {
        switch kind {
        case .name: LocalizedStringResource("consentScan.found.name")
        case .signature: LocalizedStringResource("consentScan.found.signature")
        case .initials: LocalizedStringResource("consentScan.found.initials")
        case .date: LocalizedStringResource("consentScan.found.date")
        case .personal: LocalizedStringResource("formImport.leftOut.personal")
        }
    }
}
