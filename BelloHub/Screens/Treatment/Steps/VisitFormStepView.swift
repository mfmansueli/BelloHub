//
//  VisitFormStepView.swift
//  BelloHub
//

import SwiftUI

/// The visit form, the root of the flow: everything about one visit on one screen, in the order the visit needs. Who
/// and when, photos at any moment (before writing anything), a quick note, her profession's fields, the result and the
/// reaction, the aftercare and what comes next. Every change is saved as a draft a moment later; "Finalize record" is
/// her decision and starts the 24-hour lock. Nothing is required to save a draft.
struct VisitFormStepView: View {
    @Bindable var viewModel: TreatmentFlowViewModel
    let onCancel: () -> Void
    /// What closing asks, put on the close button so the question opens from it.
    let closeQuestions: TreatmentFlowHost.CloseQuestions

    @Environment(\.locale) private var locale
    @State private var showsMore = false
    @State private var showsResult = true
    @State private var showsGuidance = true
    @State private var showsProfession = true

    var body: some View {
        content
            .background(Palette.bg)
            .navigationTitle(Text("treatmentFlow.form.title"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(role: .close, action: onCancel)
                        .accessibilityIdentifier("treatmentFlow.register.cancelButton")
                        .keyboardShortcut(.cancelAction)
                        .modifier(closeQuestions)
                }
            }
    }

    @ViewBuilder
    private var content: some View {
        if viewModel.loadState == .ready {
            form
        } else {
            TreatmentFlowStateView(state: viewModel.loadState, onRetry: viewModel.reload, onClose: onCancel)
        }
    }

    // MARK: - Form

    private var form: some View {
        let sections = viewModel.sections
        return ScrollView {
            VStack(alignment: .leading, spacing: Spacing.lg) {
                VisitBookingLinkCard(viewModel: viewModel)
                VisitDetailsCard(viewModel: viewModel)
                VisitPlanCard(viewModel: viewModel)
                notices
                VisitPhotosSection(viewModel: viewModel)
                if viewModel.registerOffer == .voiceAndManual, !viewModel.isLocked { dictate }
                if let note = sections.quickNote { quickNote(note) }
                professionSection(sections)
                resultSection(sections.result)
                guidanceSection(sections.guidance)
                if viewModel.showsValidation, viewModel.issues.contains(.nothingToSave) {
                    Text("treatmentFlow.form.error.empty").font(Typography.meta).foregroundStyle(Palette.coralText)
                        .accessibilityIdentifier("treatmentFlow.form.emptyError")
                }
            }
            .padding(.horizontal, Spacing.gutter)
            .padding(.vertical, Spacing.md)
        }
        .scrollDismissesKeyboard(.interactively)
        .accessibilityIdentifier("treatmentFlow.form")
        .safeAreaInset(edge: .bottom) { bottomBar }
    }

    /// The status line and the notices above the fields. Kept out of `form` so the type checker resolves each
    /// call on its own: the long builder with a method reference in a ternary was "ambiguous use of init".
    @ViewBuilder
    private var notices: some View {
        VisitAutosaveStatus(
            state: viewModel.autosave, isFinalized: viewModel.isFinalized,
            formatters: viewModel.formatters, onRetry: { viewModel.retryAutosave() }
        )
        if viewModel.isLocked {
            InlineNotice(style: .info, title: "visitForm.locked.title", message: "visitForm.locked.message")
                .accessibilityIdentifier("visitForm.lockedNotice")
            // The notice sends her to the visit's details for a correction: one tap there (WORK-26).
            Button { viewModel.path.append(.record) } label: { Text("visitForm.locked.openDetails") }
                .buttonStyle(.belloSecondary)
                .accessibilityIdentifier("visitForm.lockedNotice.openDetailsButton")
        }
        if let failure = viewModel.failure {
            failureNotice(failure)
        }
        if viewModel.heardNothing {
            InlineNotice(
                style: .info, title: "treatmentFlow.register.heardNothing.title",
                message: "treatmentFlow.register.heardNothing.message"
            )
            .accessibilityIdentifier("treatmentFlow.register.heardNothing")
        }
    }

    /// Only a failed save is retried; the autosave line retries it too.
    private func failureNotice(_ failure: TreatmentFlowViewModel.Failure) -> some View {
        let retry: (() -> Void)? = failure == .save ? { viewModel.retryAutosave() } : nil
        return TreatmentFailureNotice(failure: failure, onRetry: retry, onDismiss: { viewModel.failure = nil })
    }

    private var dictate: some View {
        Button { viewModel.startListening() } label: {
            Label { Text("visitForm.dictate") } icon: { Image(icon: .mic) }
        }
        .buttonStyle(.belloSecondary)
        .accessibilityIdentifier("treatmentFlow.register.voiceButton")
    }

    private func quickNote(_ field: TreatmentFormField) -> some View {
        BelloNoteField(
            title: Text("visitForm.quickNote"), text: binding(for: field.key),
            prompt: "visitForm.quickNote.prompt", isSensitive: true,
            identifier: "treatmentFlow.form.field.\(field.key)"
        )
        .disabled(viewModel.isLocked)
    }

    private func professionSection(_ sections: VisitFormSections) -> some View {
        DisclosureGroup(isExpanded: $showsProfession) {
            VStack(alignment: .leading, spacing: Spacing.lg) {
                if !viewModel.lastVisitValues.isEmpty, !viewModel.isLocked { sameAsLastVisit }
                ForEach(sections.profession) { field in input(field) }
                if !sections.moreProfession.isEmpty { moreFields(sections.moreProfession) }
            }
            .padding(.top, Spacing.md)
        } label: {
            sectionLabel("visitForm.section.profession", identifier: "visitForm.section.profession")
        }
        .tint(Palette.ink)
    }

    private func resultSection(_ fields: [TreatmentFormField]) -> some View {
        DisclosureGroup(isExpanded: $showsResult) {
            VStack(alignment: .leading, spacing: Spacing.lg) {
                TreatmentResultPicker(result: Binding(get: { viewModel.draft.result },
                                                      set: { viewModel.setResult($0) }))
                    .disabled(viewModel.isLocked)
                ForEach(fields) { field in input(field) }
            }
            .padding(.top, Spacing.md)
        } label: {
            sectionLabel("visitForm.section.result", identifier: "visitForm.section.result")
        }
        .tint(Palette.ink)
    }

    private func guidanceSection(_ fields: [TreatmentFormField]) -> some View {
        DisclosureGroup(isExpanded: $showsGuidance) {
            VStack(alignment: .leading, spacing: Spacing.lg) {
                ForEach(fields) { field in input(field) }
                VisitNextSessionPicker(viewModel: viewModel)
            }
            .padding(.top, Spacing.md)
        } label: {
            sectionLabel("visitForm.section.guidance", identifier: "visitForm.section.guidance")
        }
        .tint(Palette.ink)
    }

    /// Her own answers of the client's last visit for this service, one tap away; only empty fields are filled.
    private var sameAsLastVisit: some View {
        VStack(alignment: .leading, spacing: Spacing.xs) {
            Button(action: viewModel.applyLastVisit) {
                Label { Text(lastVisitTitle) } icon: { Image(icon: .repeatArrows) }
            }
            .buttonStyle(.belloSecondary)
            .accessibilityIdentifier("treatmentFlow.form.sameAsLastButton")
            Text("treatmentFlow.form.sameAsLast.hint").font(Typography.footnote).foregroundStyle(Palette.ink2)
        }
    }

    private var lastVisitTitle: String {
        let day = viewModel.lastVisit.map { viewModel.formatters.shortDate($0.performedAt ?? $0.createdAt) } ?? ""
        return LocalizedStringResource("treatmentFlow.form.sameAsLast", defaultValue: "Same as last visit, \(day)")
            .resolved(in: locale)
    }

    /// The rest of her template, folded: few questions at once, all of them reachable.
    private func moreFields(_ fields: [TreatmentFormField]) -> some View {
        DisclosureGroup(isExpanded: $showsMore) {
            VStack(alignment: .leading, spacing: Spacing.lg) {
                ForEach(fields) { field in input(field) }
            }
            .padding(.top, Spacing.md)
        } label: {
            HStack(spacing: Spacing.xs) {
                Text("treatmentFlow.form.moreFields").font(Typography.bodyStrong).foregroundStyle(Palette.ink)
                Text(verbatim: viewModel.formatters.number(fields.count))
                    .font(Typography.meta).foregroundStyle(Palette.ink2)
                Spacer(minLength: 0)
            }
            .frame(minHeight: Spacing.gloveTarget)
            .contentShape(Rectangle())
            // On the label: an identifier on the group would replace the fields' own.
            .accessibilityIdentifier("treatmentFlow.form.moreFields")
        }
        .tint(Palette.ink)
    }

    /// A section's disclosure title. The glove-size frame is on the label, so the whole row opens the section, not
    /// only the line of text (F2-15, a 34 pt target).
    private func sectionLabel(_ title: LocalizedStringKey, identifier: String) -> some View {
        Text(title)
            .font(Typography.section)
            .foregroundStyle(Palette.ink)
            .frame(maxWidth: .infinity, minHeight: Spacing.gloveTarget, alignment: .leading)
            .contentShape(Rectangle())
            .accessibilityAddTraits(.isHeader)
            .accessibilityIdentifier(identifier)
    }

    private func input(_ field: TreatmentFormField) -> some View {
        VStack(alignment: .leading, spacing: Spacing.xs) {
            TreatmentFieldInput(
                field: field, value: binding(for: field.key), suggestions: viewModel.productSuggestions(for: field),
                hasError: viewModel.showsValidation && viewModel.issue(forNumberField: field.key),
                choices: viewModel.choices(for: field), textSuggestions: viewModel.quickTags(for: field),
                onAddOption: addOption(for: field), onRemoveOption: removeOption(for: field),
                editing: TreatmentOptionEditing(form: viewModel, field: field)
            )
            if field.isRequired, !viewModel.isFinalized { requiredNote(field) }
        }
        .disabled(viewModel.isLocked)
    }

    /// Her template needs this field to finalize. Said quietly until she tries to finalize without it; a draft is
    /// saved either way.
    @ViewBuilder
    private func requiredNote(_ field: TreatmentFormField) -> some View {
        if viewModel.showsValidation, viewModel.issues.contains(.missingRequired(key: field.key)) {
            Text("visitForm.required.missing")
                .font(Typography.meta).foregroundStyle(Palette.coralText)
                .accessibilityIdentifier("visitForm.required.missing.\(field.key)")
        } else {
            Text("visitForm.required").font(Typography.footnote).foregroundStyle(Palette.ink2)
        }
    }

    /// Quick answers and "+ Add" for every list: a written field's answers (one line each), products and her fields'
    /// choices. Fixed answers (yes or no, a number), the quick note and what to remember next time get none.
    private func addOption(for field: TreatmentFormField) -> ((String, Bool) -> Void)? {
        guard !viewModel.isLocked else { return nil }
        switch (field.role, field.input) {
        case (.notes, _), (.nextVisitReminder, _), (_, .number), (_, .yesNo): return nil
        case (_, .products): return { viewModel.addProduct($0, save: $1, fieldKey: field.key) }
        case (_, .choice), (_, .multiChoice): return { viewModel.addChoice($0, save: $1, field: field) }
        case (_, .text): return { viewModel.addTag($0, save: $1, field: field) }
        }
    }

    /// A quick answer tapped again takes its line out of a written field.
    private func removeOption(for field: TreatmentFormField) -> ((String) -> Void)? {
        guard !viewModel.isLocked, case .text = field.input, field.role != .notes, field.role != .nextVisitReminder
        else { return nil }
        return { viewModel.removeTag($0, field: field) }
    }

    @ViewBuilder
    private var bottomBar: some View {
        if viewModel.isLocked {
            FlowBottomBar {
                Button(action: onCancel) { Text("treatmentFlow.saved.done") }
                    .buttonStyle(.belloPrimary)
                    .accessibilityIdentifier("treatmentFlow.form.doneButton")
            }
        } else {
            FlowBottomBar {
                Button { viewModel.finalizeTapped() } label: {
                    Text(viewModel.isFinalized ? "visitForm.saveChanges" : "visitForm.finalize")
                }
                .buttonStyle(.belloPrimary)
                // The spinner is for her own finalize; while a draft autosaves the button only waits, so a tap never
                // races that save.
                .buttonLoading(viewModel.isSaving && viewModel.autosave != .saving)
                .disabled(viewModel.isSaving && viewModel.autosave == .saving)
                .accessibilityIdentifier("treatmentFlow.form.saveButton")
                Text("visitForm.finalize.hint")
                    .font(Typography.footnote).foregroundStyle(Palette.ink2)
                    .multilineTextAlignment(.center)
            }
        }
    }

    private func binding(for key: String) -> Binding<String> {
        Binding(get: { viewModel.draft.value(for: key) }, set: { viewModel.set($0, for: key) })
    }
}
