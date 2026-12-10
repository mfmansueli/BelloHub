//
//  FormSendBatchList.swift
//  BelloHub
//

import SwiftUI

/// "What" on the record's Send (F8a, D250): she ticks several. The ones the client needs start ticked (the health
/// form, the service's consent, with "Suggested for the service" under it); "Other" opens the rest of her forms and
/// consents. A choice that needs Pro opens the plan instead of ticking.
struct FormSendBatchList: View {
    @Bindable var viewModel: FormSendViewModel

    @Environment(\.locale) private var locale

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            SectionHeader(title: "formSend.batch.what")
            if viewModel.choices.isEmpty, !viewModel.formsFailed {
                InlineNotice(
                    style: .info, title: "formSend.empty.title", message: "formSend.empty.message", icon: .document
                )
                .accessibilityIdentifier("formSend.empty")
            }
            ListCard(dividerInset: FormSendRowMetrics.dividerInset) {
                ForEach(viewModel.batchChoices) { row($0) }
                if viewModel.offersOther { other }
            }
            .environment(\.isOnMist, false)
            .accessibilityElement(children: .contain)
            .accessibilityIdentifier("formSend.batch")
        }
    }

    private func row(_ choice: FormSendChoice) -> some View {
        let isOn = viewModel.ticked.contains(choice.id)
        return Button { viewModel.toggle(choice) } label: {
            FormSendRow(title: title(of: choice), details: details(of: choice), wordIsTag: !choice.needsPro) {
                ChoiceMark(kind: .any, isOn: isOn, size: FormSendRowMetrics.mark)
            } word: {
                if choice.needsPro { LabelBadge(text: Text("formSend.pro"), icon: .lock) }
            }
        }
        .buttonStyle(.belloRow)
        .sensoryFeedback(.selection, trigger: isOn)
        .accessibilityAddTraits(isOn ? .isSelected : [])
        .accessibilityIdentifier("formSend.batch.choice.\(choice.target.isHealth ? "health" : choice.id)")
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

    // MARK: - Words

    private func title(of choice: FormSendChoice) -> Text {
        guard let title = choice.title else { return Text("formSend.choice.health") }
        return Text(verbatim: title)
    }

    /// "Suggested for the service" on the service's consent; the version and count on the others.
    private func details(of choice: FormSendChoice) -> Text {
        let words = FormLinkWords.details(of: choice, locale: locale)
        guard viewModel.isSuggested(choice) else { return Text(verbatim: words) }
        let suggested = LocalizedStringResource("formSend.batch.suggested").resolved(in: locale)
        return Text(spoken: LocalizedStringResource(
            "formSend.batch.suggestedLine", defaultValue: "\(suggested) · \(words)"
        ), locale: locale)
    }
}
