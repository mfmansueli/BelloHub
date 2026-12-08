//
//  FormSendFormList.swift
//  BelloHub
//

import SwiftUI

/// The forms to choose from (D188, A4; canvas formularios-refino item 5): "Recently sent" first,
/// the forms she sent most
/// recently, then "All", each a card with a row and its circle (the one she just made first, with "New"); at the end
/// "Or create one now", Blank or From a template, without another sheet in between. With nothing sent yet it is one
/// card.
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
            // Asking for a signature lists her consents only: with none yet it says so in its own words.
            let isSignature = viewModel.purpose == .signature
            InlineNotice(
                style: .info, title: isSignature ? "consentSend.empty.title" : "formSend.empty.title",
                message: isSignature ? "consentSend.empty.message" : "formSend.empty.message", icon: .document
            )
                .accessibilityIdentifier("formSend.empty")
        }
        // One form chosen is a row of the card above (FormSendTargetCard).
        if !viewModel.showsOnlySelected || viewModel.selected == nil {
            let recent = viewModel.recentChoices
            if !recent.isEmpty {
                SectionHeader(title: "formSend.recent")
                card(recent)
                    .accessibilityElement(children: .contain)
                    .accessibilityIdentifier("formSend.recent")
                SectionHeader(title: "formSend.all")
            }
            ListCard(dividerInset: FormSendRowMetrics.dividerInset) {
                if viewModel.hasNoMatch { noMatch }
                ForEach(viewModel.otherChoices) { choiceRow($0) }
            }
            .environment(\.isOnMist, false)
            if offersNewForm { createDoors }
        }
    }

    private func card(_ choices: [FormSendChoice]) -> some View {
        ListCard(dividerInset: FormSendRowMetrics.dividerInset) {
            ForEach(choices) { choiceRow($0) }
        }
        .environment(\.isOnMist, false)
    }

    private func choiceRow(_ choice: FormSendChoice) -> some View {
        let isOn = viewModel.selectedID == choice.id
        return Button { viewModel.select(choice) } label: {
            FormSendRow(
                title: title(of: choice), details: Text(verbatim: FormLinkWords.details(of: choice, locale: locale)),
                wordIsTag: !choice.needsPro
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

    /// "Or create one now" (Pro): Blank or From a template, each opening the builder; asking for a signature, Blank
    /// opens the consent editor. Saving comes back with the new one chosen; without Pro they open the Pro sheet.
    private var createDoors: some View {
        VStack(alignment: .leading, spacing: 0) {
            SectionHeader(title: "formSend.createNow")
            // Side by side while both fit whole on one line, else one under the other (as on Forms' New form card).
            ViewThatFits(in: .horizontal) {
                HStack(spacing: Spacing.sm) { createDoorPair }
                VStack(spacing: Spacing.sm) { createDoorPair }
            }
            if !viewModel.canCreateForms {
                proBadge.padding(.top, Spacing.sm)
            }
        }
    }

    /// A signature's Blank is a new consent, not a form (`FormSendCreateDoors`).
    private var createDoorPair: some View {
        ForEach(FormSendCreateDoors.doors(for: viewModel.purpose), id: \.self) { createDoor($0) }
    }

    private func createDoor(_ start: FormSendCreateStart) -> some View {
        let isTemplate = start == .template
        return Button {
            if viewModel.canCreateForms { viewModel.creating = start } else { viewModel.showsPro = true }
        } label: {
            Label {
                Text(isTemplate ? LocalizedStringKey("formsStart.template") : "formsStart.blank")
            } icon: {
                Image(icon: isTemplate ? .document : .plus)
            }
            .frame(maxWidth: .infinity)
        }
        .buttonStyle(.belloSecondary)
        .accessibilityIdentifier(isTemplate ? "formSend.create.template" : "formSend.create.blank")
    }

    // MARK: - Words

    private func title(of choice: FormSendChoice) -> Text {
        guard let title = choice.title else { return Text("formSend.choice.health") }
        return Text(verbatim: title)
    }

    /// "Pro" with its lock: the tap asks for Pro.
    private var proBadge: LabelBadge { LabelBadge(text: Text("formSend.pro"), icon: .lock) }
}
