# w4-settings: agent notes

Branch `flow/w4-settings` (from `flow-completeness`, merged back in at 3f00a08d and again at 20a9c208 before the final run). Area: business
settings (docs/flows/business-settings.md), plus JOURNEY-07 and the settings line of JOURNEY-20.

## Items

| Item | Commit | Tests |
|---|---|---|
| One owner for the 365-day redirect | 9062ec43 | `firebase/functions/contracts/limits.json` (movedSlugDays) read by `sharedLimits.test.ts` and `SharedLimitsTests` (bundle copy via `scripts/sync-server-contract.sh`); firebase unit 1041 passed |
| SET-15 rest: add-ons 30, credentials 20 said | ad48cfc6, eddd9cea | `PublishPayloadsTests.addOnAndCredentialLimits` |
| SET-20: Help answers open their screens | 2adf1fba | `HelpTopicsTests`, `AccountUITests.testHelpAnswersOpenTheirScreens` |
| SET-23: catalog quick answers removable; empty state action | 073778f7 | `RecordFieldAnswersTests`, `MoreUITests.testTrimmingQuickAnswersAndCancellingAnEditorWithChanges` |
| SET-14: discard check in six editors; delete counts upcoming appointments | 5a9f92b0 | `ServiceRulesTests.upcomingVisits`, the MoreUITests test above (field editor) |
| SET-08: link only while the page is online | 62523e12 | `QuickReplyRendererTests.withoutLink/builtInsWithoutLink`, `QuickRepliesViewModelTests.previewWithoutPage`, `BookingSetupServiceTests.messageLink` |
| SET-07: paywall continues; x of 10 on Plan and More | d939ba04 | `ImportClientsViewModelTests.paywallClosedContinues`, `AccountUITests.testPlanScreenAndPaywall` (buy in the paywall closes it; 4 of 10 on the row and the hero) |
| SET-06: hours over booked appointments | de328779 | `AvailabilityConflictsTests`, `AvailabilityViewModelTests.closingOverAVisit/closingAnEmptyDay` |
| SET-13: copy list | 138adff4 | strings check |
| JOURNEY-07: no-show limit promises | 43e415d5 | strings check |
| JOURNEY-20 (settings): Come back soon | 442bb329 | strings check; `QuickReplyUpgrade` upgrades the unedited reply through `.v1` |

Final run: see "Tests" below.

## Decisions taken (small, reversible)

- SET-06: the review lists only visits still to come that hold time and fitted her hours before the change (a visit
  she booked outside her hours on purpose is not raised again). Each has Move (Reschedule, which tells the client);
  nothing is cancelled from Availability (Block time keeps cancel-or-invite). Breaks are not checked (a break over a
  visit is her own choice inside the day). If the agenda cannot be read the change is saved as before.
- SET-07: `PaywallSheet` dismisses itself when `hasActivePlan` turns true, so every presenter's `onDismiss` goes on
  (new client: CLI-13 by flow/w4-clients, 0b3c3a1; import: `paywallClosedAsync` imports the rest; booking request:
  already did). The counter reuses `registration.limit.counter`; it hides at 0 used, because the usage before the first
  read equals 0 used (`RegistrationUsage.unknown`). `plan.status.none.subtitle` kept: the counter under it is the
  count ENTRY-09 asked for.
- SET-08: one owner, `BookingSetupService.messageLink` (slug and `PublishState.isLive`, wired in
  `AppDependencies.connected()`). Without a link, `QuickReplyRenderer.withoutLink` drops `{link}` and a sentence ending
  in a colon right before it, in the two composers and in New appointment's confirmation. The waitlist offer and the
  suggested-time links (server holds) are left as they are.
- SET-14: waitlist entries are not counted in the delete-service dialog (the waitlist stores a service by text).
- SET-23: removing answers sets `RecordFieldSetting.replacesCatalogAnswers` (decoded false for older templates), so
  "none" stays none; "Put back the suggested answers" clears it. A form question of her own stays a feature.
- SET-13: `aiSettings.does.3` now names the visit summary (`StructuredRecordDraft.summary`); the Arabic of does.1/2
  lost its feminine address.
- JOURNEY-07: changed the promises rather than build an alert. The server records nothing for "Just tell me" and
  nothing for a paused attempt; the app already says "{name} reached your limit" on the client's appointments and in
  the no-show mark. An Alerts item when a client at the limit books (from the imported booking) is a possible next
  step, in the Inbox/Alerts area.

## Shared files touched (small)

- `Screens/Treatment/Support/TreatmentFormFields.swift`: tags through `RecordFieldSetting.quickAnswers` (SET-23).
- `Screens/Calendar/NewAppointment/BookingConfirmationText.swift`: `withoutLink` when the link is nil (SET-08).
- `Screens/Clients/Import/ImportClientsViewModel.swift`: `paywallClosedAsync` (SET-07).
- `Screens/Appointments/Message/*`, `Screens/Appointments/Cancel/CancelAppointmentViewModel.swift`,
  `Screens/Shared/ClientMessage/*`: `messageLink` (SET-08).
- `Screens/Main/Support/AppDependencies.swift`: one line wiring `bookingSetup.isPageLive`.
- `BelloHubTests/Models/Locale/NavigationTitleFitTests.swift`: two inline titles.

## Keys for the copywriter

Added (Config/Locale/strings/w4-settings.json): `addOns.limitNotice`, `credentials.limitNotice`,
`help.topic.{whereData,recoveryKey,freeRegistrations,bookingLink,export,deleteClient}.link`,
`recordTemplate.answers.{action,title,footer,empty,restore}`, `services.delete.upcoming`, `messageClient.link.none`,
`availability.review.{title,message,empty,move,save}`, `quickReplies.default.comeBack.text.v1` (old wording, not shown).

Changed in their own batches: `addOns.footer`, `aiSettings.does.3`, `aiSettings.does.1` and `.2` (ar only)
(s5-services, s7-record); `noShowPolicy.action.tell.subtitle`, `policy.rule.noShowPause`,
`quickReplies.default.comeBack.text` (s5-booking).

Removed (unused, pruned): `products.footer`, `products.editor.shareHint`, `formTemplates.placeholder.title`,
`formTemplates.placeholder.message`.

Reused without change: `clientForm.discard.{title,confirm,keep}`, `registration.limit.counter`, `bookingSetup.retry`.

Copywriter review (2026-11-26): the cap notices say "only the first N" and how to choose (drag for add-ons; the list order for
credentials); the Export link is the row's own verb; the review sheet is "Already booked", its button "Reschedule" (glossary
in every language) and its message leads with what happened; "Just tell me" says where she sees it (the no-show count);
Come back soon says what the link is for ("Or book one here:", dropped with the link). Everything else approved as written.

## Tests

Final run, 2026-11-26, after merging flow-completeness (20a9c208) and the test fix 2d69794e:

- `scripts/test.sh fast`: 2850 passed, 0 failed.
- `scripts/test.sh only` AccountUITests/testHelpAnswersOpenTheirScreens, AccountUITests/testPlanScreenAndPaywall,
  MoreUITests/testTrimmingQuickAnswersAndCancellingAnEditorWithChanges: 3 passed.
- `scripts/check-strings.sh --final`: passed (2836 keys, 14 localizations).
- `scripts/test-firebase.sh unit`: 1041 passed (redirect contract, 9062ec43; nothing in firebase/ changed after it).

2d69794e fixed what the first run after the merge caught: the two no-show lines expected the old JOURNEY-07 wording;
the Availability test compared whole appointments while the save stamps `updatedAt` (now by id); the Help test looked
for a tab identifier the system tab bar does not expose (now `app.tab(1)`); the restore row sits below the answers in
a medium sheet (now scrolled into view first).

## Left

- SET-14: waitlist entries for a deleted service are not counted.
- SET-23: a form question of her own.
- SET-06: no UI test (unit tests cover the rule and the flow); breaks are not checked.
- JOURNEY-07: an Alerts item when a client at the limit books, if the owner wants more than the visit's line.
- JOURNEY-20: the other lines (`appointment.message.noShow`, `bk10.whyText`, `bk9.late.knows`, `cl5.closed.text`)
  are Daily work and web.

## Questions (money, legal, accounts)

None.
