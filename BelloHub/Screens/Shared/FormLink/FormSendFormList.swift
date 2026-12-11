//
//  FormSendFormList.swift
//  BelloHub
//

import SwiftUI

/// The forms to choose from (D188, A4; canvas formularios-refino item 5): "Recently sent" first, the forms she sent
/// most recently, then "All", each a card with a row and its circle (the one she just made first, with "New"); at the
/// end "Or create one now", Blank or From a template, without another sheet in between. With nothing sent yet it is one
/// card.
///
/// `ticks`: the record's Send of several (F8a, D250). Each row has a tick instead of a circle. What the client needs
/// starts ticked and shows alone, the service's consent with "Suggested for the service" under it; "Other" opens the
/// whole list above, "Or create one now" too, and a form made there comes back ticked.
struct FormSendFormList: View {
    @Bindable var viewModel: FormSendViewModel
    let offersNewForm: Bool
    var ticks = false

    @Environment(\.locale) private var locale

    var body: some View {
        VStack(alignment: .leading, spacing: 0) { list }
    }

    @ViewBuilder
    private var list: some View {
        if ticks, viewModel.showsTickedFirst || viewModel.recentChoices.isEmpty {
            SectionHeader(title: "formSend.batch.what")
        }
        if ticks, viewModel.showsTickedFirst { tickedFirst } else { whole }
    }

    /// F8a: what the client needs, ticked, then "Other".
    private var tickedFirst: some View {
        ListCard(dividerInset: FormSendRowMetrics.dividerInset) {
            ForEach(viewModel.batchChoices) { choiceRow($0) }
            if viewModel.offersOther { other }
        }
        .environment(\.isOnMist, false)
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("formSend.batch")
    }

    @ViewBuilder
    private var whole: some View {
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
                SectionHeader(title: otherTitle)
            }
            ListCard(dividerInset: FormSendRowMetrics.dividerInset) {
                if viewModel.hasNoMatch { noMatch }
                ForEach(viewModel.otherChoices) { choiceRow($0) }
            }
            .environment(\.isOnMist, false)
            if offersNewForm { createDoors }
        }
    }

    /// The rest of the list says what it holds: her consents sit there too (#22), and asking for a signature lists
    /// consents only.
    private var otherTitle: LocalizedStringKey {
        let others = viewModel.otherChoices
        if !others.isEmpty, others.allSatisfy(\.isConsent) { return "formSend.all.consents" }
        return others.contains(where: \.isConsent) ? "formSend.all.mixed" : "formSend.all"
    }

    private func card(_ choices: [FormSendChoice]) -> some View {
        ListCard(dividerInset: FormSendRowMetrics.dividerInset) {
            ForEach(choices) { choiceRow($0) }
        }
        .environment(\.isOnMist, false)
    }

    private func choiceRow(_ choice: FormSendChoice) -> some View {
        let isOn = ticks ? viewModel.ticked.contains(choice.id) : viewModel.selectedID == choice.id
        return Button { if ticks { viewModel.toggle(choice) } else { viewModel.select(choice) } } label: {
            if ticks {
                tickRow(choice, isOn: isOn)
            } else {
                FormSendRow(
                    title: title(of: choice), details: details(of: choice), titleWords: choice.title,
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
        }
        .buttonStyle(.belloRow)
        .sensoryFeedback(.selection, trigger: isOn)
        .accessibilityAddTraits(isOn ? .isSelected : [])
        .accessibilityIdentifier("formSend.choice.\(choice.target.isHealth ? "health" : choice.id)")
    }

    /// Ticking several (F8a, #12): the kind's tile leads, so a form and a consent never look the same, and a ticked row
    /// ends in the check, as iOS lists mark what is chosen (Settings); one that needs Pro shows Pro instead.
    private func tickRow(_ choice: FormSendChoice, isOn: Bool) -> some View {
        FormSendRow(title: title(of: choice), details: details(of: choice), titleWords: choice.title) {
            IconTile(icon: kindIcon(of: choice), area: .forms)
        } word: {
            if choice.needsPro {
                proBadge
            } else {
                Image(icon: .check)
                    .font(Typography.bodyStrong)
                    .foregroundStyle(Palette.selectionInk)
                    .opacity(isOn ? 1 : 0)
                    .frame(minWidth: FormSendRowMetrics.mark)
                    .accessibilityHidden(true)
            }
        }
    }

    private func kindIcon(of choice: FormSendChoice) -> Icon {
        if choice.target.isHealth { return .shield }
        return choice.isConsent ? .signature : .document
    }

    /// "Other": the rest of her forms and consents.
    private var other: some View {
        Button { viewModel.showEveryChoice() } label: {
            FormSendRow(title: Text("formSend.batch.other"), details: Text("formSend.batch.other.detail")) {
                IconTile(icon: .plus, area: .forms)
            } word: {
                EmptyView()
            }
        }
        .buttonStyle(.belloRow)
        .accessibilityIdentifier("formSend.batch.other")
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
            // Side by side while each fits whole in half the width, else one under the other, as on Forms' New form
            // card: a ViewThatFits of an HStack let "From a template" wrap inside its half (#22).
            FittingRow(spacing: Spacing.sm, fillsWidth: true) { createDoorPair }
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

    /// "Suggested for the service" on the service's consent when she ticks several; the version and count otherwise.
    private func details(of choice: FormSendChoice) -> Text {
        let words = FormLinkWords.details(of: choice, locale: locale)
        guard ticks, viewModel.isSuggested(choice) else { return Text(verbatim: words) }
        let suggested = LocalizedStringResource("formSend.batch.suggested").resolved(in: locale)
        return Text(spoken: LocalizedStringResource(
            "formSend.batch.suggestedLine", defaultValue: "\(suggested) · \(words)"
        ), locale: locale)
    }

    /// "Pro" with its lock: the tap asks for Pro.
    private var proBadge: LabelBadge { LabelBadge(text: Text("formSend.pro"), icon: .lock) }
}
