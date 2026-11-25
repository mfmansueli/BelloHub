# w3-work: daily work, clients and records (wave 3, 2026-11-25)

Branch `flow/w3-work` (worktree `.claude/worktrees/w3-work`), from flow-completeness ca60a18; flow-completeness merged
in twice (D66 a68a0e8; w3-server + w3-settings, then w3-lang, before the final run).

## What was done

| Item | Commit | Tests |
|---|---|---|
| 1 CLI-05: open and edit a saved patch test (no prefill) | 8006723 | PatchTestRulesTests.editing, PatchTestViewModelTests.editsASavedTest, HealthUITests.testKeepAHealthFormAndRecordAPatchTest (extended) |
| 2 WORK-03 / CLI-14: Follow up toggle (reminder, chip, Incident detail), incident rows open | d7eba0d | IncidentFollowUpTests, RecordUITests.testIncidentFromTheProfileIsSaved (extended) |
| 3 WORK-07: add-ons and guests in Edit visit; link visits through updateBookingByOwner after the w3-server merge | c3003e87, 1adc15d1 (merge), 685ee0b3 | AppointmentEditRulesTests (extrasChangeTheLength, baseMinutesOfAnOlderVisit, linkVisitChangesItsExtras, noChange), AppointmentUITests.testAddAGuestToABookedVisit |
| 4 WORK-06: an undo after its window says "This can only be undone right after the change" | 137daf04 | AppointmentViewModelTests.undoTooLate |
| 5 D62-6: Send health form (record menu, appointment) with an honest no-link state | 6346e625 | ClientMessageHealthFormTests, RecordUITests.testSendHealthFormSaysWhenThereIsNoLink |
| 6 Aftercare: no app advice, no check-in line without a check-in link, note for her | 1928e6e5 | AftercareMessageTests (aftercareText, noCheckInLine, checkInLink, upgradeFromSecondWording, builtIn) |
| 7 COPY-02 pt-BR: no prontuário, alerts.mailbox.checkin.title, incident.needsSymptom pruned | c72779a0 | check-strings --final |
| 8 CLI-22 archived search, Clear search, Show all | b90544f1 | ClientsViewModelTests.searchFindsArchived |
| 8 WORK-24 Running late: Reschedule per row from 30 min | de45d471 | AppointmentUITests.testRunningLateOffersReschedule (3010f2d0) |
| 8 WORK-23 No-show done: Book a new time, history; closed visit text | 1aa77ae5 | AppointmentUITests.testMarkAMissedVisitAsANoShow (extended) |
| 8 WORK-25 Calendar empty/closed day and empty week: Add an appointment | 45baff5d | build + fast |
| 8 WORK-26 Locked visit form: Open visit details | a1413d90 | build + fast |
| 8 CLI-23 dead code (HealthConsentRow, ClientHealthSummary, unused keys) | b90544f1, 96722e98 | ClientProfileBuilderTests |
| 8 WORK-27 "Not back" after a long return interval | c7bd8a8d | FollowUpPlannerRecordsTests.winBackWaitsForALongReturn |

## Decisions and assumptions

- The Follow up flag can change after the 24-hour lock: it is her to-do, not part of the note. Default stays on.
  With notifications off the toggle only marks the note (the subtitle says so); with them on, saving schedules the
  generic CheckInReminder (tomorrow 10:00, no client name on the lock screen).
- Guest names are always hers to write (never sent, D48). After the w3-server merge, the service, add-ons and number
  of guests change on any open visit; for a link visit `LinkVisitChange` now also sends a change of add-ons or guests
  (`updateBookingByOwner` carries them).
- Send health form is offered on the appointment only while the visit holds its time and has not ended, with no form
  or one due for review (`HealthFormRequestRule`). The link is the visit's own, else the client's next booking-page
  visit; without one nothing is sent (never the booking page).
- Aftercare (D66): only the text she wrote for the service; `clientText.aftercareGeneral` is gone. The built-in
  Aftercare reply now has the check-in invitation and `{link}` on one last line, dropped whole when the link does
  not open the check-in page (only the client's own link after the visit does). The second wording is kept in
  `previousTexts` so an unedited reply upgrades.
- WORK-27: "not back" starts at the later of 60 days and the last visit's return interval (her Come back in, else the
  service's) + 30 days. The 30-day grace is my choice; short services keep 60.
- CLI-23: the unused health line was deleted, not rendered: Health and consents is reached from Documents and now
  from Send health form.
- A "waiting for the result" state for patch tests was not added.

## Keys for the copywriter

New: patch.edit.title, patch.saveChanges, health.patch.openHint, incident.followUp.detailNoAlerts,
incident.followUp.pending, incident.row.openHint, incidentDetail.title, incidentDetail.followUp.detail,
incidentDetail.message, appointment.error.undoTooLate, clientMessage.healthForm (client-facing, in CLIENT_FACING),
clientMessage.healthForm.noLink.title, clientMessage.healthForm.noLink.message, appointment.sendHealthForm,
clientRecord.menu.sendHealthForm, messageClient.aftercare.none, quickReplies.default.aftercare.text.v2 (old wording,
kept for the upgrade), clients.noMatches.showArchived, clients.noMatches.clearSearch, clients.noMatches.showAll,
runningLate.reschedule, noShowMark.done.book, noShowMark.done.history, noShowMark.unavailable.closed,
calendar.day.add, calendar.week.empty, visitForm.locked.openDetails.

Changed: incident.followUp.detail (gender-neutral es/it/ar), quickReplies.default.aftercare.text (check-in line and
link on one line), appointmentEdit.service.onPage (mentions add-ons and guests), alerts.mailbox.checkin.title (pt-BR),
incident.save / incident.saved.title / incident.saved.message / recordHistory.* / exportRecord.ready.message /
exportRecord.doc.fileSuffix / clientProfile.record.export (pt-BR ficha; ar neutral forms; neutral client in
recordHistory.missing.message and exportRecord.audience.doctorHint).

Removed: clientText.aftercareGeneral, incident.needsSymptom, calendar.empty.title/message, clientProfile.health.*,
clientProfile.record.title/history/history.detail/incident.detail/export.detail.

Copy questions spotted: incident.lockNote vs incident.saved.message ("cannot be edited") say the same thing two ways;
CLI-25 (three labels for Edit, "New appointment" vs "Book", incident verbs, "Client knowledge") is still open for the
copywriter.

## What is left

- WORK-20 (badge on a visit block with a sync problem), WORK-21 (This week inert rows, reload, waitlist tile),
  WORK-22 (Reschedule occupied time, done button, toggle text), CLI-21 (general message quick replies, hidden Message
  button without a phone), CLI-24 (row swipe and context actions), CLI-25 (copy).
- WORK-15: the "No consent" and "No patch test" lines are still text only.
- UI tests not run here: smoke/full (coordinator).

## Copy review (bellohub-copywriter, 2026-11-25)

English settled first, then every localization. Changed: incident.lockNote (one place says a saved note cannot be
edited; no edit exists, so "locks 24 hours after" was not what the app does), incident.saved.message (no repetition),
incident.followUp.detail / .detailNoAlerts / incidentDetail.followUp.detail ("check on the client", "turn it off": no
clash with the client check-in), CLI-25 incident labels (clientProfile.record.incident, visitDetail.incidents[.add,
.empty], clientRecord.visit.incidents: "Log a reaction" / "Reactions"; Swift default in VisitTimelineCard), tr
incident.title and alerts.mailbox.checkin.logReaction ("Reaksiyon kaydet"), hi "प्रतिक्रिया" everywhere,
patch.edit.title ("Edit patch test", as DESIGN.md says), clientMessage.healthForm.noLink.message (covers offline and
names the real next step: her own form, a photo or file of it), ar/hi health form per glossary, messageClient.aftercare.none
(names the "Aftercare template" field), pt-BR/pt-PT aftercare reply opens "Depois de {service}:" (no "Cuidados" header
over a message without care tips), appointmentEdit.service.onPage ("we email them": no delivery promise),
runningLate.reschedule (es, id, ar per glossary), clients.noMatches.showArchived (named like the Archived chip),
noShowMark.done.history (de, it like the history title), tr "siz" in the new sentences.
Product question left open: Incident.lockedAt is set 24 hours after saving but the app has no way to edit a saved
note; if reaction notes should be editable for 24 hours like a visit record, that is a feature, and lockNote changes
with it.
