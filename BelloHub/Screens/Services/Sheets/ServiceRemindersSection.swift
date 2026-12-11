//
//  ServiceRemindersSection.swift
//  BelloHub
//

import SwiftUI

/// "Reminders" in the service form (E10): the follow-up, before and after photos, the patch test (with how long before
/// the first visit it is asked for) and the contraindications, one card. The contraindications are a value on their row
/// ("Pregnancy, Diabetes +1") that pushes the picker, not a row of capsules. The patch-test hours appear only while
/// its switch is on. Aftercare and the consent live in "Suggested" (`ServiceSuggestedSection`, F18).
///
/// Identifiers: `serviceEditor.followUpMenu`, `.photosToggle`, `.patchTestToggle`, `.patchHoursMenu`,
/// `.contraindicationsButton`.
struct ServiceRemindersSection: View {
    @Binding var draft: ServiceDraft
    let formatters: Formatters
    /// What the contraindication picker offers, in her language.
    let groups: [ContraindicationGroup]

    @Environment(\.locale) private var locale

    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.sm) {
            SectionHeader("services.reminders.title", placement: .inline)
            ListCard(dividerInset: Spacing.md) {
                MenuRow(title: "onb.service.followUp", selection: $draft.followUpWeeks, value: followUpValue) {
                    Text("choice.none").tag(Int?.none)
                    ForEach(ServiceRules.followUpOptions(including: draft.followUpWeeks), id: \.self) { weeks in
                        Text(verbatim: formatters.weeks(weeks)).tag(Int?.some(weeks))
                    }
                }
                .padding(.horizontal, Spacing.md)
                .accessibilityIdentifier("serviceEditor.followUpMenu")
                ToggleRow(
                    title: text("onb.service.photos"), subtitle: text("onb.service.photosHint"),
                    isOn: $draft.remindsPhotos, identifier: "serviceEditor.photosToggle"
                )
                ToggleRow(
                    title: text("services.patch.title"), subtitle: patchHint,
                    isOn: $draft.requiresPatchTest, identifier: "serviceEditor.patchTestToggle",
                    spokenSubtitle: SpokenLabel.join([patchHint], locale: locale)
                )
                if draft.requiresPatchTest { patchHours }
                ChoiceLink(
                    title: "services.contra.title", value: contraindications,
                    placeholder: LocalizedStringResource("choice.none", defaultValue: "None"),
                    identifier: "serviceEditor.contraindicationsButton"
                ) {
                    ContraindicationPickerView(selected: $draft.contraindications, groups: groups)
                }
            }
            Text("services.contra.hint").font(Typography.footnote).foregroundStyle(Palette.ink2)
        }
    }

    // MARK: - Parts

    private var followUpValue: String {
        draft.followUpWeeks.map(formatters.weeks)
            ?? LocalizedStringResource("choice.none", defaultValue: "None").resolved(in: locale)
    }

    private var patchHours: some View {
        LabeledFieldRow(label: "services.patch.hours") {
            MenuRow(
                title: "services.patch.hours", selection: $draft.patchTestHoursBefore,
                value: formatters.duration(minutes: draft.patchTestHoursBefore * 60), showsTitle: false
            ) {
                ForEach(ServiceRules.patchTestHourOptions(including: draft.patchTestHoursBefore), id: \.self) { hours in
                    Text(verbatim: formatters.duration(minutes: hours * 60)).tag(hours)
                }
            }
            .accessibilityIdentifier("serviceEditor.patchHoursMenu")
        }
    }

    /// "Pregnancy, Diabetes +1": the first two she chose and how many more; nil for none.
    private var contraindications: String? {
        let names = ContraindicationOptions.ordered(draft.contraindications, in: groups)
            .map { ContraindicationOptions.summary(for: $0, in: groups) }
        guard let shown = ContraindicationOptions.rowValue(names) else { return nil }
        let list = shown.names.formatted(.list(type: .and, width: .narrow).locale(locale))
        guard shown.more > 0 else { return list }
        return LocalizedStringResource("services.contra.summaryMore", defaultValue: "\(list) +\(shown.more)")
            .resolved(in: locale)
    }

    /// "Ask new clients for a patch test at least 48 hr ahead": the hours are the ones she chose.
    private var patchHint: String {
        let hours = formatters.duration(minutes: draft.patchTestHoursBefore * 60)
        return String(localized: LocalizedStringResource(
            "services.patch.hint", defaultValue: "Ask new clients for a patch test at least \(hours) ahead"
        ).localized(in: locale))
    }

    private func text(_ key: LocalizedStringResource) -> String {
        String(localized: key.localized(in: locale))
    }
}
