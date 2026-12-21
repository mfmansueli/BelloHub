# Claude Code: refine Bello Hub records and forms end to end

Implement this brief in the existing Bello Hub repository. Produce working, validated refinements, not another
proposal-only response. Read the entire brief before coding; the owner is confused by the current feature boundaries
and explicitly wants an exceptionally clear and polished experience built on the existing product.

## 1. Outcome and boundaries

A professional should immediately understand what they configure, who fills it, where it is stored, where to find
it later, and whether anything is being sent to a client. They should be able to create a form, test it, send it,
review an answer and deliberately update a client field without getting lost between More and Clients.

Treat “award-winning” as a quality target for clarity, craft, consistency, accessibility and reliability, never as
a claim or a mandate for decoration. Preserve Bello Hub's graphite/orange identity, Fraunces/DM Sans hierarchy,
calm rhythm, native navigation and current approved shared components. Keep the app useful with one hand between
appointments. Reuse and refine existing features; do not rebuild the app around a generic form-builder dashboard.

Scope includes More > Clients configuration, client record, visit recording/detail, forms library/builder,
individual send/status, responses/results, client-field updating and the client web form. Changes in shared
components must be checked app-wide. The service-market onboarding catalog is a separate task: do not import or
implement `reports/BelloHub-international-services-Claude-Code-prompt.md` as part of this brief.

Do not add a marketplace, clinical diagnosis, medical advice, billing, client payments, an extra professional app
platform or automatic treatment recommendations. The score is defined by the professional and is only an organizer
of their answers. Preserve existing booking, photos, plans, records and data ownership.

## 2. Establish the current state before changing it

Follow AGENTS.md / CLAUDE.md and read docs/00-START-HERE.md, current decisions and progress, docs/05-DATA-MODEL.md,
docs/06-PRIVACY-SECURITY.md, docs/07-LOCALIZATION.md, DESIGN.md, and the latest approved prototype and flow contracts.
Read `docs/plans/client-record-forms-usability-review.md` including its second-pass audit, `docs/plans/forms-contract.md`
and `docs/plans/forms-link-contract.md`. Review newer D128–D143+ decisions and the current checkout; this brief was
audited at local `b002d104` on 30 November 2026. Other sessions may have advanced the code. Preserve their work.

Start with a traceability inventory: every relevant existing screen/action/state → keep/refine/new → implementation
owner → test/visual evidence. Capture the current flows in one baseline pass, consolidate one defect list, implement
related fixes in batches, then rerun the affected paths. Avoid repeatedly rebuilding/capturing every screen after
each small edit. Do not equate old screenshots/prototype content with the current app.

Keep new screens in the same architecture and feature folders: SwiftUI, Observation, Swift 6 concurrency, services
behind protocols, one owner per rule, one top-level type per file. Use existing root-injected services and routes.
Technical file names are guidance; search the current code rather than duplicating something renamed or moved.

## 3. Preserve these distinctions throughout the experience

| Concept | Who fills it | Scope and destination |
|---|---|---|
| Client field | Professional | Current information about one person; Information > What to remember; optional Important to know |
| Visit field | Professional | A particular session; History > visit > full details; never silently overwrites another session |
| Form question | Client through individual link | A dated answer to a particular form version; review from client record or form's responses |
| Health form | Client / existing supported professional workflow | Existing health-history flow; preserve its free access and version handling |
| Reusable answer/option | Professional | Vocabulary to fill matching fields faster; not an answer received from a client |
| Tag | Professional | Client organization/filtering, not a measured indicator or form question |
| Indicator/range | Professional defines rules | Optional calculation from scored choices, interpreted through their own labels; never a clinical verdict |

Defining a field creates structure, not values for every client. Filling a value must not change its template.
Creating a form must not create corresponding record fields automatically. A returned answer updates a record
only through explicit review and confirmation. Historical data must not acquire a different meaning after edits.

Use the project's copywriter and translator agents for final copy in all fourteen localizations: English master,
then native adaptations, derived en-GB/es-419 through supported scripts/overrides. Draft naming ideas such as
“Questions your clients answer” and “Information you record” describe intent, not approved strings. Find the shortest
natural labels that explain purpose without repeating it on every screen. Keep the professional's chosen client/
patient vocabulary. Do not label their reusable options as client replies in a way that confuses the two.

## 4. Information architecture and discoverability

Keep Clients as the everyday working context and More as shared configuration. Keep existing destinations unless
a clear improvement justifies a documented change. Use contextual shortcuts to the SAME destination with its correct
tab/selection, not duplicate editors with divergent behavior.

- More must distinguish Forms, client/visit fields, reusable options and tags by purpose.
- The field area must make the client-versus-visit distinction visible before creation, including where the result
  will be read. Avoid asking users to understand storage models or a “schema”.
- The client record keeps History, Photos, Information and Documents discoverable, respecting the shared section
  switcher's current text-size behavior. No new custom tab bar or five-to-seven competing content tabs.
- Client news is a concise contextual action. One response opens it; several lead to the relevant filtered timeline.
  The same review state must be reflected in the list, record, form library and response screen.
- Photos remain tied to visits and dates, with the existing comparison and privacy controls. Record changes and
  form comparisons must identify their different baselines, dates and sources. Do not claim improvement/decline or
  infer causality from a score or picture.

## 5. Client fields and visit records

Use RecordTemplateContentView, FieldEditorSheet, ClientFieldRows, ClientInfoSection, ClientFieldFillSheet,
TreatmentFieldInput, VisitFormSections and VisitFieldsCard as the existing foundations.

- New fields start in the context chosen by the user. Expose field name/type and essential input first; retain
  service applicability, required-before-finalizing, units and Important to know settings in their proper context.
- Retain current five field kinds and reusable option controls. Use explicit reorder controls with accessible
  alternatives. Hiding or removing a definition must preserve the already saved historical label/type/value.
- Avoid empty field walls: keep a modest relevant default, progressively reveal additions, and expose Add field
  where the professional needs it. Never add dozens of forced clinical questions by profession.
- Client-field Save currently calls a void callback that starts an async task and dismisses the sheet immediately.
  Correct this: keep the typed value and editor until persistence confirms success; show busy/retry in context,
  prevent duplicate submissions and protect meaningful unsaved changes. Maintain parent error recovery.
- Visit recording needs a clear “saved here” destination. After saving, the existing completion/return path should
  make it easy to open that visit's details. History shows a concise cue that details are inside, not every sensitive
  field inline. Preserve draft/finalized/correction rules and existing visit autosave.
- Verify repeated visits keep separate values, and changing a definition or reusable answer never silently rewrites
  past sessions. Do not backfill unknown historical values or dates.

## 5a. Concrete screen composition to develop

Use this as the proposed hierarchy, adapting to the current approved kit and recording justified changes:

- More: the existing compact settings rows, with short role-based subtitles only where they resolve ambiguity.
  Avoid another configuration dashboard between More and its destinations.
- Field configuration: visible Client / Visit scope, relevant profession only when needed, active fields and a clear
  Add field action. Field creation starts with destination, name and type; advanced applicability stays progressive.
- Client record: compact identity, essential Important to know and relevant news, then the familiar content switch.
  No pile of identical score/booking/pending cards above the content. History uses a coherent dated event grammar;
  visit details expose complete saved values. Information starts with person-level knowledge; Documents organizes
  forms and real documents without becoming the only place to notice a new response.
- Form library: owned forms first, a clear Create action, concise profession templates, the free health form in its
  own recognizable place. Prefer context actions for secondary lifecycle tasks over permanent rows of small icons.
- Saved form: introduce a compact reusable form summary/detail when that materially clarifies the default row action:
  title, question count/version/readiness, one Send action, explicit Edit/Preview, and Responses. Do not make the user
  edit a form just to send it or read its answers. New/unsaved forms still go straight to the builder.
- Builder: name/purpose, ordered questions, optional scoring section, preview/test tools and one Save action. Nested
  editing has consistent close/save semantics. Help appears at the decision that needs it, not in long intro cards.
- Send: identify the person and form, then create/reuse the individual link; the following screen gives one clear
  share action and honest status. Use progressive detail for link/version metadata, not several repeated status badges.
- Response: person/form/date and review state, a concise optional result, original answers, compatible comparison
  and professional note/decision. Details and calculations expand on demand; the next action stays easy to reach.

Do not blindly add every proposed block to every screen. Empty sections disappear or become the one useful next
step; short content should not require oversized sheets, and long content must remain keyboard/scroll safe.

## 6. Forms library and ownership lifecycle

Use FormsLibraryContentView/ViewModel and FormsService. Preserve templates by the chosen profession, saved forms and
the existing health form. Templates are starting copies, not clinical questionnaires endorsed by Bello Hub.

- Give each saved form clear distinct access to edit, preview, send and its responses. The current row and response
  count only open the builder; implement a real response destination with context, not another dead count.
- Distinguish true zero from a failed/loading/stale response-count read. FormsService currently suppresses count-read
  errors and missing counts become zero. Keep useful existing content while showing honest refresh/retry state.
- Provide simple duplication and archive/restore for reusable forms, with version/provenance semantics. These are
  new refinements, not existing APIs to assume. A duplicated form has a new form identity and no copied response
  history. Archive hides it from new sends but preserves answers, versions and existing link validity. Prefer archive
  to destructive deletion; do not silently revoke links or remove clinical records when tidying the library.
- Keep creation choices concise: start from one relevant profession template or Blank. Do not display every niche's
  library at once. A professional can still author their own questions and optional indicators.
- Review loading, empty, search/no-results (where list size justifies search), archived and read-only states.

## 7. Builder, drafts, versions and scoring

Use FormBuilderViewModel/ContentView, FormQuestionEditorSheet, indicator/range editors and the existing pure rules.

- Support accessible question and option reordering while preserving stable identities. The current builder exposes
  add/edit/delete but no explicit question reorder API. Use native editing patterns and Move up/down alternatives.
- Reconcile the nested save levels: saving a question updates the form draft; saving the form persists it. Make
  this understandable without adding a tutorial to every screen. Protect against close, back, gesture and keyboard
  paths losing work. Provide deliberate owner-scoped local draft recovery across process death/account changes;
  inspect existing visit draft infrastructure rather than creating an unrelated persistence stack.
- Saving and sending have different readiness. A saved incomplete form may be a useful draft; a form with no
  sendable questions needs a clear corrective action. Do not add a fake Published state to an entirely local draft.
- First save from the library should allow continuing to Send with a recipient picker. Saving alone sends nothing.
  Recipient-first creation already exists in FormSendNewFormView: preserve the client and select the new form on return.
- Make optional scoring progressively available. Questions/options, points, indicators and output ranges must have
  clear roles. Current text/number inputs do not score automatically; multi-choice may sum multiple options.
  Show unanswered/optional inputs separately from an explicit zero and show which answers contribute.
- Help configure ranges and thresholds using neutral labels and examples. Surface invalid/unreachable settings
  before sending, preserving existing rule ownership and limits. Do not invent clinical thresholds or normalize
  scores across incompatible versions. Changes to numeric scoring behavior require explicit tests and documentation.
- A used version stays readable and historically meaningful. Show the consequence of an edit before saving. Keep
  old links and replies attached to their own version; do not mutate a published question's meaning under the same ID.
- User-authored question text is not automatically translated by changing app language. Clearly distinguish the
  language of authored content from the localized UI; preserve old links' content and avoid fake translation claims.

Distinguish recoverable draft storage from a validated sendable CustomForm; a half-written question must not need
to pass final send validation just to survive an interruption. Preserve the existing allowance for safe title/
description corrections on a used version when its contract permits them; do not make every harmless metadata edit
recalculate old answers or create an unnecessary version. Content/weight changes still follow the version rules.

## 8. Two separate ways to test a form

The current FormPreviewSheet displays static Text/icons, not functional answer controls. Improve it deliberately:

1. Interactive client preview: real input/validation/navigation behavior derived from PublicForm, showing what the
   client can see. No network publication, no patient-response write and no score/range leakage.
2. Professional test-result mode: enter sample answers against the draft's real FormScoring rules, see the points,
   indicators, range text and contributing answers, edit sample answers and reset. Mark the mode as simulation.

Sample answers stay in memory and are cleared on leaving/locking/sign-out; they never become real client responses,
notifications, answer counts, client field changes or exports. Do not send unpublished drafts to the server just
to simulate. A professional test is not a substitute for one real encrypted browser-to-iPhone test.

Keep the existing DEBUG Pro tools (`-devProTesting`, More > Plan toggle) intact. They give development-session
access, not a StoreKit purchase or permanent owner entitlement; do not create another override or ship one in Release.
Ordinary non-Pro users retain the established free health form, saved-answer reading, results and export rights.

## 9. Individual sending and the complete link lifecycle

Reuse FormSendSheet/ViewModel, FormLinkService and the existing /f/<token> contract.

- Add the missing library-first recipient path, carrying form identity/version into the same send flow. After
  creation show the exact intended client and form once, clearly, before sharing; do not allow unnoticed recipient drift.
- Expose a useful next action when page/key/account/network prerequisites are missing. Preserve draft, form and
  recipient through the correction path. Never imply local Pro access authenticates the user or deploys endpoints.
- Busy feedback starts at the tap. Guard reentrancy. A timeout after server success must reconcile using a stable
  operation/link identity; don't generate another UUID and forget an ambiguous successful creation. Test retries,
  repeated taps and relaunch recovery against actual server idempotency.
- Distinguish created, copied/shared, waiting, answered, expired, cancellation queued and remotely cancelled where
  meaningful. Copy is not delivered; dismissing the share sheet is not shared. The current callback paths already
  distinguish these: preserve that honesty.
- Current cancellation removes a local link and queues the server operation. Offline cancellation does not prove
  immediate remote revocation. Keep sufficient recoverable metadata and communicate pending versus confirmed
  cancellation; reconcile an answer racing with cancellation without silently dropping it.
- Existing sent links/received answers do not become unreadable when Pro expires. Renewing restores create/edit/send.
  Reconcile entitlement changes during an open flow without losing the draft or falsely confirming a purchase.
- Expired/answered links offer the appropriate next step; sending another response uses the legitimate next link,
  not a fabricated fresh answer on a single-use link. Never clear a reviewed response just to “test again”.

## 10. Client browser experience

Inspect web/src/routes/form/{FormLinkPage,CustomFormPage,QuestionCard,LinkStates,customForm,payload}.
It already supports one-question steps, required validation, review/change, focus management and sealed retry.
Preserve those capabilities and refine genuine gaps, rather than replacing them with a generic hosted form.

- Make professional identity, authored form title, short purpose, progress, required/optional and error recovery clear.
  No account or app install required. Keep Back/edit-from-review consistent and avoid accidental browser-back exits.
- Ensure keyboard-safe actions, sensible input types, locale-aware numbers, screen reader focus and in-app browser
  behavior (WhatsApp/Instagram where applicable); no double-submit or lost-answer false success on weak networks.
- Answers remain in memory. An exit warning where supported may protect unsent work, but do not persist clinical
  input to localStorage, sessionStorage, URLs, analytics or logs. A refresh cannot promise recovery that does not exist.
- Test expired, cancelled, already-answered, malformed, incompatible-key, unknown-professional and transient-network
  states with understandable recovery. A send acknowledgement lost on the network must not erase the legitimate answer.
- Seal before egress. Publish only PublicForm; never points, indicators, ranges, professional notes or results.
  Completion confirms receipt of the form submission, not clinical approval or notification delivery.

## 11. Responses, outputs and field updates

Reuse the existing review screen and FormScoring for all entry points. A form response list may be per-form, but
the detail always includes the correct person, form, timestamp/version and new/reviewed state.

- Show a concise professional summary followed by original answers and optional detailed calculation. Display
  provenance and counted answers without making users read a dashboard of score cards before their actual response.
- Explain no comparison, partial comparison, missing version and changed scales explicitly. Compare only compatible
  questions/weights; never equate totals with different denominators. Distinguish first-versus-latest field changes
  in History from the previous-compatible-response comparison on the answer screen.
- Reviewing is a deliberate action. Merely opening a response list must not mark every answer reviewed. Preserve
  edits/notes through failed saves and prevent an older loaded response from overwriting newer review state.
- Update a field only after selecting the destination and confirming before/after. Offer contextual creation if no
  client fields exist, then return to the same response and select that field. Optional answer-to-value prefilling
  must be type-compatible and editable. Never silently create or overwrite all fields from all questions.
- Fix paired-write reliability: the current client save and response-trail save are separate awaits. Prefer an
  atomic repository operation covering both, including the vault/sync contract; otherwise implement explicit,
  recoverable pending state and idempotent retry. Failure must not falsely say nothing changed when it did.
- Preserve dates, prior values, original answers and correct version identity; don't change the source answer to
  match the new client value. Preserve existing export exclusions for private results/notes and all deletion semantics.

## 12. Visual and interaction quality gates

Craft should come from hierarchy and behavior: one clear primary action, consistent spacing/alignment, intentional
typography, compact summaries with detail on demand, natural sheet sizing and stable return context. Reuse kit
controls, confirmation/notice levels, native NavigationStack/TabView, common row/action components and existing motion.

Test small/standard/large iPhone layouts, light/dark, default text and accessibility sizes, Increase Contrast,
Reduce Motion, long profession/client/form names, long numeric values and empty versus populated records. Never
make text fit by indiscriminately shrinking body text, clipping words, hiding essential choices in overflow or
removing accessibility growth. Follow the latest approved section-switcher rules rather than inventing another one.

VoiceOver must distinguish configuration from value entry, reading from reviewing, and copied from delivered.
Interactive controls remain reachable with keyboard, Switch Control and Voice Control; drag-only actions get explicit
alternatives. Preserve focus after dialogs, validation and sheet dismissal. Measure contrast on the actual surface.
Use semantic status colors and text/icon labels, not “green healthy / red unhealthy” score cards.

## 13. Implementation sequence and required evidence

1. Baseline: inventory and reproduce current paths; record failures already present before changes. Coordinate with
   existing runs/worktrees. One xcodebuild at a time; don't kill another session's run. No surprise force pushes.
2. Shared reliability: async save recovery, paired write, cancellation acknowledgement, unknown counts, stable
   creation retries. These are foundational to trustworthy UX, not optional polish.
3. Information architecture/copy and contextual field/visit destinations; no loss of existing features.
4. Form library lifecycle, response browsing, save-to-send continuation and recipient preservation.
5. Builder ordering, draft recovery, scoring comprehension, interactive preview and professional test mode.
6. Response-to-field workflow, history/provenance and version-safe comparisons.
7. Browser/real-link path, offline/error recovery and all Pro-state transitions.
8. One consolidated visual/task review, batched fixes in shared components, then targeted recapture/retest.
9. Relevant repository validators, unit/UI/web/emulator tests, required Fast/Full and warning/project-settings gates.
   Record actual commands/results and don't describe skipped or failing checks as passing. Expand testing only for
   new changes, failures or unresolved concerns. Never weaken a validator to hide a regression.
10. Update DESIGN.md, data/privacy/contracts when changed, traceability and progress. Deliver working code and an
    honest report of implemented behavior, test results, visual evidence and precise outstanding human-only checks.

No backend or Hosting deployment, App Store publishing, real-client messaging or permanent owner Pro grant is
authorized by this implementation prompt alone. Prepare code and local/emulator evidence; use only fictional data.
If the owner explicitly authorizes a real-device test, preserve their workspace and never erase it to get a green test.

## 14. Acceptance journeys (all must be accounted for)

A. A new esthetician distinguishes client field, visit field, client form, reusable option and tag without being
given a technical explanation. Treat this as a testable target, not a usability result already achieved.
B. Create a field for a person, fill it, find it under Information, mark it important, change the definition without
losing the value, and confirm another client has no copied value.
C. Record two visits with different custom values, find each in History, and retain prior details after edits or
field hiding. Correct a locked record through the existing correction flow.
D. Use one profession template, reorder/add questions, leave and resume its draft, preview as client, test scoring,
save, choose a recipient, create/copy/share a link without losing context or making a purchase.
E. Start from a client, create a new form in that context, save and return with the right form and same client chosen.
F. Receive an answer once, review it through both client and form routes, and keep new/reviewed status consistent.
G. Create a destination field from review, confirm the update, inspect provenance and recover from injected write
failure at every stage without silent partial changes or duplicates.
H. Send a later version, compare only compatible inputs and clearly show an unavailable or partial comparison.
I. Copy/share cancellation, expired link, answered link, offline cancellation and server retry all have honest states.
J. Lose/recover connectivity during creation/submission; retry and relaunch without duplicate links/answers or false success.
K. Non-Pro, active, grace, ended-Pro and DEBUG-test access produce the correct gates; saved data stays readable.
L. Browser client completes required/optional, multi-choice, text, number and yes/no, edits from review and submits
with RTL/localized digits and a mobile keyboard without points/results leaving the professional's app.
M. Simulation produces no real response, count, field update, external request or client notification; clearing it
leaves the actual record unchanged.
N. Duplicate/archive/restore a form without copying responses, breaking old links or deleting history.
O. Sign-out, lock, background, account change, process termination and iCloud/version arrival preserve the intended
ownership, privacy and recovery behavior. Do not leak data into another account.
P. Visual checks cover English and pt-BR plus stress languages such as German and Arabic; all fourteen languages
pass structural/localization checks, with missing human review reported truthfully.

Use synthetic fixtures and injected failures for meaningful tests. For new UI flows capture final real screen
images, including keyboard, empty/error/loading and long-content states. Label simulator versus physical-device,
local fake versus real endpoint and code inference versus reproduced defect. No award/quality claim substitutes
for this evidence. Stop only when the authorized implementation and validation are complete, or document the exact
external block while completing all independent work.
