//
//  FormSendFormList.swift
//  BelloHub
//

import SwiftUI

/// The form to send: the one she came with as a single row, or one card with a row and its circle for each form (the
/// one she just made first) and "Create new form" last.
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
            InlineNotice(
                style: .info, title: "formSend.empty.title", message: "formSend.empty.message", icon: .document
            )
                .accessibilityIdentifier("formSend.empty")
        }
        if viewModel.showsOnlySelected, let choice = viewModel.selected {
            chosenForm(choice)
        } else {
            ListCard(dividerInset: FormSendRowMetrics.dividerInset) {
                if viewModel.hasNoMatch { noMatch }
                ForEach(viewModel.visibleChoices) { choiceRow($0) }
                if offersNewForm { createRow }
            }
        }
    }

    private func choiceRow(_ choice: FormSendChoice) -> some View {
        let isOn = viewModel.selectedID == choice.id
        return Button { viewModel.select(choice) } label: {
            FormSendRow(
                title: title(of: choice), details: Text(details(of: choice)), wordIsTag: !choice.needsPro
            ) {
                ChoiceMark(kind: .one, isOn: isOn, size: FormSendRowMetrics.mark)
            } word: {
                if choice.needsPro {
                    proBadge
                } else if choice.isNew {
                    LabelBadge(text: Text("formSend.new"))
                }
            }
        }
        .buttonStyle(.belloRow)
        .sensoryFeedback(.selection, trigger: isOn)
        .accessibilityAddTraits(isOn ? .isSelected : [])
        .accessibilityIdentifier("formSend.choice.\(choice.target.isHealth ? "health" : choice.id)")
    }

    private var noMatch: some View {
        Text("clients.noMatches.search")
            .font(Typography.meta)
            .foregroundStyle(Palette.ink2)
            .frame(maxWidth: .infinity, minHeight: Spacing.touchTarget, alignment: .leading)
            .padding(.horizontal, Spacing.md)
            .accessibilityIdentifier("formSend.noMatch")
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
                    if choice.needsPro { proBadge }
                }
                .padding(Spacing.md)
                .contentShape(Rectangle())
            }
            .buttonStyle(.belloRow)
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
            FormSendRow(
                title: Text("formSend.create.title"), titleColor: Palette.roseText,
                details: Text("formSend.create.detail")
            ) {
                Image(icon: .plus)
                    .iconFont(17, weight: .semibold)
                    .foregroundStyle(Palette.roseText)
                    .frame(width: FormSendRowMetrics.mark)
                    .accessibilityHidden(true)
            } word: {
                if !viewModel.canCreateForms { proBadge }
            }
        }
        .buttonStyle(.belloRow)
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

    /// "Pro" with its lock: the tap asks for Pro.
    private var proBadge: LabelBadge { LabelBadge(text: Text("formSend.pro"), icon: .lock) }

    private func words(_ resource: LocalizedStringResource) -> String {
        String(localized: resource.localized(in: locale))
    }
}
