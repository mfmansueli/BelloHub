//
//  VisitFieldsLine.swift
//  BelloHub
//

import SwiftUI

/// The visit's fields as one line (D163, R1): the service and the plan first (D172), then her fields, the notes, how it
/// went, what comes next, and at the end "New field" and the fields folded for this service. One is open at a time;
/// the screen holds which. The service and the plan open their sheets and are not counted in the bar.
struct VisitFieldsLine: View {
    @Bindable var viewModel: TreatmentFlowViewModel
    let line: VisitLine
    let openID: String?
    @Binding var showsMore: Bool
    let onTap: (VisitLine.Entry) -> Void
    let onWrite: (String) -> Void
    let onNewField: () -> Void
    let onEditField: (TreatmentFormField) -> Void
    /// The service's or the plan's sheet.
    let onOpenSheet: (VisitFormSheet) -> Void

    @Environment(\.calendar) private var calendar
    @Environment(\.locale) private var locale
    @Environment(\.motionPolicy) private var policy
    @Environment(\.controlSize) private var controlSize

    private var foldedCount: Int { showsMore ? 0 : viewModel.sections.moreProfession.count }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            serviceRow
            if !viewModel.planChoices.isEmpty { planRow }
            ForEach(Array(line.entries.enumerated()), id: \.element.id) { index, entry in
                // Her own fields end here: one she misses, and the ones folded for this service.
                if entry.id == VisitLine.resultID {
                    if !viewModel.isLocked { newFieldRow }
                    if foldedCount > 0 { moreRow }
                }
                row(entry, isLast: index == line.entries.count - 1)
            }
            if !viewModel.isLocked { editTemplateLink }
        }
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("visitForm.line")
    }

    // MARK: - Service and plan

    /// The service, drawn like a filled field, with when and which booking under it; the question while none is known.
    private var serviceRow: some View {
        let subtitle = viewModel.serviceSubtitle
        return VisitLineRow(
            name: LocalizedStringResource("visitForm.service").resolved(in: locale),
            value: viewModel.asksService ? nil : viewModel.serviceRowTitle,
            hint: viewModel.asksService ? viewModel.serviceRowTitle : nil,
            note: subtitle.isEmpty ? nil : subtitle,
            isReadOnly: !viewModel.canChangeServiceRow,
            identifier: "visitForm.servicePicker",
            onTap: { onOpenSheet(.service) },
            panel: { EmptyView() }
        )
    }

    /// The plan and the session, or "No plan".
    private var planRow: some View {
        VisitLineRow(
            name: LocalizedStringResource("visitForm.plan.title").resolved(in: locale),
            value: [viewModel.planRowTitle, viewModel.planRowSubtitle].compactMap { $0 }.joined(separator: " · "),
            isReadOnly: viewModel.isLocked,
            identifier: "visitForm.planPicker",
            onTap: { onOpenSheet(.plan) },
            panel: { EmptyView() }
        )
    }

    // MARK: - Rows

    @ViewBuilder
    private func row(_ entry: VisitLine.Entry, isLast: Bool) -> some View {
        switch entry.kind {
        case .field(let field):
            VisitLineField(
                viewModel: viewModel, entry: entry, field: field, isOpen: openID == entry.id, isLast: isLast,
                onTap: { onTap(entry) }, onWrite: { onWrite(field.key) },
                onEdit: viewModel.canEditField(field) ? { onEditField(field) } : nil,
                onEditTemplate: { onOpenSheet(.whatToRecord) }
            )
        case .result(let reaction):
            resultRow(entry, reaction: reaction, isLast: isLast)
        case .nextVisit:
            nextVisitRow(entry, isLast: isLast)
        }
    }

    private func resultRow(_ entry: VisitLine.Entry, reaction: TreatmentFormField?, isLast: Bool) -> some View {
        let chosen = viewModel.draft.result.flatMap { $0 == .notRecorded ? nil : $0 }
        let words = reaction.map { viewModel.draft.value(for: $0.key) } ?? ""
        return VisitLineRow(
            name: LocalizedStringResource("visitForm.section.howItWent").resolved(in: locale),
            value: chosen.map { result in
                let name = result.title.resolved(in: locale)
                return words.isEmpty ? name : "\(name) · \(words)"
            } ?? (words.isEmpty ? nil : words),
            hint: VisitFieldText.first(
                RecordResult.choices.map { $0.title.resolved(in: locale) }, formatters: viewModel.formatters
            ),
            isMissing: entry.isMissing, isOpen: openID == entry.id, isReadOnly: viewModel.isLocked, isLast: isLast,
            identifier: "visitForm.row.result",
            onTap: { onTap(entry) },
            panel: { VisitResultPanel(viewModel: viewModel, reaction: reaction) { onWrite($0.key) } }
        )
        .id(entry.id)
    }

    private func nextVisitRow(_ entry: VisitLine.Entry, isLast: Bool) -> some View {
        VisitLineRow(
            name: LocalizedStringResource("treatmentFlow.next.interval").resolved(in: locale), value: nextVisitValue,
            hint: VisitFieldText.first(
                VisitReturnChoices.weeks(serviceWeeks: viewModel.defaultWeeks).map(viewModel.formatters.weeksSpelled),
                formatters: viewModel.formatters
            ),
            isOpen: openID == entry.id, isReadOnly: viewModel.isLocked, isLast: isLast,
            identifier: "visitForm.row.return",
            onTap: { onTap(entry) },
            panel: {
                VStack(alignment: .leading, spacing: Spacing.sm) {
                    if viewModel.hasServiceDefault, viewModel.nextSessionNote.isEmpty { serviceDefault }
                    VisitNextSessionPicker(viewModel: viewModel) { onWrite(TreatmentFormField.nextSessionKey) }
                }
            }
        )
        .id(entry.id)
    }

    /// The service's own interval, offered like the last visit's answers: nothing is written until she says so.
    private var serviceDefault: some View {
        LineWithAction(action: .button(
            Text("visitForm.lastTime.use"), identifier: "visitForm.next.useServiceDefault",
            perform: { viewModel.setNextWeeks(viewModel.defaultWeeks) }
        )) {
            Text(spoken: LocalizedStringResource(
                "visitForm.next.serviceDefault",
                defaultValue: "This service: \(viewModel.formatters.weeksSpelled(viewModel.defaultWeeks))"
            ), locale: locale)
            .font(Typography.meta)
            .foregroundStyle(Palette.ink)
        }
    }

    private var nextVisitValue: String? {
        if viewModel.extras.saidNoReturn {
            return LocalizedStringResource("visitForm.next.none", defaultValue: "No return visit").resolved(in: locale)
        }
        if let weeks = viewModel.chosenReturnWeeks {
            let day = viewModel.formatters.dayMonth(viewModel.suggestedDate(calendar: calendar))
            return "\(viewModel.formatters.weeksSpelled(weeks)) · \(day)"
        }
        return viewModel.nextSessionNote.isEmpty ? nil : viewModel.nextSessionNote
    }

    /// A field she misses, made without leaving the form (10D). It is of each visit, and what she wrote stays.
    private var newFieldRow: some View {
        TimelineRow(dot: .add, isLast: false) {
            Button(action: onNewField) {
                VStack(alignment: .leading, spacing: Spacing.xxs) {
                    Text("visitForm.newField").font(Typography.bodyStrong).foregroundStyle(Palette.roseDeepText)
                    Text("visitForm.newField.detail").font(Typography.meta).foregroundStyle(Palette.ink2)
                }
                .multilineTextAlignment(.leading)
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity, minHeight: rowTarget, alignment: .topLeading)
                .contentShape(Rectangle())
            }
            .buttonStyle(.belloRow)
            .accessibilityElement(children: .combine)
            .accessibilityIdentifier("visitForm.newField")
        }
    }

    /// O9 (D299, MR-O9): her whole template, one tap away from the visit, as a quiet link at the end of the line, apart
    /// from "New field" (which adds one field of each visit); a long press on any field offers it too.
    private var editTemplateLink: some View {
        Button { onOpenSheet(.whatToRecord) } label: {
            Label { Text("visitForm.editWhatToRecord") } icon: { Image(icon: .pencil) }
        }
        .buttonStyle(.belloLink)
        .frame(maxWidth: .infinity, minHeight: rowTarget)
        .padding(.top, Spacing.sm)
        .accessibilityIdentifier("visitForm.editWhatToRecord")
    }

    /// 56 pt in the treatment flow, used with gloves on (`.controlSize(.large)`); 44 elsewhere, as `VisitLineRow`.
    private var rowTarget: CGFloat { Spacing.target(for: controlSize) }

    /// The rest of her template, folded for this service: few questions at once, all of them reachable.
    private var moreRow: some View {
        TimelineRow(dot: .quiet, isLast: false) {
            Button {
                withAnimation(MotionChange.animation(.rows, policy: policy)) { showsMore = true }
            } label: {
                Text(spoken: LocalizedStringResource(
                    "visitForm.moreFields", defaultValue: "More fields (\(viewModel.formatters.number(foldedCount)))"
                ), locale: locale)
                .font(Typography.bodyStrong)
                .foregroundStyle(Palette.roseDeepText)
                .frame(maxWidth: .infinity, minHeight: rowTarget, alignment: .topLeading)
                .contentShape(Rectangle())
            }
            .buttonStyle(.belloRow)
            .accessibilityIdentifier("treatmentFlow.form.moreFields")
        }
    }
}
