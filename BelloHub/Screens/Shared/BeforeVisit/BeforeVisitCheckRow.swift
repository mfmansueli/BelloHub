//
//  BeforeVisitCheckRow.swift
//  BelloHub
//

import SwiftUI

/// One check of "Before you start" (`BeforeVisitCheck`): amber words with their sign, since each one asks for her
/// attention, and the step when there is one ("Record" for a missing patch test). It shows no answer of the health
/// form, only that her own flag for the service applies; it never blocks (D16).
struct BeforeVisitCheckRow: View {
    let check: BeforeVisitCheck
    let serviceName: String
    let formatters: Formatters
    let now: Date
    let identifierPrefix: String
    let onRecord: (ClientHealthStart) -> Void
    @Environment(\.locale) private var locale
    @Environment(\.dynamicTypeSize) private var typeSize

    private var lineLayout: AnyLayout { BeforeVisitLineLayout.line(typeSize) }

    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.sm) {
            lineLayout {
                Image(icon: .alert)
                    .iconFont(15, weight: .semibold)
                    .iconFrame(width: IconTile.side)
                    .accessibilityHidden(true)
                Text(spoken: words, locale: locale)
                    .font(Typography.meta)
                    .multilineTextAlignment(.leading)
                    .fixedSize(horizontal: false, vertical: true)
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
            .foregroundStyle(Palette.amberDeepText)
            .accessibilityElement(children: .combine)
            .accessibilityIdentifier("\(identifierPrefix).beforeVisit.check.\(check.id)")
            if let start = check.recordsStart {
                Button { onRecord(start) } label: { Text("health.patch.record") }
                    .buttonStyle(.belloCompactSecondary)
                    .padding(.leading, BeforeVisitLineLayout.stepsInset(typeSize))
                    .accessibilityIdentifier("\(identifierPrefix).beforeVisit.check.\(check.id).record")
            }
        }
        .padding(Spacing.md)
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private var words: LocalizedStringResource {
        let service = serviceName
        switch check.kind {
        case .contraindications(let matches):
            let list = formatters.list(matches.map(matchText))
            return LocalizedStringResource(
                "preVisit.contra.warning", defaultValue: "On the health form: \(list). You flagged this for \(service)."
            )
        case .patchMissing:
            return LocalizedStringResource(
                "preVisit.patch.missing", defaultValue: "No patch test on record. \(service) asks for one."
            )
        case .patchObserving(let until):
            let when = formatters.dateTime(until)
            return LocalizedStringResource(
                "preVisit.patch.observing", defaultValue: "The patch test is still being watched until \(when)."
            )
        case .patchNotNoted(let checkAt):
            let when = formatters.dateTime(checkAt)
            return LocalizedStringResource(
                "preVisit.patch.notNoted",
                defaultValue: "The patch test was ready to check on \(when). Note what you saw."
            )
        case .patchReaction(let testedAt):
            let date = formatters.recentDate(testedAt, now: now)
            return LocalizedStringResource(
                "preVisit.patch.reaction", defaultValue: "Patch test \(date): you noted a reaction."
            )
        }
    }

    private func matchText(_ line: ContraindicationLine) -> String {
        switch line {
        case .answer(let question, let option):
            option.map { "\(question): \($0)" } ?? question
        case .minor:
            LocalizedStringResource("preVisit.contra.minor").resolved(in: locale)
        }
    }
}
