//
//  FormSendFormList.swift
//  BelloHub
//

import SwiftUI

/// The form to send: the one she came with as a single row, or the list (the one she just made first) with "Create new
/// form" last.
struct FormSendFormList: View {
    @Bindable var viewModel: FormSendViewModel
    let offersNewForm: Bool

    @Environment(\.locale) private var locale

    var body: some View {
        VStack(alignment: .leading, spacing: 0) { list }
    }

    @ViewBuilder
    private var list: some View {
        if viewModel.choices.isEmpty, !viewModel.formsFailed {
            InlineNotice(style: .info, title: "formSend.empty.title", message: "formSend.empty.message")
                .accessibilityIdentifier("formSend.empty")
        }
        if viewModel.showsOnlySelected, let choice = viewModel.selected {
            chosenForm(choice)
        } else {
            VStack(spacing: Spacing.sm) {
                ForEach(viewModel.visibleChoices) { choice in
                    ChoiceCard(
                        title: title(of: choice), subtitle: Text(details(of: choice)), detail: mark(of: choice),
                        isSelected: viewModel.selectedID == choice.id,
                        identifier: "formSend.choice.\(choice.target.isHealth ? "health" : choice.id)"
                    ) { viewModel.select(choice) }
                }
                if offersNewForm { createRow }
            }
        }
    }

    /// The form she came with, one row that opens the others.
    private func chosenForm(_ choice: FormSendChoice) -> some View {
        ListCard {
            Button { viewModel.showAllForms() } label: {
                ListRowContent(title: title(of: choice), accessories: [.chevron]) {
                    IconTile(icon: .document, tint: .peach)
                } details: {
                    Text(details(of: choice))
                } badges: {
                    if choice.needsPro { StatusChip(label: "formSend.pro", style: StatusPalette.pending) }
                }
                .padding(Spacing.md)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityElement(children: .combine)
            .accessibilityHint(Text("formSend.form.change"))
            .accessibilityIdentifier("formSend.chosenForm")
        }
    }

    /// "Create new form": the last row (Pro). It opens the builder, which comes back with the new form chosen.
    private var createRow: some View {
        Button {
            if viewModel.canCreateForms { viewModel.showsCreate = true } else { viewModel.showsPro = true }
        } label: {
            ListRowContent(
                title: Text("formSend.create.title"), titleColor: Palette.roseText,
                accessories: [.chevron]
            ) {
                IconTile(icon: .plus, tint: .neutral)
            } details: {
                Text("formSend.create.detail")
            } badges: {
                if !viewModel.canCreateForms { StatusChip(label: "formSend.pro", style: StatusPalette.pending) }
            }
            .padding(Spacing.md)
            .contentShape(Rectangle())
        }
        .buttonStyle(ChoicePressStyle())
        .belloCard()
        .accessibilityIdentifier("formSend.createForm")
    }

    // MARK: - Words

    private func title(of choice: FormSendChoice) -> Text {
        guard let title = choice.title else { return Text("formSend.choice.health") }
        return Text(verbatim: title)
    }

    /// "Free · version 1" for the health form, "6 questions · version 3" for hers: two strings, so the count's plural
    /// never depends on the version.
    private func details(of choice: FormSendChoice) -> String {
        let first = choice.target.isHealth
            ? words("formSend.choice.free") : FormLinkWords.questions(choice.questionCount, locale: locale)
        return first + " · " + FormLinkWords.version(choice.target.version, locale: locale)
    }

    private func mark(of choice: FormSendChoice) -> Text? {
        if choice.needsPro { return Text("formSend.pro") }
        return choice.isNew ? Text("formSend.new") : nil
    }

    private func words(_ resource: LocalizedStringResource) -> String {
        String(localized: resource.localized(in: locale))
    }
}
