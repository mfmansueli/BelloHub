//
//  TreatmentFlowViewModel+Draft.swift
//  BelloHub
//

import Foundation

/// The draft: everything she writes or photographs is saved on its own, a moment after each change, as a draft record
/// in the vault (encrypted, on her iPhone and in her iCloud). Closing the app or the flow loses nothing; the draft is
/// on the client's timeline, on Home and in the alerts until she finalizes it. "Finalize record" is her decision and
/// starts the 24-hour lock. An empty draft is never stored, so opening and closing the flow leaves no trace.
extension TreatmentFlowViewModel {
    // MARK: - Opening

    /// Continues a stored record: its answers, its visit day and its photos.
    func open(_ record: TreatmentRecord) async {
        recordID = record.id
        savedRecord = record
        draft = TreatmentDraftLoader.draft(from: record, fields: reviewFields)
        performedAt = record.performedAt ?? appointment?.startsAt ?? record.createdAt
        aiAssisted = record.aiAssisted
        usedTranscript = record.source == .voice
        // The vault keeps no "last edited" time; a draft says it saves as she writes rather than show a wrong time.
        autosave = record.isDraft ? .idle : .saved(record.finalizedAt ?? record.createdAt)
        let note = draft.value(for: TreatmentFormField.nextSessionKey)
        if let weeks = weekChoices.first(where: { formatters.weeks($0) == note }) {
            nextWeeks = weeks
        }
        guard let repository else { return }
        let stored = ((try? await repository.photos(for: clientID)) ?? [])
            .filter { $0.recordID == record.id }
            .sorted { $0.takenAt < $1.takenAt }
        var loaded: [FlowPhoto] = []
        for photo in stored {
            guard let data = try? await repository.photoData(id: photo.id) else { continue }
            loaded.append(FlowPhoto(photo: photo, data: data))
        }
        photos = loaded
    }

    /// Starts a new visit from the parts she chose of a past one (`VisitReuse`); nothing is saved until she changes
    /// something, and the result, reaction, photos and visit day always start fresh.
    func applyBase(_ source: TreatmentRecord, parts: Set<VisitReuse.Part>) {
        let empty = TreatmentRecord(id: recordID, clientID: clientID, serviceName: serviceName, createdAt: now(),
                                    status: .draft)
        let copied = VisitReuse.apply(parts, from: source, to: empty)
        let loaded = TreatmentDraftLoader.draft(from: copied, fields: reviewFields)
        for (key, value) in loaded.values where draft.value(for: key).isEmpty {
            draft.set(value, for: key)
            startingValues[key] = draft.value(for: key)
        }
        draft.result = nil
        carriedFromBase = copied
    }

    // MARK: - Editing

    /// Sets one answer and saves the draft a moment later.
    /// Her words for one field. The same words again change nothing: a text field writes its value back when it begins
    /// editing, and on the writing page that write re-rendered the page, which focused the field again, which wrote
    /// again, with no end (FD-84: the main thread stayed busy until XCTest gave up).
    func set(_ value: String, for key: String) {
        guard value != draft.value(for: key) else { return }
        draft.set(value, for: key)
        // She changed it: it is her answer now, no longer the dictation's.
        extras.dictatedKeys.remove(key)
        draftChanged()
    }

    func setResult(_ result: RecordResult?) {
        draft.result = result
        draftChanged()
    }

    func setPerformedAt(_ date: Date) {
        performedAt = min(date, now())
        draftChanged()
    }

    /// For a visit with no appointment: the service that was done.
    func selectService(_ id: UUID?) {
        service = services.first { $0.id == id }
        serviceOptionIDs = []
        nextWeeks = NextSessionRules.suggestedWeeks(serviceFollowUpWeeks: service?.followUpWeeks)
        // Her template may ask other fields for this service; what she already wrote stays.
        buildFieldsKeepingAnswers()
        prefillAftercare()
        refreshSuggestedPlan()
        draftChanged()
    }

    /// A tap on one option of the chosen service (D183): "Just one" replaces it, "One or more" ticks it on or off.
    func toggleServiceOption(_ id: UUID) {
        guard let service else { return }
        serviceOptionIDs = ServiceChooserRules.toggling(id, in: serviceOptionIDs, of: service)
        draftChanged()
    }

    // MARK: - Automatic save

    /// Called after every change on the form: saves the draft a moment later. A locked record is never touched (its
    /// fields read only), and nothing is stored before there is something worth keeping.
    func draftChanged() {
        // She is writing: a "heard nothing" from an earlier dictation no longer applies.
        heardNothing = false
        guard loadState == .ready, !isLocked else { return }
        guard hasContent || savedRecord != nil else { return }
        autosave = .saving
        autosaveTask?.cancel()
        let delay = autosaveDelay
        autosaveTask = Task { [weak self] in
            try? await Task.sleep(for: delay)
            guard !Task.isCancelled else { return }
            await self?.autosaveNow()
        }
    }

    /// Writes the draft now (the retry button, and leaving the flow).
    func autosaveNow() async {
        autosaveTask?.cancel()
        guard loadState == .ready, !isLocked, hasContent || savedRecord != nil else {
            if case .saving = autosave { autosave = .idle }
            return
        }
        // A finalized record still open keeps its rules: a needed field cleared or a number that is not one waits on
        // screen (marked) instead of being saved. A draft saves whatever it holds.
        if isFinalized, !issues.isEmpty {
            showsValidation = true
            autosave = .failed
            return
        }
        let status: RecordStatus = isFinalized ? .finalized : .draft
        autosave = await persist(status: status) ? .saved(now()) : .failed
    }

    func retryAutosave() { Task { await autosaveNow() } }

    /// Saves before she leaves Bello Hub (camera permission in Settings: iOS may restart the app). False when the save
    /// did not happen, for example a finalized record with a needed field cleared: she stays and sees what to fix.
    func saveBeforeLeaving() async -> Bool {
        await autosaveNow()
        return autosave != .failed
    }

    // MARK: - Finalizing

    /// "Finalize record": the draft becomes the record, its 24-hour lock starts, and the compact confirmation shows.
    /// Required fields of her template may stop it (never a draft save).
    func finalize() async {
        guard !isFinalizing else { return }
        isFinalizing = true
        defer { isFinalizing = false }
        showsValidation = true
        // A draft save or a photo's draft still writing: her tap waits for it. Returning on `isSaving` dropped it, and
        // the form stayed open with no sign why (Audit 2026-12-01, a visit with two photos).
        if let running = runningSave { _ = await running.value }
        guard canFinalize else { return }
        autosaveTask?.cancel()
        guard await persist(status: .finalized) else { return }
        autosave = .saved(now())
        await saveReactionIncident()
        markClosingDone()
        path = [.saved]
    }

    func finalizeTapped() { Task { await finalize() } }

    /// Deletes a draft she does not want, with its photos. A finalized record is never deleted here.
    func discardDraft() async -> Bool {
        autosaveTask?.cancel()
        guard !isFinalized else { return false }
        guard let repository, savedRecord != nil else {
            draft = TreatmentDraft()
            return true
        }
        do {
            try await repository.deleteDraft(id: recordID)
            savedRecord = nil
            photos = []
            draft = TreatmentDraft()
            autosave = .idle
            return true
        } catch {
            failure = .delete
            return false
        }
    }

    // MARK: - Private

    /// Builds the record from the form and writes it. The same id every time, so saving twice never makes two records.
    func persist(status: RecordStatus) async -> Bool {
        // One write at a time, in the order asked: the later one lands last.
        while let running = runningSave {
            _ = await running.value
            // Awaiting a task that already ended does not suspend: forget it here, or this loop never lets its owner
            // clear it.
            if runningSave == running { runningSave = nil }
        }
        let task = Task { await write(status: status) }
        runningSave = task
        let saved = await task.value
        if runningSave == task { runningSave = nil }
        return saved
    }

    /// With a booking, its service (none when it names none); without one, what the flow was asked for.
    private var bookedServiceID: UUID? { appointment.map(\.serviceID) ?? request.serviceID }

    /// What was booked besides the service. A finalized visit keeps what it was finalized with.
    private var bookedAddOns: [String]? {
        if isFinalized, let kept = savedRecord?.addOns { return kept }
        return appointment.map { $0.addOns.map(\.name) } ?? savedRecord?.addOns
    }

    private func write(status asked: RecordStatus) async -> Bool {
        guard let repository, let client else { return false }
        // A draft save that waited behind her finalize never turns the record back into a draft.
        let status: RecordStatus = isFinalized ? .finalized : asked
        isSaving = true
        // A list that could not keep a quick answer stays said until she dismisses it: the next save of the record
        // does not fix it.
        if case .reuse = failure {} else { failure = nil }
        defer { isSaving = false }
        let context = TreatmentRecordBuilder.Context(
            clientID: client.id, appointmentID: savedRecord?.appointmentID ?? request.appointmentID ?? appointment?.id,
            serviceID: service?.id ?? savedRecord?.serviceID ?? bookedServiceID, serviceName: serviceName,
            addOns: bookedAddOns,
            id: recordID, createdAt: savedRecord?.createdAt ?? now(), source: usedTranscript ? .voice : .manual,
            aiAssisted: aiAssisted, performedAt: performedAt, status: status,
            carried: savedRecord ?? carriedFromBase, returnWeeks: chosenReturnWeeks, sessionPlanID: sessionPlanID
        )
        let record = TreatmentRecordBuilder.build(draft: draft, fields: reviewFields, context: context, locale: locale)
        do {
            try await repository.save(record)
            // The repository decides the lock and the finalize time; read back what it stored.
            savedRecord = (try? await repository.record(id: record.id)) ?? record
            await linkBookingToPlan()
            return true
        } catch {
            failure = .save
            return false
        }
    }

    /// Makes sure the draft exists before a photo points to it, so a photo is never tied to a record that is not
    /// there.
    func ensureStored() async -> Bool {
        if savedRecord != nil { return true }
        return await persist(status: .draft)
    }
}

// MARK: - Validation

extension TreatmentFlowViewModel {
    /// The number field holds something that is not a number, so the form marks it.
    func issue(forNumberField key: String) -> Bool {
        issues.contains(.invalidNumber(key: key))
    }
}
