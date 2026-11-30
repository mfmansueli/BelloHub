# Client records, visit records and forms: usability review

Code snapshot: 30 November 2026, local `layout-tweaks`, starting at `b8f90eae`.
Scope: code and navigation review, not an observed usability test or a device screenshot audit.
The owner reported that even he could not distinguish More > Forms from Record and visit.
This document proposes changes; it does not silently replace approved D128–D133 screens.

## Finding

Three independent authoring mechanisms share the vocabulary of fields, forms and records:

| Mechanism | Configured in | Filled by | Saved against | Read in |
|---|---|---|---|---|
| Client field | More > Record and visit > Client record | Professional | One client, current value | Client > Information > What to remember; marked values also appear in Important to know |
| Visit field | More > Record and visit > Visit | Professional | One visit record, historical value | Register visit; after saving, History > visit > visit details |
| Custom form question | More > Forms > Create / Use template | Client through individual link | One form response, client and version | To review, History and Documents > answer review |
| Health form question | More > Forms > Health form | Client; legacy/manual health history also exists | Versioned health history | Documents / health answers; arrival can be opened from To review |
| Saved answer | More > Saved answers, or reusable choices in editors | Professional when recording | A reusable vocabulary option, not a new patient answer | Matching client/visit fields |
| Tag | More > Tags | Professional | Client categorization | Client list filters and client tags |

Creating a field configures a reusable slot; it does not fill every client's value. Creating a question does not
create a client field. Filling a visit field does not update a client's standing field. A custom-form answer can
update a client field only after the professional deliberately chooses, fills and confirms the new value.

Within a scored form there is a second distinction: questions collect input, options carry configured points,
indicators collect those points, and ranges supply the professional's result labels. They are not the visit's
field categories. `FormScoring` currently scores choice and yes/no answers; free text and numeric answers do not
automatically become points. The editor should reveal this at the choice of question kind, without implying that
an arbitrary numeric answer is a clinical scale. Templates contain neutral structure, not clinical interpretations.

## Current paths and evidence

- `Screens/More/MoreView.swift`, `MoreTab.swift`: separate Forms, Record and visit, Saved answers and Tags destinations.
- `Screens/RecordTemplate/RecordTemplateContentView.swift` and `+Sections.swift`: client versus visit switch;
  per-profession configuration; client fields and first-visit requirements; active/off visit fields.
- `Screens/RecordTemplate/Sheets/FieldEditorSheet.swift`: five field kinds; visit required flag and service scope;
  client fields optionally marked important. Advanced controls are inside More options.
- `Screens/Clients/Support/ClientFieldRows.swift`: creates client-field rows, retains answered fields even after a
  setting is removed, and selects important values. `ClientInfoSection` renders them in What to remember.
- `Screens/Treatment/Support/VisitFormSections.swift`: organizes recording controls.
  `Screens/Records/Visit/VisitFieldsCard.swift` renders written fields under the visit's details; empty fields omitted.
- `Screens/Forms/FormsLibraryContentView.swift`: create, owned forms, profession templates, health form and sending
  instructions. Opening an owned form opens the builder; its answer count is informational, not a response inbox.
- `Screens/Forms/Builder/FormBuilderContentView.swift`: questions, optional scoring, version, client preview and save.
  A successful save dismisses the builder. No next action to send is provided by this library path.
- `Screens/Shared/FormLink/FormSendContentView.swift`: individual client, form selection, link creation, status/share.
  It can create a form within the recipient context. `FormSendViewModel` preserves the recipient and chooses it next.
- `Screens/Clients/Profile/ClientProfileView.swift`: Send form in the menu and Documents; answer opening from news,
  History, Documents or an answered link. New items can open directly or take the professional to filtered history.
- `Screens/Forms/Review/FormResponseReviewViewModel.swift`: original answers, compatible previous response, note,
  review decision, explicit client-field update and audit trail.
- `Screens/Forms/Review/Sheets/FormFieldUpdateSheet.swift`: selects a client field, requires manual value entry and
  previews before/after; no direct field creation when none exists.

## Priority proposals

### P1: establish the purpose before adding more UI

Keep the existing destinations for now, with short explanations based on actor and destination. Candidate wording
for copywriter review: Forms = questions the client answers; Record and visit = information the professional records.
Inside the switch, distinguish information about the person from details recorded per visit. These are draft
concepts, not approved localized strings. Avoid large instructional cards or repeating the same message everywhere.

Acceptance: a first-time professional can tell who fills each mechanism, whether it is repeated per visit, where
the answer is saved, and whether anything is sent externally. Validate with tasks rather than preference surveys.

### P1: make the destination visible at field creation and recording

The field editor should identify the placement before the user saves: client information or every visit. Keep
the place stable on editing existing fields; do not reassign saved historical values. Add a contextual shortcut to
configure the relevant kind, not a generic jump that opens the wrong tab.

After recording a visit, provide a clear route to its saved details through the existing completion/return flow.
History cards should advertise that notes and custom fields are inside, without exposing every sensitive value
on the timeline. Continue rendering empty fields as absent. Any compact summary should have one rule owner.

Acceptance: create a client field and a visit field with different sample values; fill them and find each from the
client record without returning to More. Confirm a second visit does not overwrite the first visit's values.

### P1: bridge form creation to sending

Keep the two entry contexts: library-first and recipient-first. Library-first save currently ends back in the library
with only footer instructions about sending. Offer a recipient picker via a saved-form action or a post-save action
so the professional can continue to the existing FormSendSheet. Do not automatically create a link on Save.
Recipient-first creation already exists: preserve its recipient and select the newly saved form.

Do not introduce another builder or send implementation. Expose the existing actions in context. Keep it obvious
that link creation requires sharing; never label it delivered/read.

Acceptance: start in More, choose a profession template, save a copy, select a fictional client, create and share a
link without manually returning to the Clients list. Existing no-Pro gates still behave correctly.

### P2: provide a response destination in the library

Currently an owned-form row and its response count open the builder, not responses. Add a clearly distinct action
to browse responses, with client context and a New/Reviewed distinction. Reuse the existing per-client review screen.
Avoid counting a submitted form as reviewed merely because the professional sees the list.

Acceptance: find a response by form as well as by client; both open the same version-correct answer and share the
same reviewed state. D121 reading remains available without Pro.

### P2: shorten the answer-to-field update path

When no client fields exist, the current update sheet only tells the professional where to create them. Provide
contextual creation of a client field, return to the same answer and select that new field. Copying a compatible
text/choice answer may be offered, but always preview and confirm the value before saving. Never automatically
turn all questions into fields or copy a score into a health assessment.

Technical reliability concern: `updateField` saves the client and then the response audit trail in separate writes.
If the second write fails, the client's value has already changed while the screen reports failure. Investigate a
repository operation that atomically saves both, or explicitly represent a recoverable partial write and retry the
trail without losing before/after. This review has not reproduced that failure on device; it follows the write order.

Acceptance: injected failure cannot leave an unreported client change or duplicate the trail on retry. Only compatible
field kinds are offered; original answers and previous versions stay readable.

### P2: distinguish preview, result checking and real end-to-end testing

The existing preview renders PublicForm: it intentionally has no point values, ranges or professional results.
Do not make the client's page reveal them. Consider a separate professional-only sample-answer sandbox for
understanding indicator rules; clearly label simulated results and do not insert them into a real client's history.
This is a proposal, not implemented by the development Pro switch below.

Acceptance: preview demonstrates what the client sees; a professional test explains its simulation status; only
actual imported answers become responses in a real client's record.

## Implemented development access for the owner

`SubscriptionService.isProTestingEnabled` and its setter exist only in DEBUG. `hasActivePlan` resolves effective
development access; FormsService now uses that same access source instead of reading the StoreKit state directly.
The real subscription state and verified snapshot remain genuine, and Restore still reports only actual verified
entitlements. No email allowlist, public admin flag or server-plan write was added.

More > Plan has a development-only switch. It defaults off, is in memory only, and turns off on sign-out/account
change or process restart. This is access for a development build, not permanent complimentary Pro for a TestFlight
or App Store account. Release excludes the switch and override code. UI-test launches hide the section unless
`-uiShowsTestReset` is passed, matching existing development-tool visibility.

The RootView registration observer follows effective access so the free-registration gate is refreshed consistently.
Purchase/restore semantics and the signed entitlement cache are not forged. Existing saved forms remain readable
after disabling testing access. The Plan's actual App Store subscription status may still say no subscription;
the development switch explicitly describes test access, not a purchased plan.

The Debug launch argument `-devProTesting` enables the same switch for the owner's first device launch. It does not
replace authentication, the live vault or the live server; Release ignores launch hooks and compiles out the grant.

For an eventual account entitlement on Release, model an authenticated server-owned grant with a documented
provisioning/revocation path. Do not hardcode an owner email or accept a client-written permanent entitlement.

## Owner's test path with fictional data

1. Install a newly built Debug app on the owner's iPhone. Existing installed binaries do not acquire code changes.
2. More > Plan > Development testing > Enable Pro for testing. No purchase is made by this switch.
3. Make a fictional client (do not reuse a real person's health data for experiments).
4. More > Forms > Create form > choose a profession template, or Blank. Use a short title and two simple questions.
5. Optionally enable points, assign answer values and an indicator with neutral ranges. Preview as the client and save.
6. Open the fictional client's record > menu > Send form; choose the saved form and create its individual link.
   The real flow requires a signed-in account, network and a published booking page/inbox key. A local fake login
   or enabling Pro does not replace those prerequisites or deploy Functions/Hosting.
7. Copy/share the link, open it in a browser as the fictional client, answer and submit once.
8. Return to the app and refresh the client/inbox as appropriate. Open To review or History/Documents > response.
   Check original answers, points and review decision. Results are only for the professional.
9. Repeat using a newly created link after the earlier one was answered. Compare compatible responses. Change a
   question after sending and confirm a new version preserves earlier answers and comparisons behave honestly.
10. Create a client field in More > Record and visit > Client record. From the response choose Update a field,
    enter a value, verify before/after and confirm. Check Information > What to remember.
11. Separately record a fictional visit, fill its profession/custom fields, save and open History > visit details.
    Verify these values are attached to the visit, not silently copied into the person's current information.
12. Disable development Pro. Reading/reviewing should stay available; new custom creation/editing/sending asks for
    Pro again. Signing out or restarting also removes development access.

If link creation fails, keep its exact non-sensitive error code and check the published page/key, signed-in account,
endpoint deployment, connection and rate limit. A server configured to enforce its own plan can still refuse a
local DEBUG override: do not bypass production validation or hide that refusal. Confirm endpoint behavior before
claiming a real device-to-browser-to-device round trip has passed.

## Proposed delivery sequence

1. Purpose and placement copy, localized and reviewed; contextual destination hints in field creation and visit reading.
2. Library save/send continuation and response navigation, reusing current routes and gates.
3. Contextual field creation during response review and reliable paired client/trail save.
4. Optional separate professional-only indicator sandbox if real-world testing shows it is needed.

Each slice needs its own UI states, accessibility/localization pass, meaningful rule/repository tests and relevant
UI flows. Keep DESIGN.md aligned. A code review proposal is not evidence that these refinements have shipped.
