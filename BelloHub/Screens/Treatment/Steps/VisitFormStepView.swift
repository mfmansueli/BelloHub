//
//  VisitFormStepView.swift
//  BelloHub
//

import SwiftUI

/// "Register visit", the root of the flow (D163): who it is for, with what to be careful about; the service; the
/// photos; and her fields on one line, one open at a time, with the next empty one always a touch away in the bar.
/// Every change is saved as a draft a moment later; "Finalize" is her decision and starts the 24-hour lock. Nothing is
/// required to save a draft.
struct VisitFormStepView: View {
    @Bindable var viewModel: TreatmentFlowViewModel
    let onCancel: () -> Void
    /// What closing asks, put on the close button so the question opens from it.
    let closeQuestions: TreatmentFlowHost.CloseQuestions

    @Environment(\.locale) private var locale
    @Environment(\.motionPolicy) private var policy
    @State private var sheet: VisitFormSheet?
    @State private var openID: String?
    /// The last field she was in, open or not, so Next goes on from there.
    @State private var lastID: String?
    @State private var showsMore = false
    @State private var writing: VisitWriting?
    @State private var newField: NewRecordFieldRequest?
    @State private var editedField: TreatmentFormField?
    @State private var isTopVisible = true
    /// She goes on without saying which service it was.
    @State private var skipsService = false

    private static let missingAnchor = "visitForm.missing"
    /// Where the open field stops: under the thin header, with the field before it still in sight.
    private static let openAnchor = UnitPoint(x: 0.5, y: 0.2)

    var body: some View {
        content
            .onClientMist(viewModel.clientID)
            .navigationTitle(Text("visitForm.navTitle"))
            .navigationSubtitle(Text(verbatim: subtitle))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar { toolbar }
            .belloSheet(item: $sheet, onDismiss: viewModel.refreshClient) { sheet in
                VisitFormSheetContent(sheet: sheet, viewModel: viewModel)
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

    private var subtitle: String {
        guard viewModel.loadState == .ready else { return "" }
        return VisitAutosaveText.subtitle(
            viewModel.autosave, isFinalized: viewModel.isFinalized,
            hasStoredDraft: viewModel.savedRecord?.isDraft == true, phoneClock: viewModel.phoneClock
        )
    }

    // MARK: - Form

    private var form: some View {
        let line = viewModel.line(showsMore: showsMore)
        return ScrollViewReader { scroll in
            ScrollView {
                VStack(alignment: .leading, spacing: Spacing.lg) {
                    top
                    if choosesService {
                        VisitServiceChoice(viewModel: viewModel) { skipsService = true }
                    } else {
                        fields(line)
                    }
                }
                .padding(.horizontal, Spacing.gutter)
                .padding(.vertical, Spacing.md)
            }
            .scrollDismissesKeyboard(.interactively)
            .accessibilityIdentifier("treatmentFlow.form")
            .safeAreaInset(edge: .bottom, spacing: 0) { if !choosesService { bottomBar(line) } }
            .overlay(alignment: .top) { thinHeader }
            .onChange(of: openID) { _, id in reveal(id, in: scroll) }
            .onChange(of: viewModel.newFieldKey) { _, key in openNewField(key) }
            .onChange(of: viewModel.marksMissing) { _, shows in
                if shows { revealMissing(in: scroll) }
            }
        }
        .newRecordField($newField) { field in viewModel.fieldCreated(field) }
        .modifier(VisitFieldEditor(form: viewModel, field: $editedField))
        .belloSheet(item: $writing) { writing in
            VisitWritingPage(viewModel: viewModel, writing: writing, alert: viewModel.summary?.alert(in: locale))
        }
    }

    /// The fields depend on the service, so it comes first; a record with something in it goes on as it is.
    private var choosesService: Bool {
        viewModel.asksService && viewModel.canPickService && viewModel.savedRecord == nil && !viewModel.hasContent
            && !skipsService
    }

    private var top: some View {
        VisitFormTop(viewModel: viewModel, hidesPills: choosesService) { sheet = $0 }
            .onScrollVisibilityChange(threshold: 0.2) { isTopVisible = $0 }
    }

    @ViewBuilder
    private var thinHeader: some View {
        if !isTopVisible, let client = viewModel.client {
            VisitThinHeader(
                name: client.name, ownerID: client.id, alert: viewModel.summary?.alert(in: locale)
            )
            .transition(.opacity)
        }
    }

    @ViewBuilder
    private func fields(_ line: VisitLine) -> some View {
        VisitFormNotices(viewModel: viewModel)
        if viewModel.repeatCount > 0, let source = viewModel.reuseSource {
            VisitRepeatCard(
                day: viewModel.formatters.dayMonth(source.performedAt ?? source.createdAt),
                count: viewModel.repeatCount, onRepeat: viewModel.repeatLast
            )
        }
        VisitPhotosSection(viewModel: viewModel)
        if viewModel.marksMissing { missingNotice }
        VisitFieldsLine(
            viewModel: viewModel, line: line, openID: openID, showsMore: $showsMore, onTap: { tap($0, in: line) },
            onWrite: { write($0, in: line) }, onNewField: { newField = viewModel.newFieldRequest },
            onEditField: { editedField = $0 }
        )
        if viewModel.showsValidation, viewModel.issues.contains(.nothingToSave) {
            Text("treatmentFlow.form.error.empty").font(Typography.meta).foregroundStyle(Palette.coralText)
                .accessibilityIdentifier("treatmentFlow.form.emptyError")
        }
    }

    /// "Still to fill in: Procedure and Products", right above the line, where the form scrolls to (10K). The draft is
    /// saved either way. A validation line, never a box (level 1, D125); each such field says the same on the line.
    private var missingNotice: some View {
        let names = viewModel.formatters.list(viewModel.missingFieldNames.map(BidiIsolate.wrap))
        let title = LocalizedStringResource("visitForm.missing.title", defaultValue: "Still to fill in: \(names)")
        let message = LocalizedStringResource("visitForm.required.missing")
        return Label {
            Text(verbatim: "\(title.resolved(in: locale)) \(message.resolved(in: locale))")
                .fixedSize(horizontal: false, vertical: true)
        } icon: {
            Image(icon: .alert).iconFont(14, weight: .semibold)
        }
        .font(Typography.metaStrong)
        .foregroundStyle(Palette.amberDeepText)
        .accessibilityElement(children: .combine)
        .id(Self.missingAnchor)
        .accessibilityIdentifier("visitForm.missingNotice")
    }

    /// A draft that did not save sits right above the bar, so Try again is in view however far she scrolled (board 19).
    private func bottomBar(_ line: VisitLine) -> some View {
        VStack(spacing: 0) {
            if viewModel.autosave == .failed {
                VisitNotSavedLine { viewModel.retryAutosave() }
                    .transition(.opacity)
            }
            dock(line)
        }
    }

    @ViewBuilder
    private func dock(_ line: VisitLine) -> some View {
        if viewModel.isLocked {
            FloatingDock {
                Button(action: onCancel) { Text("treatmentFlow.saved.done") }
                    .buttonStyle(.belloPrimary)
                    .accessibilityIdentifier("treatmentFlow.form.doneButton")
            }
        } else {
            VisitBottomBar(
                line: line, nextName: line.next(after: lastID).map(name), missingName: line.missing.first.map(name),
                isFinalized: viewModel.isFinalized, isFinalizing: viewModel.isFinalizing,
                onNext: { if let next = line.next(after: lastID) { open(next, in: line) } },
                onMissing: { if let missing = line.missing.first { open(missing, in: line) } },
                onFinalize: viewModel.finalizeTapped
            )
        }
    }

    private func name(_ entry: VisitLine.Entry) -> String {
        switch entry.kind {
        case .field(let field): field.name
        case .result: LocalizedStringResource("visitForm.section.howItWent").resolved(in: locale)
        case .nextVisit: LocalizedStringResource("treatmentFlow.next.interval").resolved(in: locale)
        }
    }

    // MARK: - Toolbar

    @ToolbarContentBuilder
    private var toolbar: some ToolbarContent {
        ToolbarItem(placement: .cancellationAction) {
            Button(role: .close, action: onCancel)
                .accessibilityIdentifier("treatmentFlow.register.cancelButton")
                .keyboardShortcut(.cancelAction)
                .modifier(closeQuestions)
        }
        if viewModel.loadState == .ready, hasMenu {
            ToolbarItem(placement: .primaryAction) { menu }
        }
    }

    private var canDeleteDraft: Bool { viewModel.savedRecord?.isDraft == true }
    private var hasMenu: Bool { canDeleteDraft || viewModel.reuseSource != nil }

    private var menu: some View {
        Menu {
            if viewModel.reuseSource != nil {
                Button { sheet = .reuse } label: {
                    Label { Text("visitForm.menu.chooseRepeat") } icon: { Image(icon: .copy) }
                }
                .accessibilityIdentifier("treatmentFlow.form.chooseReuseButton")
            }
            if canDeleteDraft {
                Button(role: .destructive) { closeQuestions.askToDelete() } label: {
                    Label { Text("visitForm.leave.delete") } icon: { Image(icon: .trash) }
                }
                .accessibilityIdentifier("treatmentFlow.register.deleteDraftButton")
            }
        } label: {
            Label { Text("visitForm.menu") } icon: { Image(icon: .ellipsis) }
        }
        .accessibilityIdentifier("treatmentFlow.register.menu")
    }
}

// MARK: - Moving along the line

extension VisitFormStepView {
    /// A field with only words is written on its page; every other one opens in place, and closes on a second touch.
    private func tap(_ entry: VisitLine.Entry, in line: VisitLine) {
        if openID == entry.id { show(nil) } else { open(entry, in: line) }
    }

    private func open(_ entry: VisitLine.Entry, in line: VisitLine) {
        lastID = entry.id
        if let field = entry.field, field.input == .text, viewModel.quickTags(for: field).isEmpty,
           viewModel.lastTime(field) == nil {
            show(nil)
            write(field.key, in: line)
        } else {
            show(entry.id)
        }
    }

    private func show(_ id: String?) {
        withAnimation(MotionChange.animation(.rows, policy: policy)) { openID = id }
    }

    private func write(_ key: String, in line: VisitLine) {
        writing = VisitWriting.make(
            line, startingAt: key,
            returnName: LocalizedStringResource("treatmentFlow.next.interval").resolved(in: locale)
        )
    }

    private func reveal(_ id: String?, in scroll: ScrollViewProxy) {
        guard let id else { return }
        // After the one before has closed and this one is open, so it has its place.
        Task {
            withAnimation(MotionChange.animation(.settle, policy: policy)) {
                scroll.scrollTo(id, anchor: Self.openAnchor)
            }
        }
    }

    /// The field just made opens in its place, even from the folded part.
    private func openNewField(_ key: String?) {
        guard let key else { return }
        if viewModel.sections.moreProfession.contains(where: { $0.key == key }) { showsMore = true }
        lastID = key
        show(key)
    }

    /// Finalize takes her to what is missing (10K), with the folded fields open when one of them is needed.
    private func revealMissing(in scroll: ScrollViewProxy) {
        if viewModel.sections.moreProfession.contains(where: { viewModel.missingKeys.contains($0.key) }) {
            showsMore = true
        }
        show(nil)
        Task {
            withAnimation(MotionChange.animation(.settle, policy: policy)) {
                scroll.scrollTo(Self.missingAnchor, anchor: .top)
            }
        }
    }
}
