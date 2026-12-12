//
//  FormBuilderViewModel+Draft.swift
//  BelloHub
//

import Foundation

/// The draft: kept a moment after every change, apart from her forms, and opened again where she stopped.
extension FormBuilderViewModel {
    // MARK: - Opening

    /// The editor she had open when she stopped opens again, half-written as it was; a copy is kept as a draft at
    /// once. Once, when the screen appears.
    func resume() {
        guard let kept = resumed else {
            if isCopy, autosave == .idle { changed() }
            return
        }
        resumed = nil
        guard !isReadOnly else {
            // Without Pro nothing opens, and what was half written stays in the draft.
            (openQuestion, openIndicator) = (kept.openQuestion, kept.openIndicator)
            return
        }
        if let open = kept.openQuestion {
            openQuestion = open
            let original = draft.question(open.question.id)
                ?? CustomFormQuestion(id: open.question.id, text: "", kind: .text)
            editedQuestion = QuestionEdit(question: open.question, original: original, number: open.number)
        } else if let open = kept.openIndicator {
            openIndicator = open
            let original = draft.indicators.first { $0.id == open.indicator.id }
                ?? FormIndicator(id: open.indicator.id, name: "", ranges: [])
            editedIndicator = IndicatorEdit(indicator: open.indicator, original: original, isNew: open.isNew)
        }
    }

    // MARK: - Draft

    /// Called after every change on the form: keeps it a moment later. Also when Pro ends meanwhile: what she wrote is
    /// hers.
    func changed() {
        guard !isFinished else { return }
        // Typing stops at the cap, so nothing she sees is cut later on save.
        let capped = CustomFormRules.cappingWords(draft)
        if capped != draft { draft = capped }
        autosave = .saving
        autosaveTask?.cancel()
        let delay = autosaveDelay
        autosaveTask = Task { [weak self] in
            try? await Task.sleep(for: delay)
            guard !Task.isCancelled else { return }
            await self?.keepNow()
        }
    }

    /// What she is writing in the question editor, kept like the rest.
    func questionDraftChanged(_ question: CustomFormQuestion, number: Int?) {
        openQuestion = CustomFormDraft.OpenQuestion(question: question, number: number)
        changed()
    }

    /// What she is writing in the indicator editor, kept like the rest.
    func indicatorDraftChanged(_ indicator: FormIndicator, isNew: Bool) {
        openIndicator = CustomFormDraft.OpenIndicator(indicator: indicator, isNew: isNew)
        changed()
    }

    func retryKeep() {
        Task { await keepNow() }
    }

    /// Keeps what she wrote now (leaving the app, closing, the retry). True when nothing she wrote is at risk.
    @discardableResult
    func keepNow() async -> Bool {
        autosaveTask?.cancel()
        guard !isFinished, !isReadOnly || hasUnkept else { return true }
        // One write at a time, in the order asked: the later one lands last.
        while let running = runningKeep {
            _ = await running.value
            if runningKeep == running { runningKeep = nil }
        }
        let task = Task { await write() }
        runningKeep = task
        let kept = await task.value
        if runningKeep == task { runningKeep = nil }
        return kept
    }

    /// X: closes without asking. False when what she wrote could not be kept: she stays and sees it.
    func close() async -> Bool {
        guard await keepNow() else { return false }
        didClose = true
        if hasDraft { toasts?.showOnReturn(Self.keptMessage) }
        return true
    }

    /// The sheet was swept away: the same as closing it, said on the screen beneath.
    func disappeared() {
        guard !didClose, !isFinished, !isReadOnly || hasUnkept else { return }
        Task {
            guard await keepNow(), hasDraft else { return }
            toasts?.show(Self.keptMessage)
        }
    }

    // MARK: - Private

    private static var keptMessage: String {
        String(interface: LocalizedStringResource("formBuilder.draft.kept"))
    }

    /// Something she wrote has not reached the vault yet.
    private var hasUnkept: Bool { autosave == .saving || autosave == .failed }

    private var hasDraft: Bool { forms.draft(for: draft.formID) != nil }

    /// An editor opened or closed: what is open in it is part of the draft.
    func openEditorChanged() {
        if editedQuestion == nil { openQuestion = nil }
        if editedIndicator == nil { openIndicator = nil }
        if autosave != .idle { changed() }
    }

    private func write() async -> Bool {
        let kept = CustomFormDraft(
            form: draft, baseVersion: baseVersion, openQuestion: openQuestion, openIndicator: openIndicator,
            updatedAt: now()
        )
        do {
            if CustomFormDraftRules.isWorthKeeping(kept, comparedTo: initial) {
                try await forms.keep(kept)
                autosave = .saved(kept.updatedAt)
            } else {
                // Back to how it was (or never touched): there is nothing to keep.
                if forms.draft(for: draft.formID) != nil { try await forms.forgetDraft(of: draft.formID) }
                autosave = .idle
            }
            return true
        } catch {
            autosave = .failed
            return false
        }
    }
}
