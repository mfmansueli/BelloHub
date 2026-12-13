//
//  VisitFormStepView.swift
//  BelloHub
//

import SwiftUI

/// "Register visit", the root of the flow (D163, D172): who it is for and what to be careful about in the bar; the
/// photos; and the service and her fields on one line, one open at a time, with the next empty one always a touch
/// away in the bottom bar. Every change is saved as a draft a moment later, which a pill says for a moment; "Finalize"
/// is her decision and starts the 24-hour lock. Nothing is required to save a draft.
struct VisitFormStepView: View {
    @Bindable var viewModel: TreatmentFlowViewModel
    let onCancel: () -> Void
    /// What closing asks, put on the close button so the question opens from it.
    let closeQuestions: TreatmentFlowHost.CloseQuestions

    @Environment(\.locale) private var locale
    @Environment(\.motionPolicy) private var policy
    @State private var sheet: VisitFormSheet?
    @State private var settings = SystemSettingsOpener()
    @State private var openID: String?
    /// The last field she was in, open or not, so Next goes on from there.
    @State private var lastID: String?
    @State private var showsMore = false
    @State private var writing: VisitWriting?
    @State private var newField: NewRecordFieldRequest?
    @State private var editedField: TreatmentFormField?
    /// "Draft saved at 11:04", for a moment after a save (`VisitSavedPill`).
    @State private var savedPill: VisitSavedPill?
    /// She goes on without saying which service it was.
    @State private var skipsService = false

    private static let missingAnchor = "visitForm.missing"
    /// Where the open field stops: under the bar, with the field before it still in sight.
    private static let openAnchor = UnitPoint(x: 0.5, y: 0.2)

    var body: some View {
        content
            .onClientMist(viewModel.clientID)
            // The client stands in the bar (`ClientBarHeader`); the title stays for VoiceOver and the app switcher.
            .navigationTitle(Text("visitForm.navTitle"))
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

    // MARK: - Form

    private var form: some View {
        let line = viewModel.line(showsMore: showsMore)
        return ScrollViewReader { scroll in
            ScrollView {
                VStack(alignment: .leading, spacing: Spacing.lg) {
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
            .overlay(alignment: .top) { savedPillView }
            .onChange(of: viewModel.autosave) { _, state in showSaved(state) }
            .task(id: savedPill) { await hideSavedPill() }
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

    /// "Draft saved at 11:04" under the bar for a moment; a failed save says so above the bottom bar instead.
    @ViewBuilder
    private var savedPillView: some View {
        if let savedPill, viewModel.autosave != .failed {
            ToastPill(
                glyph: .done,
                message: VisitAutosaveText.saved(
                    at: savedPill.savedAt, isFinalized: viewModel.isFinalized, phoneClock: viewModel.phoneClock
                ),
                identifierPrefix: "visitForm.savedPill",
                onDismiss: { self.savedPill = nil },
                canSwipeAway: false
            )
            .padding(.horizontal, Spacing.gutter)
            .padding(.top, Spacing.sm)
            .transition(MotionChange.rowTransition(policy: policy))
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
        VisitSignHereCard(viewModel: viewModel) { sheet = .about }
        if viewModel.marksMissing { missingNotice }
        VisitFieldsLine(
            viewModel: viewModel, line: line, openID: openID, showsMore: $showsMore, onTap: { tap($0, in: line) },
            onWrite: { write($0, in: line) }, onNewField: { newField = viewModel.newFieldRequest },
            onEditField: { editedField = $0 }, onOpenSheet: { sheet = $0 }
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
        if viewModel.loadState == .ready, let client = viewModel.client {
            ToolbarItem(placement: .principal) {
                ClientBarHeader(
                    client: client, alert: viewModel.summary?.alert(in: locale), identifier: "visitForm.navClient",
                    hint: "clientRecord.about.readOnly"
                ) { sheet = .about }
            }
        }
        ToolbarItem(placement: .cancellationAction) {
            Button(role: .close, action: onCancel)
                .accessibilityIdentifier("treatmentFlow.register.cancelButton")
                .keyboardShortcut(.cancelAction)
                .modifier(closeQuestions)
        }
        if viewModel.loadState == .ready, !viewModel.isLocked, offersDictation {
            ToolbarItem(placement: .primaryAction) { dictate }
        }
        if viewModel.loadState == .ready, hasMenu {
            ToolbarItem(placement: .primaryAction) { menu }
        }
    }

    /// Decision 5 (D298): Dictate always sits in the bar's corner. Without the microphone the door stays and says
    /// what is missing, with Settings one tap away; where dictation cannot work at all (no on-device support, a
    /// language it does not know) there is no door.
    private var offersDictation: Bool {
        switch viewModel.registerOffer {
        case .voiceAndManual, .manualOnly(.permissionDenied): true
        case .manualOnly: false
        }
    }

    @ViewBuilder
    private var dictate: some View {
        if viewModel.registerOffer == .voiceAndManual {
            Button { viewModel.startListening() } label: {
                Label { Text("visitForm.dictate") } icon: { Image(icon: .mic) }
            }
            .accessibilityIdentifier("treatmentFlow.register.voiceButton")
        } else {
            Menu {
                Text("treatmentFlow.mic.off")
                Button { openSettings() } label: { Text("treatmentFlow.camera.denied.settings") }
                    .accessibilityIdentifier("treatmentFlow.register.micSettingsButton")
            } label: {
                Label { Text("visitForm.dictate") } icon: { Image(icon: .mic) }
            }
            .accessibilityIdentifier("treatmentFlow.register.voiceButton")
        }
    }

    /// The visit is saved first: iOS may restart Bello Hub when she changes a permission.
    private func openSettings() {
        Task {
            guard await viewModel.saveBeforeLeaving() else { return }
            settings.openSettings()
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

// MARK: - Saved pill

extension VisitFormStepView {
    /// `-uiToastHold` (DEBUG) keeps the pill as long as a toast, so a UI test can read it.
    private static var holdsPill: Bool {
        #if DEBUG
        LaunchOptions.current.uiToastHold
        #else
        false
        #endif
    }

    private func showSaved(_ state: AutosaveState) {
        let next = VisitSavedPill.next(after: state, current: savedPill, now: .now, holds: Self.holdsPill)
        guard next != savedPill else { return }
        withAnimation(MotionChange.animation(.fade, policy: policy)) { savedPill = next }
    }

    private func hideSavedPill() async {
        guard let pill = savedPill else { return }
        try? await Task.sleep(for: .seconds(pill.remaining(at: .now)))
        guard !Task.isCancelled, savedPill == pill else { return }
        withAnimation(MotionChange.animation(.fade, policy: policy)) { savedPill = nil }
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
