//
//  VisitFormStepView.swift
//  BelloHub
//

import SwiftUI

/// "Register visit", the root of the flow, as the approved prototype draws it (VISIT-1, 2026-11-30): who it is for,
/// with what is important to know; the service and the plan, each with "Change"; "Dictate" and "Use as base" stacked
/// full width; the photos; then what was done, how it went and the next steps, each field
/// labeled like the record's own fields, with "needed" on the ones her template needs to finalize. Every change is
/// saved as a draft a moment later; "Finalize" is her decision and starts the 24-hour lock. Nothing is required to save
/// a draft.
struct VisitFormStepView: View {
    @Bindable var viewModel: TreatmentFlowViewModel
    let onCancel: () -> Void
    /// What closing asks, put on the close button so the question opens from it.
    let closeQuestions: TreatmentFlowHost.CloseQuestions

    @Environment(\.locale) private var locale
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var showsMore = false
    @State private var changesService = false
    @State private var changesPlan = false
    @State private var reuses = false
    @State private var showsAbout = false
    @State private var newField: NewRecordFieldRequest?

    private static let missingAnchor = "visitForm.missing"

    var body: some View {
        content
            .background(Palette.bg)
            .navigationTitle(Text("visitForm.navTitle"))
            .navigationSubtitle(Text(verbatim: subtitle))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(role: .close, action: onCancel)
                        .accessibilityIdentifier("treatmentFlow.register.cancelButton")
                        .keyboardShortcut(.cancelAction)
                        .modifier(closeQuestions)
                }
            }
            .belloSheet(isPresented: $changesService) { VisitServiceSheet(viewModel: viewModel) }
            .belloSheet(isPresented: $changesPlan) { VisitPlanSheet(viewModel: viewModel) }
            .belloSheet(isPresented: $reuses) { reuseSheet }
    }

    @ViewBuilder
    private var content: some View {
        if viewModel.loadState == .ready {
            form
        } else {
            TreatmentFlowStateView(state: viewModel.loadState, onRetry: viewModel.reload, onClose: onCancel)
        }
    }

    private var subtitle: String {
        guard viewModel.loadState == .ready else { return "" }
        return VisitAutosaveText.subtitle(
            viewModel.autosave, isFinalized: viewModel.isFinalized,
            hasStoredDraft: viewModel.savedRecord?.isDraft == true, phoneClock: viewModel.phoneClock
        )
    }

    // MARK: - Form

    private var form: some View {
        ScrollViewReader { scroll in
            fields(scroll)
                .onChange(of: viewModel.newFieldKey) { _, key in reveal(key, in: scroll) }
                .onChange(of: showsMissing) { _, shows in if shows { revealMissing(in: scroll) } }
        }
        .newRecordField($newField) { field in viewModel.fieldCreated(field) }
    }

    private func fields(_ scroll: ScrollViewProxy) -> some View {
        let sections = viewModel.sections
        return ScrollView {
            VStack(alignment: .leading, spacing: Spacing.lg) {
                if viewModel.autosave == .failed { VisitNotSavedLine { viewModel.retryAutosave() } }
                clientHeader
                topCard
                notices
                actions
                VisitPhotosSection(viewModel: viewModel)
                if showsMissing { missingNotice }
                doneSection(sections)
                howItWentSection(sections.result)
                nextSection(sections.guidance)
                if !viewModel.isLocked { newFieldRow }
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
        .safeAreaInset(edge: .bottom) { bottomBar(scroll) }
    }

    /// Who the visit is for, with what to be careful about and to remember, so it is never missed while she writes
    /// (10B). Tapping it opens everything about the client over the form, to read; the draft stays where it is.
    @ViewBuilder
    private var clientHeader: some View {
        if let client = viewModel.client, let summary = viewModel.summary {
            AboutClientStrip(
                firstName: client.firstName, summary: summary, onOpen: { showsAbout = true }
            )
            .belloSheet(isPresented: $showsAbout, onDismiss: viewModel.refreshClient) {
                AboutClientSheet(
                    client: client, summary: summary, fields: viewModel.answeredClientFields,
                    formatters: viewModel.formatters, now: viewModel.now()
                )
            }
        }
    }

    /// The service (with when and which booking) and the plan, each with "Change".
    private var topCard: some View {
        ListCard(dividerInset: Spacing.md) {
            VisitChangeRow(
                icon: .scissors, area: .rest, title: viewModel.serviceRowTitle, subtitle: viewModel.serviceSubtitle,
                canChange: viewModel.canChangeServiceRow, isUnset: viewModel.asksService,
                identifier: "visitForm.servicePicker"
            ) { changesService = true }
            if !viewModel.planChoices.isEmpty {
                VisitChangeRow(
                    icon: .layers, area: .clients, title: viewModel.planRowTitle, subtitle: viewModel.planRowSubtitle,
                    canChange: !viewModel.isLocked, identifier: "visitForm.planPicker"
                ) { changesPlan = true }
            }
        }
    }

    /// The notices above the fields. Kept out of `form` so the type checker resolves each
    /// call on its own: the long builder with a method reference in a ternary was "ambiguous use of init".
    @ViewBuilder
    private var notices: some View {
        // Level 2 (D125): the lock needs an action, not urgently; the row sends her to the visit's details, where a
        // correction is one tap (WORK-26). What the lock still allows is its VoiceOver hint.
        if viewModel.isLocked {
            ActionLine(
                text: Text("visitForm.locked.title"), actionTitle: Text("visitForm.locked.openDetails"),
                identifier: "visitForm.lockedNotice.openDetailsButton", hint: Text("visitForm.locked.message")
            ) { viewModel.path.append(.record) }
        }
        // A failed save is already the autosave line with "Try again" (level 2): its card would say it twice.
        if let failure = viewModel.failure, failure != .save || viewModel.autosave != .failed {
            failureNotice(failure)
        }
        if viewModel.heardNothing {
            StatusLine(
                text: Text(verbatim: [
                    LocalizedStringResource("treatmentFlow.register.heardNothing.title").resolved(in: locale),
                    LocalizedStringResource("treatmentFlow.register.heardNothing.message").resolved(in: locale)
                ].joined(separator: " ")),
                icon: .mic
            )
            .accessibilityIdentifier("treatmentFlow.register.heardNothing")
        }
    }

    private var showsMissing: Bool {
        viewModel.showsValidation && !viewModel.missingFieldNames.isEmpty && !viewModel.isFinalized
    }

    /// "Still to fill in: Procedure and Products", right above what was done, where the form scrolls to (10K). The
    /// draft is saved either way. A validation line, never a box (level 1, D125); each field's "needed" turns the same
    /// color.
    private var missingNotice: some View {
        let names = viewModel.formatters.list(viewModel.missingFieldNames.map(BidiIsolate.wrap))
        let title = LocalizedStringResource("visitForm.missing.title", defaultValue: "Still to fill in: \(names)")
        let message = LocalizedStringResource("visitForm.required.missing")
        return StatusLine(
            text: Text(verbatim: "\(title.resolved(in: locale)) \(message.resolved(in: locale))"),
            icon: .alert, tone: .warning
        )
        .id(Self.missingAnchor)
        .accessibilityIdentifier("visitForm.missingNotice")
    }

    /// Only a failed save is retried; the autosave line retries it too.
    private func failureNotice(_ failure: TreatmentFlowViewModel.Failure) -> some View {
        let retry: (() -> Void)? = failure == .save ? { viewModel.retryAutosave() } : nil
        return TreatmentFailureNotice(failure: failure, onRetry: retry, onDismiss: { viewModel.failure = nil })
    }

    /// "Dictate" and "Use as base", full width and stacked (the owner rejected tiles).
    @ViewBuilder
    private var actions: some View {
        let dictates = viewModel.registerOffer == .voiceAndManual && !viewModel.isLocked
        if dictates || viewModel.reuseSource != nil {
            VStack(spacing: Spacing.sm) {
                if dictates {
                    Button { viewModel.startListening() } label: {
                        Label { Text("visitForm.dictate") } icon: { Image(icon: .mic) }
                    }
                    .buttonStyle(.belloSecondary)
                    .accessibilityIdentifier("treatmentFlow.register.voiceButton")
                }
                if viewModel.reuseSource != nil {
                    Button { reuses = true } label: {
                        Label { Text("reuseVisit.title") } icon: { Image(icon: .copy) }
                    }
                    .buttonStyle(.belloSecondary)
                    .accessibilityIdentifier("treatmentFlow.form.reuseButton")
                }
            }
        }
    }

    @ViewBuilder
    private var reuseSheet: some View {
        if let source = viewModel.reuseSource {
            let day = viewModel.formatters.dayMonth(source.performedAt ?? source.createdAt)
            ReuseVisitSheet(
                record: source, startTitle: "reuseVisit.use",
                intro: Text(spoken: LocalizedStringResource(
                    "reuseVisit.intro.fillsEmpty",
                    defaultValue: "Only empty fields are filled, from \(day)."
                ), locale: locale)
            ) { parts in
                viewModel.applyReuse(parts)
                reuses = false
            }
        }
    }

    @ViewBuilder
    private func bottomBar(_ scroll: ScrollViewProxy) -> some View {
        if viewModel.isLocked {
            FlowBottomBar {
                Button(action: onCancel) { Text("treatmentFlow.saved.done") }
                    .buttonStyle(.belloPrimary)
                    .accessibilityIdentifier("treatmentFlow.form.doneButton")
            }
        } else {
            FlowBottomBar {
                Button {
                    viewModel.finalizeTapped()
                    if showsMissing { revealMissing(in: scroll) }
                } label: {
                    Text(viewModel.isFinalized ? "visitForm.saveChanges" : "visitForm.finalizeShort")
                }
                .buttonStyle(.belloPrimary)
                // The spinner is for her own finalize; a tap while a draft or a photo still saves waits for that save.
                .buttonLoading(viewModel.isFinalizing)
                .accessibilityIdentifier("treatmentFlow.form.saveButton")
            }
        }
    }

    private func input(_ field: TreatmentFormField) -> some View {
        VisitFormFieldView(viewModel: viewModel, field: field)
    }
}

// MARK: - Sections

extension VisitFormStepView {
    private func doneSection(_ sections: VisitFormSections) -> some View {
        section("visitDetail.group.done", identifier: "visitForm.section.profession") {
            ForEach(sections.profession) { field in input(field) }
            if let note = sections.quickNote { input(note) }
            if !sections.moreProfession.isEmpty { moreFields(sections.moreProfession) }
        }
    }

    private func howItWentSection(_ fields: [TreatmentFormField]) -> some View {
        section("visitForm.section.howItWent", identifier: "visitForm.section.result") {
            TreatmentResultPicker(result: Binding(get: { viewModel.draft.result }, set: { viewModel.setResult($0) }))
                .disabled(viewModel.isLocked)
            ForEach(fields.filter(showsInHowItWent)) { field in input(field) }
        }
    }

    private func nextSection(_ fields: [TreatmentFormField]) -> some View {
        section("visitForm.section.next", identifier: "visitForm.section.guidance") {
            ForEach(fields) { field in input(field) }
            VisitNextSessionPicker(viewModel: viewModel)
        }
    }

    /// The reaction asks only after "Reaction", or when it already has words (`VisitFormSections.showsReaction`).
    private func showsInHowItWent(_ field: TreatmentFormField) -> Bool {
        field.role != .reaction
            || VisitFormSections.showsReaction(result: viewModel.draft.result,
                                               value: viewModel.draft.value(for: field.key))
    }

    private func section<Content: View>(
        _ title: LocalizedStringKey, identifier: String, @ViewBuilder content: () -> Content
    ) -> some View {
        VStack(alignment: .leading, spacing: Spacing.lg) {
            SectionHeader(title: Text(title), placement: .inline, identifier: identifier)
            content()
        }
        .padding(.top, Spacing.sm)
    }

    /// A field she misses, made without leaving the form (10D). It is of each visit, and what she wrote stays.
    private var newFieldRow: some View {
        Button {
            newField = NewRecordFieldRequest(place: .visit, profession: viewModel.profile.profile?.professions.first)
        } label: {
            AddRowLabel(title: "visitForm.newField", detail: "visitForm.newField.detail")
                .padding(.horizontal, Spacing.md)
                .frame(maxWidth: .infinity, alignment: .leading)
                .belloCard()
        }
        .buttonStyle(.belloRow)
        .accessibilityElement(children: .combine)
        .accessibilityIdentifier("visitForm.newField")
    }

    /// The field just made comes on screen, even from the folded part, marked until she leaves the form.
    private func reveal(_ key: String?, in scroll: ScrollViewProxy) {
        guard let key else { return }
        if viewModel.sections.moreProfession.contains(where: { $0.key == key }) { showsMore = true }
        // After the sheet is gone and the fold is open, so the field has its place.
        Task {
            withAnimation(reduceMotion ? nil : .default) { scroll.scrollTo(key, anchor: .center) }
        }
    }

    /// Finalize takes her to what is missing (10K), on the first tap and on every other.
    private func revealMissing(in scroll: ScrollViewProxy) {
        Task {
            withAnimation(reduceMotion ? nil : .default) { scroll.scrollTo(Self.missingAnchor, anchor: .top) }
        }
    }

    /// The rest of her template, folded: few questions at once, all of them reachable.
    private func moreFields(_ fields: [TreatmentFormField]) -> some View {
        DisclosureGroup(isExpanded: $showsMore) {
            VStack(alignment: .leading, spacing: Spacing.lg) {
                ForEach(fields) { field in input(field) }
            }
            .padding(.top, Spacing.md)
        } label: {
            Text(spoken: LocalizedStringResource(
                "visitForm.moreFields", defaultValue: "More fields (\(viewModel.formatters.number(fields.count)))"
            ), locale: locale)
            .font(Typography.bodyStrong).foregroundStyle(Palette.roseText)
            .frame(maxWidth: .infinity, minHeight: Spacing.gloveTarget, alignment: .leading)
            .contentShape(Rectangle())
            // On the label: an identifier on the group would replace the fields' own.
            .accessibilityIdentifier("treatmentFlow.form.moreFields")
        }
        .tint(Palette.roseText)
    }
}
