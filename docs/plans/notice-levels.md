# Notice levels (NOTICE-1, D125)

Owner, 2026-11-30: "Too many notices and alerts take a lot of space; the user keeps looking everywhere. Keep them but
subtler, smaller, better spaced, by priority levels, consistent across the whole app and the booking site."

This file is the one place that says, for every notice of the app and of the booking site, which level it is and why.
The booking site is done in NOTICE-1 step 1. The app is applied in two parts: NOTICE-1 step 2 (everything outside the
client areas rebuilt tonight) and, inside those areas, by the package that owns the screen (RECORD-1, VISIT-1, MORE-1,
APPT-1, FORMS), from the tables below. Inventory read on 2026-11-30 at `638c49bb`: 289 app rows (207 component call
sites and 68 ad-hoc warning lines) and 42 web call sites.

## The levels

| Level | What it is for | App (target, on the KIT-1 views) | Booking site (`web/src/components/Feedback.tsx`) |
|---|---|---|---|
| **1, status line** | Only informs: a confirmation, an explanation, a status, how long something is held | Icon + one line in `Palette.ink2` (meta/footnote), **no box**; the icon carries the tone (sage done, amber waiting or late, ink2 neutral); wraps, never truncates; `FooterNote` is already this look | `StatusLine` (`.status-line`): icon (1.2 em) + `--ink-2` text at `--fs-meta`, no background; `tone` neutral, success, warning |
| **2, action line** | Needs an action, not urgent | One full-width row (the prototype's "Para ver" row, `.pver`): rose dot, the words in ink (callout semibold), the action word in rose text at the trailing edge ("Ver" / "View"), the whole row is the button, 44 pt minimum; two or more in one place fold into one line "N notices" that expands in place | none: a client page never asks for an action that is not urgent (every action notice there blocks, so it is level 3) |
| **3, card** | Blocks or is risky: offline **and** the page not taking bookings, allergies in Important to know, a safety line, an error that stops a save or send | Today's `InlineNotice` made smaller (the paywall's `isCompact` becomes the default: title metaStrong, message meta, padding `Spacing.row`), tinted: **coral only for safety** (allergies, reactions, minors, patch test, contraindication), **amber** for blocks and failures; one optional trailing action instead of a button stacked under it | `Notice` (`.notice`), kinds `warning` (amber) and `safety` (coral); padding 12 x 14, the title at the body's size (it no longer grows to callout size), icon 1.2 em; `ErrorNotice` takes an optional `title` |
| **Remove** | Redundant or obvious: says what the screen, a chip or the notice next to it already says | | |

## Rules (both apps)

1. **One notice per place.** When several could show in the same spot, the most serious one shows: safety L3, then
   blocking or failed L3, then L2, then L1; between two of the same level the place's own order decides. The others
   wait until it is resolved (or, for L2, fold into the "N notices" line). One owner per rule: `pickNotice`
   (`web/src/lib/noticeLevels.ts`, unit tested) on the site; in the app the KIT-1 views (D126,
   `DesignSystem/Components/Notices/`: `StatusLine` level 1, `ActionLine` level 2, `NoticeStack` + `NoticeStackRules`
   for the fold, whose "N notices" string already exists) and, per place, a pure priority list in that screen's
   `Support/` that orders the candidates before `NoticeStack` shows them.
2. **Where it matters.** A failed save or send sits next to the button that failed; nothing piles up on top of Home
   (its top slot holds at most one line); a notice about one card sits in that card.
3. **Gone when resolved.** Notices are computed from state (choose a time and "Choose a time first" goes; publish and
   "not online yet" goes); only confirmations are dismissed.
4. **Smaller, never fainter.** The line keeps `ink2` (AA, 4.5:1, on bg, surface and sunken, enhanced with Increase
   Contrast) and the card keeps its tone pair; no opacity on text. Measured: `web/scripts/check-contrast.ts` (the line
   icons on bg and surface added) and `web/test/e2e/notice-levels.spec.ts` on the rendered page in light and dark;
   in the app the existing `PaletteContrastTests`.
5. **Same words** as the prototype's table ("As mesmas palavras": "Tentar de novo", "Necessário", ...). Level changes
   alone change no words; a fold ("N notices") is the one new string in the app.
6. **Large text.** At the largest sizes the icon sits above the words or grows with them (the web icon is in em; the
   app keeps SNAP-1's icon-above rule for cards); no word is split.

## Booking site (done in this change)

| Where (page › place) | File | Today | Level | Why |
|---|---|---|---|---|
| Bk-1 › under her name: page paused | routes/booking/BookingHome.tsx | amber card, title + return date | **L3** card | the page is not taking bookings (blocks); first in the slot |
| Bk-1 › page paused for this client | BookingHome.tsx | amber card, could show together with the one above | **L3** card | blocks this client; shows only when the page itself is open (slot order 2), "Booking for someone else?" row only with it |
| Bk-1 › first booking confirmed by her | BookingHome.tsx | sage info box | **L1** line (info) | only informs; hidden while either pause shows (it says nothing true then) |
| Bk-2 › "Choose a service first" | routes/booking/ServiceStep.tsx | amber box | **L3** card | stops Continue; gone as soon as a service is chosen |
| Bk-2 › patch test | ServiceStep.tsx | grey box | **L1** line (info) | information, never a block (D62-12) |
| Bk-2 › where (home visit note), both places | ServiceStep.tsx | grey box | **L1** line (info / house) | explains how the address is asked |
| Bk-4 › "That time was just taken" + next times | routes/booking/TimeStep.tsx | amber card with chips | **L3** card | the chosen time is gone; gone when she picks again |
| Bk-4 › times could not load | TimeStep.tsx | ErrorNotice + Retry | **L3** card | nothing to choose from |
| Bk-4 › foot: "Choose a time first" / hold failed | TimeStep.tsx | two amber boxes could stack | **L3**, one at a time | the hint about the tap she just made wins; the hold error shows otherwise |
| Bk-4 › waiting list joined | routes/booking/WaitlistSheet.tsx | sage box | **L1** line (success) | the sheet title already says it |
| Bk-4 › waiting list failed | WaitlistSheet.tsx | ErrorNotice | **L3** card | the send failed |
| Bk-5 › total time with guests | routes/booking/YouStep.tsx | sage box | **L1** line (clock) | explains |
| Bk-6 › code failed / WhatsApp confirm failed | routes/booking/VerifyStep.tsx | ErrorNotice (two places) | **L3** card | the step cannot go on |
| Bk-7 › first visit failed | routes/booking/FirstVisitStep.tsx | ErrorNotice | **L3** card | the send failed |
| Bk-8 › "If you cannot come, please tell {name} in time." | routes/booking/ConfirmedStep.tsx | grey box with an alarm icon | **L1** line (info icon) | a polite request, not a warning |
| Bk-10 › request sent | routes/booking/ReviewStep.tsx | sage box | **L1** line (success) | the amber seal and the title already say it waits for her |
| Bk-10 › released at (verified and unverified) | ReviewStep.tsx | grey box | **L1** line (clock) | when the time is released |
| Bk-11 › find failed / code failed | routes/booking/FindPage.tsx | two ErrorNotices could stack | **L3**, one at a time | the search error (newest) first |
| Offer link › could not load | routes/booking/OfferStep.tsx | ErrorNotice inside the full-page state | **L3** card | kept inside the state |
| Bk-9 › under the title: "This appointment changed while the page was open" | routes/manage/ManagePage.tsx | sage info box | **L3** card (amber) | her last step did not go through; first in the slot |
| Bk-9 › she asked to move it | ManagePage.tsx | amber box | **L1** line (waiting, amber clock) | status; slot order 2 |
| Bk-9 › the move was declined | ManagePage.tsx | grey box | **L1** line (info) | status; slot order 3 |
| Bk-9 › free changes until / free period ended | ManagePage.tsx | grey or amber box inside the card | **L1** line (clock; amber when late) | explains the rule below |
| Bk-9 › waiting for her yes | ManagePage.tsx | amber box with title | **L1** line (waiting) | the status chip under the title already says it; the line explains |
| Bk-9 › "Thank you" / "No problem" after Will you be there? | ManagePage.tsx | sage / grey boxes | **L1** line (success / info) | confirmations |
| Bk-9 › action failed | ManagePage.tsx | ErrorNotice | **L3** card | the action did not happen |
| Bk-9 › this browser forgotten | ManagePage.tsx | grey box | **L1** line (success) | confirmation |
| Cl-9 › current time stays / is released | routes/manage/ReschedulePage.tsx | grey box | **L1** line (info) | explains |
| Cl-9 › times could not load, move failed | ReschedulePage.tsx | ErrorNotice | **L3** card | |
| Cl-6 › "This counts as a missed appointment" | routes/manage/CancelPage.tsx | amber card | **L3** card | risky: it counts against her limit (D47) |
| Cl-6 › cancel failed | CancelPage.tsx | ErrorNotice | **L3** card | |
| Cl-3 › service no longer offered online | routes/portal/RebookPage.tsx | amber box | **L3** card | blocks booking the same again |
| Cl-3 › errors | RebookPage.tsx | ErrorNotice | **L3** card | |
| Cl-4 › form cannot be sealed | routes/form/IntakePage.tsx | amber box + message button | **L3** card | nothing can be sent |
| Cl-4 › send failed | IntakePage.tsx | ErrorNotice **and** a second line "We could not send it… try again" | **L3**, one card | the hint is the card's title now; the separate line repeated "try again" (REMOVE) |
| Cl-5 › "Tap how your skin feels first" | routes/checkin/CheckInPage.tsx | amber box | **L3** card | stops the send |
| Cl-5 › irritated / reaction: contact a doctor | CheckInPage.tsx | coral box | **L3** card (safety) | safety |
| Cl-5, Cl-7 › seal failed, send failed | CheckInPage.tsx, routes/data/MyDataPage.tsx | amber box, ErrorNotice | **L3** card | |
| Every page › help slot: no number to message her | components/MessagePro.tsx | grey box | **L1** line (info) | explains |
| Kept as they are (not notices) | | `.well` lock line on the sealed pages, `.lead` "no free times" lines, `.field-error` lines under fields | n/a | an explanation, an empty state, and the smallest correct form of a field error |

Level 2 has no call site on the site. Places that could stack and now show one: Bk-1 under her name, Bk-9 under the
title, Bk-4's foot, Bk-11, Cl-4's send failure.

## One notice per place: the priority of every place that stacks today

Priority rule used everywhere below: **safety L3 > blocking/save-error L3 > L2 > L1**; one slot per place, the rest wait (or fold into the "N notices" L2 line). A save error always sits next to the button that failed, not in the top slot.

1. **Home top (under the greeting)**, `HomeContentView.swift:46-58` + first section: `SyncNoticeBanner` (offline / waiting / page out of date) + `ErrorNotice` hours could not be read + `TimeZoneNoticeCard` (+ its own `ErrorNotice`) + `HomePageOfflineCard` (first card of the content) + `HomeRegistrationCard` / `HomeHeldClientsCard` lower down + the avatar `WarningBadge`. Worst case today: 4 boxes before the next visit.
   Proposal: one slot under the greeting. Order: (a) L3 "offline AND page not taking bookings" (offline while `publishing.state` is blocked/error and not live) or held clients waiting; (b) L2 page offer (page not online yet), time zone (as the Calendar row, not the card), hours could not be read, iCloud full (stays the badge only); (c) L1 offline / changes waiting. Several L2 fold into "N notices" that expands. Registration/held cards move out of the top and become rows of the Today list ("Para ver") as L2.
2. **Calendar top**, `CalendarView.swift:29` (safe-area inset) + `CalendarContentView.swift:76-81`: `SyncNoticeBanner` + `TimeZoneNoticeRow` + its `ErrorNotice` + `calendar.error` `ErrorNotice`. Proposal: one line: listen error (L3, replaces the day anyway) > time zone row (L2) > sync (L1). The sync banner on Calendar is a duplicate of Home's; keep it only as the L1 line when nothing else shows.
3. **Booking page settings › notices**, `BookingSettingsContentView.swift:85-102` + `BookingReadinessSection.swift:61-80`: load error + save error + `PublishFailureNotice` + `PublishBlockedNotice` + "Add the required items to go online"/"Ready to go online" + services limit. Proposal: blocked (L3) > publish failure (L3/L2) > save error (L3, next to the changed row) > load error; readiness pending REMOVE; ready + services limit as L1 lines inside the section.
4. **Share link**, `ShareLinkView.swift:51-126`: save error + publish failure + publish blocked + "Your page is online" / "Offline" / "Not online yet" + notification offer. Proposal: blocked > failure > status L1 line (online/offline/not online are mutually exclusive already, but they coexist with a failure).
5. **Delete account sheet (offer step)**, `DeleteAccountSheet.swift:71-108`: "This cannot be undone." + upcoming visits (or "could not check") + subscription billed by Apple: three boxes in a row. Proposal: one L3 card with "cannot be undone" + upcoming line; subscription as L2 line with "Manage subscription".
6. **Appointment detail header**, `AppointmentContentView.swift:90-100, 206-237`: manual booking conflict/failed + `MoveRefusedNotice` + allergy notice + pre-visit checks + reminder row. Proposal: allergy L3 (safety) always first and alone as a card; conflict/move refused second as L3; failed-to-page L2; reminder/checks L1 rows.
7. **Before you start**, `BeforeYouStartContentView.swift:78-97`: action error + Important (allergies, coral) + photo reminder + pre-visit checks. Proposal: Important card (L3) > error (near button) > photo reminder L1.
8. **New appointment / Reschedule warnings**, `NewAppointmentContent.swift:186-195` + `SchedulingWarningsView`: one InlineNotice per warning (overlap, outside hours, break, buffer, patch test, contraindication, no form, cancels often...) + "Some checks are missing" + load error at top + save error at the bottom. Several warnings can show together (e.g. outside hours + buffer + no form + cancels often = 4 boxes). Proposal: safety (patch test, reaction, contraindication) L3 card; overlap L3; everything else folds into one L2 "N notices" line that expands.
9. **Booking request**, `BookingRequestContentView.swift:82-99`: cancels-often badge + error + unverified (coral) + reason (no-show limit coral / plan needed / held / new client) + held suggestion + outcome. Proposal: unverified L3 > error (L3) > reason (L2/L1) > outcome L1; the cancels-often badge already says what scheduling "cancels often" would repeat.
10. **Reschedule request**, `RescheduleRequestContentView.swift:71-87`: error + slot taken + closed + late request + outcome. Proposal: error > slot taken / closed (L1, exclusive phases) > late (L1) > outcome.
11. **No-show history**, `NoShowHistoryContentView.swift:56-77`: action error + count card + "Online booking is open again" + online booking status note. Proposal: error > status note (L2 if failed) > reset done L1.
12. **Cancel appointment**, `CancelAppointmentContentView.swift:72-87`: action error + policy notice. Fine as two (different places); policy notice L1.
13. **Availability list top**, `AvailabilityContentView.swift:95-112`: starter notice + load error + save error (starter hides on load error, but save error can coexist). Proposal: error > starter L1.
14. **Cancel policy / No-show policy**, `CancelPolicyView.swift:45-50`, `NoShowPolicyView.swift:45-61`: "Changes apply only to new bookings." + save error (+ policy off note). Proposal: move "Changes apply only to new bookings." into the existing lock footer as L1; error near the changed row.
15. **Block time done**, `BlockTimeDoneView.swift:29-40`: failed cancellations + share fallback + kept appointments. Proposal: failed L2 > share fallback L2 (collapse both into "2 notices") > kept L1.
16. **Visit form step (Treatment)**, `VisitFormStepView.swift:81-102`: `VisitAutosaveStatus` failed line ("Not saved yet...", Try again) + `TreatmentFailureNotice(.save)` ("We could not save this record...", Try again) + locked notice + heard nothing. The save failure shows twice. Proposal: keep the autosave line (L2), REMOVE the save ErrorNotice; locked L2; heard nothing L1.
17. **Review step**, `ReviewStepView.swift:24-50`: rejected + nothing kept + save failure. Proposal: save failure L3 at the button; others L1.
18. **Credentials / Services / Products / Add-ons / Tags / Quick replies / Record template lists**: load error + save error (+ page limit notice on Credentials and Add-ons). Proposal: one slot; save error > load error > limit L1.
19. **Field editor sheet**, `FieldEditorSheet.swift:38-41`: VM error + "This field was deleted on another device." Proposal: notFound only (it explains the error).
20. **Plan**, `PlanContentView.swift:109-121`: reassurance + offers error + purchase notice. Proposal: error/failed L3 > purchase L1 > reassurance L1 line.
21. **Notification settings**, `NotificationSettingsContentView.swift:25-28`: permission notice (L2) + save error. Fine; error near the toggle.
22. **Onboarding Ready step**, `ReadyStepView.swift:29-32`: amber InlineNotice + a toast with Try again for the same failure (`OnboardingViewModel.swift:320-325`). Duplicate: keep one (L3 card near Finish, or the toast).
23. **Client health**, `ClientHealthContentView.swift:99-104` + `HealthHistoryCard.swift:18`: error notice + minor notice. Proposal: minor (L3 safety) inside the card; error L2 at top.
24. **Photo viewer / Photo detail**: error + no-consent notice (+ FooterNote "To share this photo, first choose who can see it."). Proposal: error > no consent L1 (same wording as the Camera step's ink2 line).
25. **Quick access sheet**: `ICloudFullLine` in the profile card + link card `ErrorNotice`. Different cards; fine, but both amber.
26. **Waitlist**: sync error above the empty state; slot taken + share fallback. Proposal: slot taken L1, share fallback L2.
27. **Visit detail**: action error + draft notice (+ header status in amber). Proposal: error > draft L2; header status L1 not amber.
28. **Session plan**: status notice (ended / all done) + save error. Fine; error near button.
29. **Client WhatsApp / Other workspace / Record history**: error + one info notice each. Fine with the one-slot rule.
30. **Import sources**: `RegistrationLimitNote` + problem notice. Problem L3 > limit L1.

## App components (plan for step 2, on top of the KIT-1 level views)

Names below were written before KIT-1 landed; read "new `StatusLine`" and "new `ActionLine`" as KIT-1's
`StatusLine` and `ActionLine`, and "`NoticeSlot`" as `NoticeStack` fed by the place's priority list.

- **New `StatusLine` (L1)** in DesignSystem/Components: icon (footnote font) + one line in `Palette.ink2` (footnote, wraps, no truncation), no background; 44 pt min height only when tappable. Variants by icon only (info, clock, wifi.slash, cloud, lock, globe, check). Absorbs `FooterNote` (same look; FooterNote becomes `StatusLine` or a thin wrapper), `OnlineBookingStatusNote` non-error cases, `TimeZoneNoticeRow` visual, `Label{…} icon: info` lines in MessageClient, and the confirmation/explanation uses of `InlineNotice(.info)` (saved, ready, limit notices, policy notes). Amber/coral text used as status (Visit detail header, Record history "Locks in", reminder row, review "To review") moves to ink2 or a chip: amber is kept for "needs action".
- **New `ActionLine` (L2)**: one row, accent (rose) dot + text (meta, ink) + trailing action word (metaStrong, accent text, ≥44 pt), whole row tappable; with `count > 1` it renders "N notices" and expands into the list (DisclosureGroup-like, native). Absorbs: `ICloudFullLine`, `SyncNoticeBanner.pageOutOfDate` (tap → Booking page), `TimeZoneNoticeCard` on Home (use the Calendar row + Menu everywhere), `NotificationPermissionNotice`, notification settings permission notice, `HomePageOfflineCard` (go online / choose link), registration card, session plan / draft / locked notices with a button, share fallback, scheduling warnings fold, `OnlineBookingStatusNote.failed`, "hours could not be read", Quick access link error, To reach out refresh error.
- **`InlineNotice` → L3 card only**: keep the tinted box for `.safety` (coral: allergies, patch test, contraindication, minor, unverified) and `.warning` (amber: blocks, conflicts, irreversible). Drop `.info` (every info use maps to L1 or L2 above; there are 57 `.info` call sites under Screens/). Make it smaller: title metaStrong, message meta, padding Spacing.row, icon 15 pt (today's `isCompact` becomes the default), and allow one trailing action so callers stop stacking a belloSecondary button under it.
- **`ErrorNotice` → L3 card, same component as InlineNotice.warning**: title-less amber card with optional action; place it right above the button that failed (most sheets already do). The ~20 "could not load" errors that replace a whole screen would read better as the shared error state (`ScreenStateView`) than as a card at the top of an empty page. Bare coral text errors (Apple sign-in, sign-in, delete-account Apple, patch test, consent, form templates, plan legal, client message reset, saved step) should use this card for consistency, or all become a "FieldError" line; today two looks are used for the same thing.
- **`OfflineBanner` / `SyncNoticeBanner` → L1 by default**: offline and "changes waiting" become a `StatusLine` (wifi.slash / clock, ink2, no amber pill); escalate to L3 only when offline AND the booking page is not taking bookings (state blocked/error while not live), and to L2 for page out of date (tappable). One instance in the app at a time (Home top slot; Calendar shows it only when nothing else is in its slot).
- **`TimeZoneNotice`**: `.row` (Calendar) is already right; use `.row` on Home too and drop `TimeZoneNoticeCard` (its three choices are already in the row's native Menu). Its error stays an L3 `ErrorNotice` under the row.
- **`WarningBadge`**: keep (it is the L1 of iCloud full on Home); Quick access/More keep the ActionLine.
- **One slot per place**: a small `NoticeSlot` (or a pure `NoticePriority` in Support/) that takes the candidate notices of a place and returns the one to show (plus the count for the L2 fold), so the priority rule has one owner and is unit-tested.
- **Field errors** (coral line under a field, ~25 sites) stay as they are: they are already the smallest correct form; just make sure all use one `FieldError` style (footnote vs meta is mixed today).

## The app today (one phrase each)
- `InlineNotice` (DesignSystem/Components/InlineNotice.swift): tinted rounded box (Radius.tile, Spacing.md padding), 17 pt icon + bodyStrong title (+ meta message), all in the tint ink: `.safety` coral (coralBg/coralText, exclamationmark.triangle), `.info` sage (sageWash/sageText, info.circle), `.warning` amber (amberBg/amberText, exclamationmark.triangle); `isCompact` only on the paywall. No actions of its own (callers stack a belloSecondary button under it).
- `ErrorNotice` (ErrorNotice.swift): amber box like InlineNotice.warning, but the message is meta (no bold title), with an optional amber metaStrong text button ("Try again"/"Dismiss") on its own 44 pt row.
- `OfflineBanner` (OfflineBanner.swift): amber pill (amberBg, Radius.control, min 44 pt), 14 pt icon (wifi.slash / clock / triangle) + footnoteStrong amber line, slide-in transition.
- `SyncNoticeBanner` (Screens/Shared/Sync): picks one of three OfflineBanners (offline, waiting, page out of date) from the inbox queue and publisher; Home under the greeting, Calendar in the top safe-area inset.
- `ICloudFullLine` (Screens/Shared/Sync): amber pill button like OfflineBanner + trailing chevron, opens Privacy; Quick access and More profile cards.
- `WarningBadge`: 22 pt amber disc with an icon on the avatar edge (Home, iCloud full).
- `TimeZoneNoticeCard` (Screens/Shared/TimeZoneNotice): surface `belloCard` with globe, bold headline, three ink2 meta lines, a belloSecondary button and two link buttons (Home).
- `TimeZoneNoticeRow`: one quiet ink2 meta line with globe and up/down chevron, label of a native Menu (Calendar). Already the L1/L2 look we want.
- `OnlineBookingStatusNote`: ink2 footnote line with clock/info icon (waiting/no phone) or an ErrorNotice (failed).
- `FooterNote`: ink3 icon + ink2 footnote, no box (already L1).
- Ad-hoc lines: coral footnote/meta text under fields and above save buttons, amber meta status text, `Label` with info.circle in ink2.

## Which package applies which rows
- **rebuild**: `Screens/Clients` (list, form, profile, knowledge, import), `Screens/Records`, `Screens/RecordTemplate`, `Screens/Personalization` (no notice call sites), `Screens/Tags`, `Screens/QuickReplies` (saved answers, MORE-1), `Screens/Health` (forms live in `Health/FormTemplates`), `Screens/Appointments`, `Screens/Treatment`, plus record-related shared views `Screens/Shared/ClientRecord` and `Screens/Shared/OnlineBooking`. There is no `Screens/Profile` or `Screens/Forms` folder: the client profile is `Clients/Profile`, forms are `Health/FormTemplates`.
- Packages: RECORD-1 = Clients list/form/profile, Records history/photos/export, ClientRecord; VISIT-1 = Treatment, Records/Visit, Records/Incident; MORE-1 = RecordTemplate, Tags, Personalization, QuickReplies, Clients/Import; APPT-1 = Appointments/*; FORMS = Health/*.
- **now**: everything else (Home, Quick access, Calendar, Inbox, Alerts, BookingSettings, Availability, Services, Products, Credentials, Plan, Account, Privacy, RecoveryKey, Locked, NotificationSettings, LanguageRegion, Onboarding, OtherWorkspace, Team, FollowUps, ExportAll, Shared/Sync, Shared/TimeZoneNotice, Shared/ClientMessage, Shared/Agenda, Shared/BookingLink, Shared/Fields, Shared/Readiness).

## App, applied by NOTICE-1 step 2 (outside the client areas)

Rows as found on 2026-11-30 (the line numbers move; search the file). "(see Shared/Sync)" rows point at a shared
component row.

**Status (2026-11-30): applied.** Every "now" row below is done as its Level column says, except the choices recorded
in D125a: Home's page offer, registration and held-clients cards stay cards in the day's list; a blocked page is an
action line on Home and Calendar; the booking page's save error stays in its top place; the booking request's held
suggestion and the no-health-form warning are status lines; Block time done's and Booking confirmation's "failed"
lines are status lines in the failure tone (no action on those screens); "Plan needed" on a request is a status line.
The places with a priority list: `HomeNotices`, `CalendarNotice`, `BookingPageNotices`, `ShareLinkNotices`,
`AvailabilityNotices`, `CredentialsNotices`, `AddOnsNotices`, `BookingRequestNotices`, `RescheduleRequestNotices`,
`SchedulingWarningNotices`, `BlockTimeDoneNotices`. Keys no longer shown: `timeZoneNotice.headline`,
`timeZoneNotice.follows`, `bookingSettings.requirements.pendingTitle`, `account.saved`, `languageRegion.saved`.

### Home and Quick access

| Where (screen › place) | File:line | Today (component, tint, text en) | Shows when | Level | Why | Area/package |
|---|---|---|---|---|---|---|
| Home › top (under greeting) | Screens/Home/HomeContentView.swift:47 → Shared/Sync/SyncNoticeBanner | SyncNoticeBanner: OfflineBanner amber pill (see Shared/Sync rows) | offline / waiting / page out of date | (see Shared/Sync) |  | now |
| Home › top | Screens/Home/HomeContentView.swift:49 | ErrorNotice, amber, "Your working hours could not be read." + Try again | hours read failed | L2 | day still shows; retry; not blocking | now |
| Home › top | Screens/Home/HomeContentView.swift:58 → TimeZoneNoticeCard → Shared/TimeZoneNotice/TimeZoneNoticeContent.swift:52 | TimeZoneNoticeCard: surface card, globe, headline + difference + "follows" + region note, buttons Use my iPhone's time zone / Keep / Language and region | phone zone differs from business zone, not kept | L2 | needs a choice, not urgent; use Calendar's row on Home too | now |
| Home › time zone card error | Screens/Shared/TimeZoneNotice/TimeZoneNoticeCard.swift:31 | ErrorNotice, amber, "We could not change the time zone. Try again." (inside the card) | change failed | L3 | save error (inside the L2 row's menu result) | now |
| Home › avatar | Screens/Home/HomeContentView.swift:140 (.warningBadge) | WarningBadge: amber disc with cloud on avatar edge | iCloud full | L1 | already minimal; keep as the only Home sign | now |
| Home › first card | Screens/Home/HomeContentView.swift:233 → Cards/HomePageOfflineCard | Surface card, rose globe tile, "Your booking page is not online yet" / "Once it is online, clients can book you from your link, any time." (or needsLink / failed in coral "Your page didn't go online. See why in Booking page.") + Put my page online / Open Booking page | page never online (first days) | L2 (goOnline/needsLink); L3 (failed) | onboarding nudge with a button; failure blocks bookings | now |
| Home › registration card | Screens/Home/Cards/HomeRegistrationCard.swift | Surface card, "%lld free registrations left" / "You've used your %lld free registrations" + See plans / Not now | 3 or fewer free left | L2 | action, not urgent (usedUp = L3 only when held requests) | now |
| Home › held clients card | Screens/Home/Cards/HomeHeldClientsCard.swift | Surface card, held new clients count + value + See plans / See requests / Not now | online bookings held for plan | L3 | clients waiting, bookings not taken | now |
| Quick access › profile card | Screens/Home/QuickAccess/QuickAccessSheet.swift:76 → Shared/Sync/ICloudFullLine | ICloudFullLine: amber pill button, cloud, "iCloud is full: new changes stay on this iPhone" + chevron | iCloud full | L2 | action (opens Privacy), not urgent | now |
| Quick access › link card | Screens/Home/QuickAccess/QuickAccessSheet.swift:122 | ErrorNotice, amber, "Your booking page could not be read." + Try again | link load failed | L2 | retry; replaces one card | now |

### Shared components (used by several screens)

| Where (screen › place) | File:line | Today (component, tint, text en) | Shows when | Level | Why | Area/package |
|---|---|---|---|---|---|---|
| Visits to close (Home + Alerts) | Screens/Shared/Agenda/ToClose/VisitsToCloseContent.swift:45 | ErrorNotice, amber, VM error + Dismiss | close action failed | L3 | save error | now |
| Client message › pause | Screens/Shared/ClientMessage/ClientMessageContentView.swift:152 | InlineNotice .info, sage, "%@ cannot book online right now" / "Online booking is stopped for this client..." or "They reached your no-show limit..." + Allow online booking again / Start the count again | client paused from online booking | L2 | status + action | now (client messaging; consider RECORD-1) |
| Client message › health form | Screens/Shared/ClientMessage/ClientMessageContentView.swift:178 | InlineNotice .info, sage, "No link for the form yet" / "The link comes with a visit on your booking page: none was found, or you're offline. You can keep a copy of your own form in Health and consents." | no form link | L1 | explains missing option | now (consider FORMS) |
| Sync banner (Home top, Calendar top inset) | Screens/Shared/Sync/SyncNoticeBanner.swift:31 | OfflineBanner: amber pill 44 pt, wifi.slash, footnoteStrong, "You're offline. Changes go out when you're back online." | no network | L1 (L3 only when page live AND changes to the page are queued → see Stacks) | offline is normal (doc says informs, never blocks) | now |
| Sync banner (Home top, Calendar top inset) | Screens/Shared/Sync/SyncNoticeBanner.swift:34 | OfflineBanner: amber pill, clock, "Some changes are waiting to go out. Bello Hub keeps trying." | queue has pending items online | L1 | self-resolving | now |
| Sync banner (Home top, Calendar top inset) | Screens/Shared/Sync/SyncNoticeBanner.swift:37 | OfflineBanner: amber pill, exclamationmark.triangle, "Your booking page is not up to date. See Booking page in More." | publish state stale/error | L2 (L3 if page blocked/not taking bookings) | needs a visit to Booking page; make the row tappable | now |
| Time zone notice row (Calendar) | Screens/Shared/TimeZoneNotice/TimeZoneNoticeContent.swift:92 → TimeZoneNoticeRow.swift | globe + ink2 meta line + chevron.up.chevron.down; native Menu | zones differ | L1/L2 hybrid (keep as is: model for L2 line) | already a quiet row | now |

### Calendar and scheduling sheets

| Where (screen › place) | File:line | Today (component, tint, text en) | Shows when | Level | Why | Area/package |
|---|---|---|---|---|---|---|
| Calendar › top inset (all modes) | Screens/Calendar/CalendarView.swift:29 → Shared/Sync/SyncNoticeBanner | SyncNoticeBanner (OfflineBanner rows, see Shared/Sync) | offline / changes waiting / page out of date | (see Shared/Sync) | same banner as Home | now |
| Calendar › header | Screens/Calendar/CalendarContentView.swift:134 → TimeZoneNoticeRow | TimeZoneNoticeRow: globe + ink2 line + chevron (menu) | phone zone differs, not kept | L1 | already a quiet line; the model for L1 | now |
| Calendar › body | Screens/Calendar/CalendarContentView.swift:79 | ErrorNotice, amber, VM listen error + Try again | listen failed (replaces day) | L3 | screen cannot show data | now |
| Calendar › time zone row error | Screens/Shared/TimeZoneNotice/TimeZoneNoticeContent.swift:63 | ErrorNotice, amber, "We could not change the time zone. Try again." | "Use my iPhone's time zone" failed | L3 | save error | now |
| Blocked times list | Screens/Calendar/BlockList/BlockListContent.swift:50 | ErrorNotice, amber, VM error + Try again | listen failed (whole list) | L3 | screen cannot load | now |
| Block time › top | Screens/Calendar/BlockTime/BlockTimeContent.swift:97 | ErrorNotice, amber, VM load error + Try again | load failed | L3 | cannot load | now |
| Block time › save bar | Screens/Calendar/BlockTime/BlockTimeContent.swift:223 | ErrorNotice, amber, VM save error | save failed | L3 | save error | now |
| Block time done | Screens/Calendar/BlockTime/BlockTimeDoneView.swift:30 | InlineNotice .warning, amber, "Some appointments could not be canceled" / "The time is blocked. Open each one to cancel it." | cancellations failed | L2 | she must act on each, not blocking | now |
| Block time done | Screens/Calendar/BlockTime/BlockTimeDoneView.swift:37 | InlineNotice .info, sage, "Some appointments are still booked" / "They stay in your calendar inside the blocked time." | kept appointments | L1 | explanation | now |
| Booking confirmation (new appt done) | Screens/Calendar/NewAppointment/BookingConfirmationView.swift:169 | InlineNotice .warning, amber, "It goes to your booking page when you're online." | page registration waiting (offline) | L1 | informs; resolves by itself | now |
| Booking confirmation (new appt done) | Screens/Calendar/NewAppointment/BookingConfirmationView.swift:172 | InlineNotice .warning, amber, "It isn't on your booking page yet. Open the appointment to try again." | page registration failed | L2 | needs a retry, not urgent | now |
| New appointment › top | Screens/Calendar/NewAppointment/NewAppointmentContent.swift:116 | ErrorNotice, amber, VM load error + Try again | load failed | L3 | cannot load | now |
| New appointment › warnings | Screens/Calendar/NewAppointment/NewAppointmentContent.swift:189 → Calendar/Shared/SchedulingWarningsView.swift:18 | InlineNotice per SchedulingWarningText entry (one card each, see next rows) | any warning | (per entry) |  | now |
| New appt / Reschedule › warning: overlap | Screens/Calendar/Support/SchedulingWarningText.swift (overlap) | InlineNotice .warning, amber, "Overlaps with %@." / "Two appointments would be at the same time." | time overlaps another | L3 | blocks booking (button becomes Choose another time) | now |
| New appt / Reschedule › warning: in the past | SchedulingWarningText (inThePast) | InlineNotice .warning, amber, "This time has already passed." / "You can still book it, for example a past visit." | start < now | L1 | allowed, just informs | now |
| New appt / Reschedule › warning: blocked | SchedulingWarningText (blocked) | InlineNotice .warning, amber, "This time is blocked." / "You closed it in your calendar." | inside a block | L1 | her own block; allowed | now |
| New appt / Reschedule › warning: day off | SchedulingWarningText (dayOff) | InlineNotice .warning, amber, "This day is closed." / "It is one of your days off." | day off | L1 | informs | now |
| New appt / Reschedule › warning: closed day | SchedulingWarningText (closedDay) | InlineNotice .warning, amber, "You do not work this day." / "It is outside your weekly hours." | closed weekday | L1 | informs | now |
| New appt / Reschedule › warning: outside hours | SchedulingWarningText (outsideHours) | InlineNotice .warning, amber, "Starts before / Ends after your working hours." / "Falls between your working stretches." + "It is outside your working hours." | outside hours | L1 | informs | now |
| New appt / Reschedule › warning: break | SchedulingWarningText (insideBreak) | InlineNotice .warning, amber, "It runs into %@." / "That time is one of your breaks." | inside a break | L1 | informs | now |
| New appt / Reschedule › warning: buffer | SchedulingWarningText (buffer) | InlineNotice .warning, amber, "Tight with the appointment next to it." / "You like %@ between appointments." | buffer too short | L1 | informs | now |
| New appt / Reschedule › warning: patch test | SchedulingWarningText (missingPatchTest) | InlineNotice .safety, coral, "No patch test on record for %@." / "%1$@ asks for one at least %2$@ before." | service needs patch test, none on record | L3 | safety | now |
| New appt / Reschedule › warning: patch reaction | SchedulingWarningText (patchTestReaction) | InlineNotice .safety, coral, "You noted a reaction on the latest patch test of %@." / "Your note is in Health and consents." | reaction noted | L3 | safety | now |
| New appt / Reschedule › warning: contraindication | SchedulingWarningText (contraindicated) | InlineNotice .safety, coral, "The health form mentions something you flagged." / "On the form: %1$@. Flagged for %2$@." | form matches flagged item | L3 | safety | now |
| New appt / Reschedule › warning: no form | SchedulingWarningText (noHealthForm) | InlineNotice .info, sage, "No health form on record for %@." / "Nothing to compare with what you flagged for %@." | service has flags, client has no form | L2 | action: send health form | now |
| New appt / Reschedule › warning: cancels often | SchedulingWarningText (cancelsOften) | InlineNotice .info, sage, "%@ cancels or misses appointments often." / "A reminder the day before may help." | client flagged cancels often | L1 | same as the "Cancels often" badge on the client; keep one | now |
| New appointment › warnings | Screens/Calendar/NewAppointment/NewAppointmentContent.swift:191 | InlineNotice .info, sage, "Some checks are missing" / "The client's health form or visits couldn't be read, so some warnings may not show." | context read failed | L1 | informs a partial read | now |
| New appointment › action bar | Screens/Calendar/NewAppointment/NewAppointmentContent.swift:205 | ErrorNotice, amber, VM save error | booking failed | L3 | save error | now |
| Reschedule › closed | Screens/Calendar/Reschedule/RescheduleContent.swift:70 | InlineNotice .info, sage, "This appointment is closed and can no longer be moved." | closed appointment (whole screen) | L1 | explains closed screen | now |
| Reschedule › not found | Screens/Calendar/Reschedule/RescheduleContent.swift:79 | ErrorNotice, amber, VM load error + Try again | load failed (whole screen) | L3 | cannot load | now |
| Reschedule › warnings | Screens/Calendar/Reschedule/RescheduleContent.swift:185 → SchedulingWarningsView | InlineNotice per entry (see warning rows) | any warning | (per entry) |  | now |
| Reschedule › confirm bar | Screens/Calendar/Reschedule/RescheduleContent.swift:197 | ErrorNotice, amber, VM save error | move failed | L3 | save error | now |
| Week at a glance › top | Screens/Calendar/WeekGlance/WeekGlanceContent.swift:39 | ErrorNotice, amber, VM load error + Try again | load failed | L3 | cannot load | now |

### Inbox (requests, waitlist)

| Where (screen › place) | File:line | Today (component, tint, text en) | Shows when | Level | Why | Area/package |
|---|---|---|---|---|---|---|
| Booking request › under header | Screens/Inbox/BookingRequest/BookingRequestContentView.swift:85 | ErrorNotice, amber, VM error | answer failed | L3 | send error | now |
| Booking request › held suggestion | Screens/Inbox/BookingRequest/BookingRequestContentView.swift:148 | InlineNotice .info, sage, "Time suggested: %@" / "Held for %1$@ until %2$@. Send the link again if they did not get it." + Send the link again | suggestion held | L2 | status + optional action | now |
| Booking request › reason | Screens/Inbox/BookingRequest/BookingRequestContentView.swift:207 | InlineNotice .safety, coral, "You asked to confirm %@'s bookings." / "This client reached your no-show limit." + See history | no-show limit reached | L2 | her own rule; decision, not safety (coral overstates) | now |
| Booking request › reason | Screens/Inbox/BookingRequest/BookingRequestContentView.swift:226 | InlineNotice .warning, amber, "Your first 10 clients were free" / "With Bello Hub Pro you can accept %@ and every new client. Approve opens the plan; once you subscribe, it's approved." | plan needed to approve | L2 | explains what Approve does | now |
| Booking request › reason | Screens/Inbox/BookingRequest/BookingRequestContentView.swift:232 | InlineNotice .info, sage, "Waiting for your yes" / "It came in after your first 10 clients. You can approve it now." | held for plan, now has plan | L1 | explanation | now |
| Booking request › reason | Screens/Inbox/BookingRequest/BookingRequestContentView.swift:238 | InlineNotice .info, sage, "A new client" / "New clients wait for your yes, as your booking rules say." | new client rule | L1 | explanation of her own rule | now |
| Booking request › unverified | Screens/Inbox/BookingRequest/BookingRequestContentView.swift:266 | InlineNotice .safety, coral, "Not verified" / "The client didn't get the code. Check that the WhatsApp came from %1$@ with the reference %2$@." (+ ink2 line "If you do not answer, the time opens up again on %@.") | request not verified | L3 | fraud/safety risk | now |
| Booking request › outcome | Screens/Inbox/BookingRequest/BookingRequestContentView.swift:95 → Components/RequestOutcomeNotice.swift:31, :33, :35 | Sending: surface card with spinner "Sending your answer…" / "Saved. It goes when you're back online."; accepted: InlineNotice .info "Approved. The visit is in your calendar."; declined: .info "Declined. Nothing was booked."; withdrawn: .warning "The client withdrew this request." | after answering / withdrawn | L1 (all) | confirmations and status | now |
| Suggest time sheet | Screens/Inbox/BookingRequest/SuggestTimeSheet.swift:26 | ErrorNotice, amber, VM suggestion error | suggest failed | L3 | send error | now |
| Suggest time sheet › sent | Screens/Inbox/BookingRequest/SuggestTimeSheet.swift:80 | InlineNotice .info, sage, "The time is kept for 3 hours" / "Send the link so the client can book it. The request was declined." | after suggestion | L1 | confirmation; share button below | now |
| Reschedule request › under header | Screens/Inbox/RescheduleRequest/RescheduleRequestContentView.swift:72 | ErrorNotice, amber, VM error | answer failed | L3 | send error | now |
| Reschedule request | Screens/Inbox/RescheduleRequest/RescheduleRequestContentView.swift:75 | InlineNotice .warning, amber, "That time is no longer free" / "It was booked first. The visit keeps its current time." | slot taken | L1 | outcome; nothing to do | now |
| Reschedule request | Screens/Inbox/RescheduleRequest/RescheduleRequestContentView.swift:148 | InlineNotice .info, sage, "This request is closed" / "The visit was canceled or moved after %@ asked." | visit changed | L1 | status | now |
| Reschedule request | Screens/Inbox/RescheduleRequest/RescheduleRequestContentView.swift:176 | InlineNotice .warning, amber, "Asked %@ before the visit" / "Your rule: free changes up to %@ before, then clients send a request." | late request | L1 | explains her rule; amber overstates | now |
| Reschedule request › outcome | Screens/Inbox/RescheduleRequest/RescheduleRequestContentView.swift:83 → RequestOutcomeNotice | accepted "Moved. Your calendar shows the new time." / declined "Declined. The visit keeps its time." / withdrawn / sending | after answering | L1 | confirmation | now |
| Waitlist › empty | Screens/Inbox/Waitlist/WaitlistContentView.swift:84 | ErrorNotice, amber, VM sync error | sync failed and empty | L2 | list may be stale; retry by pull | now |
| Waitlist › after hero | Screens/Inbox/Waitlist/WaitlistContentView.swift:92 | InlineNotice .warning, amber, "This time was taken in the meantime." | offered time taken | L1 | outcome | now |
| Waitlist offer time sheet | Screens/Inbox/Waitlist/WaitlistOfferTimeSheet.swift:24 | ErrorNotice, amber, VM error | offer failed | L3 | send error | now |

### Alerts tab

| Where (screen › place) | File:line | Today (component, tint, text en) | Shows when | Level | Why | Area/package |
|---|---|---|---|---|---|---|
| Alerts › top permission notice | Screens/Alerts/AlertsContentView.swift:334 → Screens/Alerts/Cards/NotificationPermissionNotice.swift:39 | InlineNotice .info, sage + secondary button (Turn on / Open Settings); text per NotificationSettingsRules (resolved below) | notifications not authorized/denied | L2 | action, not urgent | now |

### Booking settings (booking page)

| Where (screen › place) | File:line | Today (component, tint, text en) | Shows when | Level | Why | Area/package |
|---|---|---|---|---|---|---|
| Booking page › notices (top) | Screens/BookingSettings/BookingSettingsContentView.swift:87 | ErrorNotice, amber, VM load error + Try again | load failed | L3 | screen cannot load | now |
| Booking page › notices (top) | Screens/BookingSettings/BookingSettingsContentView.swift:91 | ErrorNotice, amber, VM save error + Dismiss | save failed | L3 | save error | now |
| Booking page › notices (top) | Screens/BookingSettings/BookingSettingsContentView.swift:95 → Cards/PublishFailureNotice.swift:18 | ErrorNotice, amber, PublishStatusText.failure, e.g. "No connection. Your latest changes go to your page once you're connected." / "No connection. Try again once you're connected." / "That link is taken. Choose another one." / "The server is busy..." / "Your page could not be published..." (+ Try again when retry helps) | publishing.state == .error | L3 when !wasOnline or keyMismatch/rejected; L2 when wasOnline && offline/busy (page still live, auto-retries) | page not taking changes vs. still live | now |
| Booking page › notices (top) | Screens/BookingSettings/BookingSettingsContentView.swift:99 → Cards/PublishBlockedNotice.swift:18 | ErrorNotice, amber, "Online, but no service is switched on, so clients can't book." + secondary button Services | publishing.state == .blocked | L3 | page live but not taking bookings | now |
| Booking page › Before going online section | Screens/BookingSettings/Cards/BookingReadinessSection.swift:63 | InlineNotice .warning, amber, "Add the required items to go online" | not live and checklist incomplete | REMOVE | repeats section title "Before going online" + unchecked rows | now |
| Booking page › Before going online section | Screens/BookingSettings/Cards/BookingReadinessSection.swift:69 | InlineNotice .info, sage, "Ready to go online" | not live and checklist complete | L1 | status; checklist already all ticked | now |
| Booking page › Before going online section | Screens/BookingSettings/Cards/BookingReadinessSection.swift:76 | InlineNotice .info, sage, "Your page shows %lld services at most" | more active services than the page limit | L1 | explanation | now |
| Cancel policy › top | Screens/BookingSettings/CancelPolicy/CancelPolicyView.swift:45 | InlineNotice .info, sage, "Changes apply only to new bookings." | always | L1 | footnote-type explanation (could be the footer) | now |
| Cancel policy › top | Screens/BookingSettings/CancelPolicy/CancelPolicyView.swift:48 | ErrorNotice, amber, VM save error + Dismiss | save failed | L3 | save error | now |
| Client WhatsApp › top | Screens/BookingSettings/ClientWhatsApp/ClientWhatsAppView.swift:26 | ErrorNotice, amber, VM save error | save failed | L3 | save error | now |
| Client WhatsApp › after actions | Screens/BookingSettings/ClientWhatsApp/ClientWhatsAppView.swift:31 | InlineNotice .info, sage, "No WhatsApp on your page" / "Clients can still book, change and cancel. Save a number so they can write to you." | no number shown | L1 | explains state; field right above is the action | now |
| No-show policy › top | Screens/BookingSettings/NoShowPolicy/NoShowPolicyView.swift:46 | ErrorNotice, amber, VM save error + Dismiss | save failed | L3 | save error | now |
| No-show policy › top | Screens/BookingSettings/NoShowPolicy/NoShowPolicyView.swift:49 | InlineNotice .info, sage, "Changes apply only to new bookings." | always | L1 | explanation; move next to footer | now |
| No-show policy › body (policy off) | Screens/BookingSettings/NoShowPolicy/NoShowPolicyView.swift:59 | InlineNotice .info, sage, "Anyone can book online. No-shows are still noted on each client's profile." | policy off | L1 | explains the off toggle | now |
| Share link › load fail | Screens/BookingSettings/ShareLink/ShareLinkScreen.swift:32 | ErrorNotice, amber, load failure text + Try again | link load failed (whole screen) | L3 | screen cannot load | now |
| Share link › top | Screens/BookingSettings/ShareLink/ShareLinkView.swift:52 | ErrorNotice, amber, VM save error + Dismiss | saving address failed | L3 | save error | now |
| Share link › publish notice | Screens/BookingSettings/ShareLink/ShareLinkView.swift:83 → PublishFailureNotice | ErrorNotice, amber, PublishStatusText.failure (see Booking page row) | publishing.state == .error | L3 / L2 (as Booking page) | same rule as Booking page | now |
| Share link › publish notice | Screens/BookingSettings/ShareLink/ShareLinkView.swift:87 → PublishBlockedNotice | ErrorNotice, amber, "Online, but no service is switched on, so clients can't book." + Services | publishing.state == .blocked | L3 | not taking bookings | now |
| Share link › publish notice | Screens/BookingSettings/ShareLink/ShareLinkView.swift:92 | InlineNotice .info, sage, "Your page is online" | page live | L1 | status confirmation | now |
| Share link › not online | Screens/BookingSettings/ShareLink/ShareLinkView.swift:120 | InlineNotice .info, sage, "Offline" / "Offline. Your link says you're not taking bookings." | publishing.state == .stopped | L1 | her own choice; status | now |
| Share link › not online | Screens/BookingSettings/ShareLink/ShareLinkView.swift:125 | InlineNotice .info, sage, "Not online yet" / "The link works once you go online." | never published | L1 | status; Go online button sits below | now |
| Pause sheet › top | Screens/BookingSettings/Sheets/PauseSheet.swift:33 | ErrorNotice, amber, VM save error | save failed | L3 | save error | now |
| Workplace › top | Screens/BookingSettings/Workplace/WorkplaceView.swift:35 | ErrorNotice, amber, VM save error + Dismiss | save failed | L3 | save error | now |

### Availability (hours)

| Where (screen › place) | File:line | Today (component, tint, text en) | Shows when | Level | Why | Area/package |
|---|---|---|---|---|---|---|
| Availability › list top | Screens/Availability/AvailabilityContentView.swift:96 | InlineNotice .info, sage, "Starting hours" / "A suggestion. Change anything and they're saved." | starter hours, loaded, no error | L1 | explanation | now |
| Availability › list top | Screens/Availability/AvailabilityContentView.swift:102 | ErrorNotice, amber, VM load error + Try again | load failed | L3 | screen cannot show data | now |
| Availability › list top | Screens/Availability/AvailabilityContentView.swift:108 | ErrorNotice, amber, VM save error + Dismiss | save failed | L3 | save error | now |
| Break sheet › top | Screens/Availability/Sheets/BreakSheet.swift:41 | ErrorNotice, amber, VM save error | save failed | L3 | save error | now |
| Day hours sheet › top | Screens/Availability/Sheets/DayHoursSheet.swift:34 | ErrorNotice, amber, VM save error | save failed | L3 | save error | now |
| Day off sheet › top | Screens/Availability/Sheets/DayOffSheet.swift:38 | ErrorNotice, amber, VM save error | save failed | L3 | save error | now |

### Business settings (credentials, services, products, add-ons, quick replies, workplace)

| Where (screen › place) | File:line | Today (component, tint, text en) | Shows when | Level | Why | Area/package |
|---|---|---|---|---|---|---|
| Credentials › notices | Screens/Credentials/CredentialsContentView.swift:82 | ErrorNotice, amber, VM load error + Try again | load failed | L3 | cannot load | now |
| Credentials › notices | Screens/Credentials/CredentialsContentView.swift:90 | ErrorNotice, amber, VM save error + Dismiss | save failed | L3 | save error | now |
| Credentials › notices | Screens/Credentials/CredentialsContentView.swift:98 | InlineNotice .info, sage, "Your booking page shows only the first %lld credentials in this list." | more credentials than page limit | L1 | explanation | now |
| Credential editor sheet | Screens/Credentials/Sheets/CredentialEditorSheet.swift:38 | ErrorNotice, amber, VM save error | save failed | L3 | save error | now |
| Credentials preview sheet | Screens/Credentials/Sheets/CredentialsPreviewSheet.swift:25 | InlineNotice .info, sage, "Clients don't see these: Show on my booking page is off." | show on page off | L1 | status | now |
| Credentials preview sheet | Screens/Credentials/Sheets/CredentialsPreviewSheet.swift:28 | InlineNotice .info, sage, "Nothing to show yet. Add a credential or your registration." | empty | L1 | is an empty state, not a notice | now |
| Products › notices | Screens/Products/ProductsContentView.swift:79 | ErrorNotice, amber, VM load error + Try again | load failed | L3 | cannot load | now |
| Products › notices | Screens/Products/ProductsContentView.swift:87 | ErrorNotice, amber, VM save error + Dismiss | save failed | L3 | save error | now |
| Product editor sheet | Screens/Products/Sheets/ProductEditorSheet.swift:38 | ErrorNotice, amber, VM save error | save failed | L3 | save error | now |
| Add-ons › notices | Screens/Services/AddOns/AddOnsContentView.swift:100 | ErrorNotice, amber, VM load error + Try again | load failed | L3 | cannot load | now |
| Add-ons › notices | Screens/Services/AddOns/AddOnsContentView.swift:108 | ErrorNotice, amber, VM save error + Dismiss | save failed | L3 | save error | now |
| Add-ons › notices | Screens/Services/AddOns/AddOnsContentView.swift:116 | InlineNotice .info, sage, "Your page offers only the first %lld. Drag the ones you want to the top." | more add-ons than page limit | L1 | explanation | now |
| Add-on editor sheet | Screens/Services/AddOns/Sheets/AddOnEditorSheet.swift:39 | ErrorNotice, amber, VM save error | save failed | L3 | save error | now |
| Service categories | Screens/Services/Categories/ServiceCategoriesView.swift:66 | ErrorNotice, amber, VM save error + Dismiss | save failed | L3 | save error | now |
| Services › notices | Screens/Services/ServicesContentView.swift:62 | ErrorNotice, amber, VM load error + Try again | load failed | L3 | cannot load | now |
| Services › notices | Screens/Services/ServicesContentView.swift:70 | ErrorNotice, amber, VM save error + Dismiss | save failed | L3 | save error | now |
| Service editor sheet | Screens/Services/Sheets/ServiceEditorSheet.swift:42 | ErrorNotice, amber, VM save error | save failed | L3 | save error | now |

### Plan / paywall

| Where (screen › place) | File:line | Today (component, tint, text en) | Shows when | Level | Why | Area/package |
|---|---|---|---|---|---|---|
| Plan › header | Screens/Plan/PlanContentView.swift:109 | InlineNotice .info, sage (compact on small screens), "Your clients, appointments and records stay open and editable." | always | L1 | reassurance; a line, not a box | now |
| Plan › notices | Screens/Plan/PlanContentView.swift:116 | ErrorNotice, amber, VM offers error + Try again | products load failed | L3 | cannot buy | now |
| Plan › notices | Screens/Plan/PlanContentView.swift:120 | InlineNotice .info / .warning(failed): "You are on Bello Hub Pro. Thank you." / "Your plan is back on this iPhone." / "No purchase to restore with this Apple Account." / "Waiting for approval..." / "The App Store could not complete that. Try again in a moment." | after purchase/restore | L1 (purchased/restored/nothing/pending); L3 (failed) | confirmation vs purchase error | now |

### Account

| Where (screen › place) | File:line | Today (component, tint, text en) | Shows when | Level | Why | Area/package |
|---|---|---|---|---|---|---|
| Account › notices (top) | Screens/Account/AccountContentView.swift:91 | ErrorNotice, amber, VM save/load error text | profile save or load failed | L3 | save error | now |
| Account › notices (top) | Screens/Account/AccountContentView.swift:94 | InlineNotice .info, sage, "Saved." | 3 s after a save | REMOVE | autosave confirmation; toast/nothing is enough | now |
| Account › Profession | Screens/Account/Profession/ProfessionEditView.swift:32 | InlineNotice .warning, amber, VM error text | saving professions failed | L3 | save error | now |
| Account › Delete sheet › offer | Screens/Account/Sheets/DeleteAccountSheet.swift:71 | InlineNotice .warning, amber, "This cannot be undone." | always on offer step | L3 | irreversible risk | now |
| Account › Delete sheet › offer | Screens/Account/Sheets/DeleteAccountSheet.swift:74 | InlineNotice .warning, amber, "%lld upcoming online visits will be canceled" + "We let each of those clients know by email, if they gave one." | has upcoming online bookings | L3 | risk to clients; merge with "cannot be undone" card | now |
| Account › Delete sheet › offer | Screens/Account/Sheets/DeleteAccountSheet.swift:85 | InlineNotice .warning, amber, "We couldn't check your upcoming online visits. Any still booked will be canceled." | upcoming read failed | L3 | risk; same slot as row above (either/or) | now |
| Account › Delete sheet › offer | Screens/Account/Sheets/DeleteAccountSheet.swift:105 | InlineNotice .info, sage, "Bello Hub Pro is billed by Apple" / "Deleting your account doesn't cancel it..." + secondary button "Manage subscription" | active plan | L2 | action, not blocking (Manage subscription) | now |
| Account › Delete sheet › confirm | Screens/Account/Sheets/DeleteAccountSheet.swift:124 | ErrorNotice, amber, VM deletion error | deletion failed | L3 | action failed | now |

### Privacy, export, recovery, locked

| Where (screen › place) | File:line | Today (component, tint, text en) | Shows when | Level | Why | Area/package |
|---|---|---|---|---|---|---|
| Export all › top | Screens/ExportAll/ExportAllContentView.swift:27 | ErrorNotice, amber, "Couldn't prepare the export. Check your iPhone's storage and try again." | export failed | L3 | action failed | now |
| Export all › ready | Screens/ExportAll/ExportAllContentView.swift:84 | InlineNotice .info, sage, "Your export is ready" / "Save or share it now. It's removed when you leave this screen." | file prepared | L1 | confirmation + Share button below | now |
| Privacy › advanced › inbox key | Screens/Privacy/Advanced/PrivacyAdvancedSection.swift:79 | ErrorNotice, amber, VM replace-key error | replace key failed | L3 | action error | now |
| Privacy › Legal section | Screens/Privacy/PrivacyContentView.swift:188 | ErrorNotice, amber, VM legal open error | legal doc failed to open | L2 | retry by tapping again | now |
| Recovery key › notices | Screens/RecoveryKey/RecoveryKeyContentView.swift:51 | InlineNotice .warning, amber, "No key on this iPhone" / "Restore it from your 12 words on the lock screen first." or "Not recognized" / "Try again, or use your passcode." | reveal failed | L3 (noKey) / L1 (notRecognized) | blocked vs retry hint | now |
| Restore key sheet | Screens/RecoveryKey/Sheets/RestoreKeySheet.swift:30 | ErrorNotice, amber, issue text (words wrong / not matching) | restore failed | L3 | blocks restore | now |

### Notification settings

| Where (screen › place) | File:line | Today (component, tint, text en) | Shows when | Level | Why | Area/package |
|---|---|---|---|---|---|---|
| Notifications › top | Screens/NotificationSettings/NotificationSettingsContentView.swift:51 | InlineNotice .info, sage, "Allow notifications" / "Your iPhone asks once. You can change it later in Settings." + Allow | permission not asked | L2 | action, not urgent | now |
| Notifications › top | Screens/NotificationSettings/NotificationSettingsContentView.swift:62 | InlineNotice .warning, amber, "Notifications are off" / "Turn them on in Settings to get alerts about bookings and clients." (+ Open Settings) | permission denied | L2 | action, not urgent | now |
| Notifications › top | Screens/NotificationSettings/NotificationSettingsContentView.swift:27 | ErrorNotice, amber, VM save error | save failed | L3 | save error | now |

### Language, locked, more, misc settings

| Where (screen › place) | File:line | Today (component, tint, text en) | Shows when | Level | Why | Area/package |
|---|---|---|---|---|---|---|
| Language and region › top | Screens/LanguageRegion/LanguageRegionContentView.swift:81 | ErrorNotice, amber, VM save error | save failed | L3 | save error | now |
| Language and region › top | Screens/LanguageRegion/LanguageRegionContentView.swift:84 | InlineNotice .info, sage, "Saved. Your messages and page use the new settings." | 3 s after a save | REMOVE | autosave confirmation; toast at most | now |
| Locked screen | Screens/Locked/LockedView.swift:178 | InlineNotice .warning (keyMissing) amber "No key on this iPhone" / "It usually comes from iCloud Keychain within a few minutes."; .info "We could not unlock" / "Try again, or use your passcode." | unlock failed | L3 (keyMissing) / L1 (notRecognized) | blocks access vs retry hint | now |
| More › profile card | Screens/More/MoreView.swift:71 → ICloudFullLine | ICloudFullLine amber pill "iCloud is full: new changes stay on this iPhone" + chevron | iCloud full | L2 | action, not urgent | now |
| Team | Screens/Team/TeamView.swift:31 | InlineNotice .info, sage, "Teams are coming later" / "For now, Bello Hub is for one professional." | always | L1 | explanation of the screen (could be ScreenIntro) | now |

### Onboarding and workspace gates

| Where (screen › place) | File:line | Today (component, tint, text en) | Shows when | Level | Why | Area/package |
|---|---|---|---|---|---|---|
| About you step | Screens/Onboarding/Steps/AboutStepView.swift:22 → WelcomeBackNotice.swift:38 | InlineNotice .info, sage, "Your records are back" / "They came from your iCloud. Pick up where you left off." + Open my workspace | returning account, iCloud found | L2 | action (open workspace) | now |
| About you step | Screens/Onboarding/Steps/WelcomeBackNotice.swift:48 | InlineNotice .info, sage, "Welcome back" / "If this iPhone uses your earlier Apple Account, your records return from iCloud on their own. Keep the app open a few minutes." + spinner + restore link | returning, looking in iCloud | L1 | status while waiting | now |
| About you step | Screens/Onboarding/Steps/WelcomeBackNotice.swift:62 | InlineNotice .info, sage, "Welcome back" / "This iPhone has no records yet. Sign in to iCloud ... Or start again below. [Your booking link %@ stays yours.]" + restore link | returning, no iCloud sync | L1 | explanation (long; shorten) | now |
| Ready step | Screens/Onboarding/Steps/ReadyStepView.swift:30 | InlineNotice .warning, amber, "Couldn't save your workspace. Check your iPhone's storage and try again." | finish failed (also shows a toast) | L3 | save error; duplicate of the toast | now |
| Other workspace gate | Screens/OtherWorkspace/OtherWorkspaceView.swift:33 | InlineNotice .info, sage, "Want to keep a copy?" / "Sign in with the Apple Account that created it, then export from Privacy and security." | always on this gate | L1 | explanation | now |
| Other workspace gate | Screens/OtherWorkspace/OtherWorkspaceView.swift:37 | ErrorNotice, amber, VM error | action failed | L3 | action error | now |

### To reach out (follow-ups)

| Where (screen › place) | File:line | Today (component, tint, text en) | Shows when | Level | Why | Area/package |
|---|---|---|---|---|---|---|
| To reach out › after filters | Screens/FollowUps/FollowUpsContentView.swift:82 | ErrorNotice, amber, "Some chats you opened couldn't be read, so a row may be out of date." + Try again | refresh of opened chats failed | L2 | stale rows, retry; nothing blocked | now |

### Ad-hoc warning lines (no notice component)

| Where (screen › place) | File:line | Today (component, tint, text en) | Shows when | Level | Why | Area/package |
|---|---|---|---|---|---|---|
| Credentials › registration field | Screens/Credentials/CredentialsContentView.swift:216 | coral footnote/meta text under field, "This is too long." | registration too long | L1 (field error, keep inline) | validation beside its field; never a box | now |
| Credential editor › year | Screens/Credentials/Sheets/CredentialEditorSheet.swift:100 | coral footnote/meta text under field, "Enter a four-digit year, like 2024." | invalid year | L1 (field error, keep inline) | validation beside its field; never a box | now |
| Credential editor › title | Screens/Credentials/Sheets/CredentialEditorSheet.swift:105 | coral footnote/meta text under field, "This name is too long." | too long | L1 (field error, keep inline) | validation beside its field; never a box | now |
| Break sheet › times | Screens/Availability/Sheets/BreakSheet.swift:63 | coral footnote/meta text under field, "The break must end after it starts." | end <= start | L1 (field error, keep inline) | validation beside its field; never a box | now |
| Day hours sheet | Screens/Availability/Sheets/DayHoursSheet.swift:41 | coral footnote/meta text under field, issueText(issue) (order/overlap of stretches) | invalid stretches | L1 (field error, keep inline) | validation beside its field; never a box | now |
| Day off sheet | Screens/Availability/Sheets/DayOffSheet.swift:50 | coral footnote/meta text under field, "The last day cannot be before the first." | order | L1 (field error, keep inline) | validation beside its field; never a box | now |
| Link address field (Share link, onboarding) | Screens/Shared/BookingLink/LinkAddressField.swift:55-59 | coral footnote/meta text under field, "Someone already has this link." / "This link is not available." / issue text | address taken/invalid | L1 (field error, keep inline) | validation beside its field; never a box | now |
| Phone field (client form, sign-in, WhatsApp) | Screens/Shared/Fields/PhoneNumberField.swift:54 | coral footnote/meta text under field, errorMessage (invalid number) | invalid phone | L1 (field error, keep inline) | validation beside its field; never a box | now |
| New appointment › duration | Screens/Calendar/NewAppointment/NewAppointmentServiceCard.swift:70 | coral footnote/meta text under field, "An appointment cannot take more than 12 hours." | duration > 12 h | L1 (field error, keep inline) | validation beside its field; never a box | now |
| Workplace › address | Screens/BookingSettings/Workplace/WorkplaceView.swift:89 | coral footnote/meta text under field, "Too long: street up to 120 characters, city 80, note 300." | too long | L1 (field error, keep inline) | validation beside its field; never a box | now |
| Sign in › phone | Screens/SignIn/SignInView.swift:143 | coral footnote/meta text under field, phone problem text | invalid phone | L1 (field error, keep inline) | validation beside its field; never a box | now |
| Service editor › name/price | Screens/Services/Sheets/ServiceBasicsSection.swift:49, :54 | coral footnote/meta text under field, nameError / "services.editor.priceInvalid" | invalid | L1 (field error, keep inline) | validation beside its field; never a box | now |
| Add-on editor › name/price | Screens/Services/AddOns/Sheets/AddOnEditorSheet.swift:106, :111 | coral footnote/meta text under field, nameError / price invalid | invalid | L1 (field error, keep inline) | validation beside its field; never a box | now |
| Product editor › name | Screens/Products/Sheets/ProductEditorSheet.swift:96 | coral footnote/meta text under field, nameError | invalid | L1 (field error, keep inline) | validation beside its field; never a box | now |
| Block time › hours | Screens/Calendar/BlockTime/BlockTimeContent.swift:169 | coral footnote/meta text under field, "The end must be after the start." | end <= start | L1 (field error, keep inline) | validation beside its field; never a box | now |
| Readiness checklist › link row | Screens/Shared/Readiness/ReadinessChecklist.swift:110 | coral footnote/meta text under field, coral "Someone already has this link. Choose another." / rose "Choose your link" | link taken / missing | L1 (field error, keep inline) | validation beside its field; never a box | now |
| Apple sign-in section (Sign in, Account) | Screens/Shared/AppleSignIn/AppleSignInSection.swift:21 | coral footnote, Apple sign-in error text | sign-in failed | L3 | save/send error shown as bare coral line; make it the L3 card like ErrorNotice | now |
| Delete account › Apple button | Screens/Account/Sheets/DeleteAccountSheet.swift:164 | coral footnote, appleErrorMessage | Apple reauth failed | L3 | save/send error shown as bare coral line; make it the L3 card like ErrorNotice | now |
| Sign in › auth error | Screens/SignIn/SignInView.swift:277 | coral footnote, auth error text | code/send failed | L3 | save/send error shown as bare coral line; make it the L3 card like ErrorNotice | now |
| Client message › reset error | Screens/Shared/ClientMessage/ClientMessageContentView.swift:167 | coral meta, resetErrorMessage | reset failed | L3 | save/send error shown as bare coral line; make it the L3 card like ErrorNotice | now |
| Plan › legal links | Screens/Plan/PlanLegalSection.swift:45 | coral footnote centered, legal open error | legal page failed | L3 | save/send error shown as bare coral line; make it the L3 card like ErrorNotice | now |
| Calendar day › visit block badge | Screens/Calendar/Day/VisitBlock.swift:74 | amber exclamationmark.circle.fill badge on a visit | visit needs her (to close, etc.) | L1 | badge; fine | now |
| Day off sheet | Screens/Availability/Sheets/DayOffSheet.swift:53 | FooterNote info.circle, ink3 icon + ink2 footnote, "Visits already booked stay. Clients can't book new ones." | always in that state | L1 | explanation footnote (already L1 look) | now |
| Language and region › app language | Screens/LanguageRegion/Cards/AppLanguageSection.swift:26 | FooterNote info.circle, ink3 icon + ink2 footnote, "Some iOS texts change after you reopen the app." | always in that state | L1 | explanation footnote (already L1 look) | now |
| New appointment › guests | Screens/Calendar/NewAppointment/NewAppointmentGuestsSection.swift:24 | FooterNote info.circle, ink3 icon + ink2 footnote, "Each guest is booked back to back, with the same service." | always in that state | L1 | explanation footnote (already L1 look) | now |
| Add-ons › footer | Screens/Services/AddOns/AddOnsContentView.swift:80 | FooterNote info.circle, ink3 icon + ink2 footnote, "Clients see the prices; nothing is charged in the app." | always in that state | L1 | explanation footnote (already L1 look) | now |
| To reach out › footer | Screens/FollowUps/FollowUpsContentView.swift:100 | FooterNote info.circle, ink3 icon + ink2 footnote, "Based on your own visits and services. Nothing is sent until you tap send in WhatsApp." | always in that state | L1 | explanation footnote (already L1 look) | now |
| Waitlist › that day | Screens/Inbox/Waitlist/WaitlistContentView.swift:97 | FooterNote info.circle, ink3 icon + ink2 footnote, "The first person to accept gets the time. The others are told it is taken." | always in that state | L1 | explanation footnote (already L1 look) | now |

## App, client areas: classification for the package that rebuilds the screen

NOTICE-1 does not edit these files tonight. Each package applies its rows with the same level views and the same
rules, and marks them done here.

### RECORD-1 (24 rows)

#### Shared components (used by several screens)

| Where (screen › place) | File:line | Today (component, tint, text en) | Shows when | Level | Why | Area/package |
|---|---|---|---|---|---|---|
| Online booking status note (Client edit, No-show history) | Screens/Shared/OnlineBooking/OnlineBookingStatusNote.swift:22/24 | Plain line, ink2 footnote + clock/info icon: "Not on your booking page yet. It goes out as soon as you are online." / "Without a phone number, this applies in the app only." | waiting / no phone | L1 | already an L1-style line | rebuild / RECORD-1, APPT-1 |
| Online booking status note (Client edit, No-show history) | Screens/Shared/OnlineBooking/OnlineBookingStatusNote.swift:27 | ErrorNotice, amber, "Your booking page did not take this change. Try again." + Try again | send failed | L2 | retry; saved in app | rebuild / RECORD-1, APPT-1 |

#### Clients (list, form, import)

| Where (screen › place) | File:line | Today (component, tint, text en) | Shows when | Level | Why | Area/package |
|---|---|---|---|---|---|---|
| Clients list › top of list | Screens/Clients/ClientsView.swift:144 | InlineNotice .warning, amber, "Couldn't refresh. Showing what was already loaded." | refresh or details read failed with data shown | L1 | stale data, nothing blocked | rebuild / RECORD-1 |
| Client edit › online booking section | Screens/Clients/Form/ClientEditBookingSection.swift:43 → Shared/OnlineBooking/OnlineBookingStatusNote | OnlineBookingStatusNote (see Shared row) | stop/allow online booking not yet on page | (see Shared) |  | rebuild / RECORD-1 |
| Client form › phone field | Screens/Clients/Form/ClientFormFields.swift:87 | InlineNotice .warning, amber, "This number is already saved" / "It's on another profile, so nothing was saved." + Open existing profile | duplicate phone | L3 | blocks the save | rebuild / RECORD-1 |

#### Client record (history, photos, export, incidents, visit detail)

| Where (screen › place) | File:line | Today (component, tint, text en) | Shows when | Level | Why | Area/package |
|---|---|---|---|---|---|---|
| Export record › top | Screens/Records/Export/ExportRecordContentView.swift:78 | ErrorNotice, amber, VM export error + Dismiss | export failed | L3 | action error | rebuild / RECORD-1 |
| Photo detail sheet | Screens/Records/History/PhotoDetailSheet.swift:60 | ErrorNotice, amber, VM action error + Dismiss | photo action failed | L3 | save error | rebuild / RECORD-1 |
| Photo detail sheet › visibility | Screens/Records/History/PhotoDetailSheet.swift:93 | InlineNotice .info, sage, "Sharing needs the client's signed photo consent. Until then photos stay private." | no photo consent | L1 | explains disabled option | rebuild / RECORD-1 |
| Record correction sheet | Screens/Records/History/RecordCorrectionSheet.swift:45 | ErrorNotice, amber, VM save error + Dismiss | save failed | L3 | save error | rebuild / RECORD-1 |
| Record history › top | Screens/Records/History/RecordHistoryContentView.swift:76 | InlineNotice .info, sage, "Locked" / "Originals can't be edited. Changes are added below as dated corrections." | any locked item | L1 | explanation; lock icon on each row already says it | rebuild / RECORD-1 |
| Record history › top | Screens/Records/History/RecordHistoryContentView.swift:82 | ErrorNotice, amber, VM action error + Dismiss | action failed | L3 | save error | rebuild / RECORD-1 |
| Organize photos › top | Screens/Records/Organize/OrganizePhotosContentView.swift:50 | ErrorNotice, amber, VM error + "Dismiss" (action actually reloads) | load/save failed | L3 | action error; label says Dismiss but it reloads | rebuild / RECORD-1 |
| Photo viewer › details | Screens/Records/PhotoViewer/PhotoViewerContentView.swift:123 | ErrorNotice, amber, VM error + Dismiss | photo action failed | L3 | save error | rebuild / RECORD-1 |
| Photo viewer › visibility | Screens/Records/PhotoViewer/PhotoViewerContentView.swift:141 | InlineNotice .info, sage, "Sharing needs the client's signed photo consent. Until then photos stay private." | no photo consent | L1 | explains disabled option (FooterNote sibling already used for the other case) | rebuild / RECORD-1 |

#### Ad-hoc warning lines (no notice component)

| Where (screen › place) | File:line | Today (component, tint, text en) | Shows when | Level | Why | Area/package |
|---|---|---|---|---|---|---|
| Record correction sheet | Screens/Records/History/RecordCorrectionSheet.swift:110 | coral footnote/meta text under field, "The text is the same as now. Change it first." / "Write the reason. It is kept in the log." | draft problem | L1 (field error, keep inline) | validation beside its field; never a box | rebuild / RECORD-1 |
| Client knowledge › add | Screens/Clients/Knowledge/ClientKnowledgeView.swift:203 | coral footnote/meta text under field, "Already on the list." | duplicate item | L1 (field error, keep inline) | validation beside its field; never a box | rebuild / RECORD-1 |
| Birthday field | Screens/Clients/Form/BirthdayField.swift:51 | coral footnote/meta text under field, problem text (invalid date) | invalid | L1 (field error, keep inline) | validation beside its field; never a box | rebuild / RECORD-1 |
| Client profile › Important to know | Screens/Clients/Profile/ImportantNoteCard.swift:20 | roseWash card, roseDeepText, exclamationmark.triangle "Important to know" + "Allergies: %@" / "Sensitive: %@" + note | client has allergies/sensitivities/important note | L3 | allergies (safety) | rebuild / RECORD-1 |
| Client record › visit timeline | Screens/Shared/ClientRecord/VisitTimelineCard.swift:58 | coral footnoteStrong label, alert icon "%lld reactions logged" | visit has incidents | L1 | fact on a row (keep, it is a badge) | rebuild / RECORD-1 |
| Record history card | Screens/Records/Components/RecordHistoryCard.swift:56 | amber "Locks in %@" | record not yet locked | L1 | status | rebuild / RECORD-1 |
| Export record › ready | Screens/Records/Export/ExportRecordContentView.swift:235 | FooterNote info.circle, ink3 icon + ink2 footnote, "Deleted from this iPhone once you share it or leave." | always in that state | L1 | explanation footnote (already L1 look) | rebuild / RECORD-1 |
| Client merge › conflicts footer | Screens/Clients/Form/ClientMergeConflictsView.swift:57 | section footer, ink2 footnote, meta ink2 "Visits, records, photos and notes from both are combined. This can't be undone." | in that state | L3 | irreversible merge; a footer is too quiet | rebuild / RECORD-1 |
| Client edit › stop online booking | Screens/Clients/Form/ClientEditBookingSection.swift:38 | section footer, ink2 footnote, "Your booking page asks them to message you. Booked appointments stay." | in that state | L1 | explanation footer | rebuild / RECORD-1 |
| New client / Import sources › registration limit | Screens/Shared/Registration/RegistrationLimitNote.swift (used in Clients/Form/NewClientView.swift:62, Clients/Import/Steps/ImportSourcesView.swift:63) | section footer, ink2 footnote, ink2 footnote "Your first 10 client registrations are free. Deleted clients still count toward this limit." + ink footnoteStrong "%1$lld of %2$lld free registrations used" | in that state | L1 | explanation footer | rebuild / RECORD-1, MORE-1 |

### VISIT-1 (25 rows)

#### Client record (history, photos, export, incidents, visit detail)

| Where (screen › place) | File:line | Today (component, tint, text en) | Shows when | Level | Why | Area/package |
|---|---|---|---|---|---|---|
| New incident › top | Screens/Records/Incident/IncidentContentView.swift:69 | ErrorNotice, amber, VM save error + Dismiss | save failed | L3 | save error | rebuild / VISIT-1 |
| Incident detail › top | Screens/Records/Incident/IncidentDetailContentView.swift:97 | ErrorNotice, amber, VM save error + Dismiss | save failed | L3 | save error | rebuild / VISIT-1 |
| Visit detail › under header | Screens/Records/Visit/VisitDetailContentView.swift:110 | ErrorNotice, amber, VM action error + Dismiss | action failed | L3 | save error | rebuild / VISIT-1 |
| Visit detail › draft | Screens/Records/Visit/VisitDetailContentView.swift:138 | InlineNotice .info, sage, "This record is a draft" / "Saved. Finalize it when you're done; the 24-hour lock starts then." + primary Continue record | visit is a draft | L2 | action (continue), not urgent; header state chip already says draft | rebuild / VISIT-1 |

#### Treatment / register visit flow

| Where (screen › place) | File:line | Today (component, tint, text en) | Shows when | Level | Why | Area/package |
|---|---|---|---|---|---|---|
| Treatment › failure (shared) | Screens/Treatment/Components/TreatmentFailureNotice.swift:18 | ErrorNotice, amber: "We could not save this record. Nothing was lost: try again." / "That picture could not be used. Try another one." / "The draft could not be deleted. It is still saved." / "Your words could not be organized. They are kept as notes you can edit." / "We could not save “%@” for next time. It is still in this visit." | viewModel.failure | L3 (.save); L1 (.photo/.delete/.organize/.reuse: nothing lost) | only save failure risks data | rebuild / VISIT-1 |
| Treatment › open failed | Screens/Treatment/Components/TreatmentFlowStateView.swift:38 | ErrorNotice, amber, "We could not open this record. Try again." + Try again | load failed (whole flow) | L3 | cannot load | rebuild / VISIT-1 |
| Camera step | Screens/Treatment/Steps/CameraStepView.swift:194 | TreatmentFailureNotice (.photo) | photo failed | L1 | nothing lost; try another | rebuild / VISIT-1 |
| Listening step | Screens/Treatment/Steps/ListeningStepView.swift:35 | InlineNotice .info, sage, "That is a lot of detail. Tap “Done talking” when you are ready." | long dictation | L1 | hint | rebuild / VISIT-1 |
| Organizing step | Screens/Treatment/Steps/OrganizingStepView.swift:32 | TreatmentFailureNotice (.organize) | organize failed | L1 | nothing lost; notes kept | rebuild / VISIT-1 |
| Review step | Screens/Treatment/Steps/ReviewStepView.swift:25 | InlineNotice .info, sage, "Some things I heard did not fit your fields, so I left them out." | rejected proposals > 0 | L1 | explanation | rebuild / VISIT-1 |
| Review step | Screens/Treatment/Steps/ReviewStepView.swift:45 | InlineNotice .warning, amber, "You dropped everything. You can fill in the record yourself or go back." | all proposals dropped | L1 | informs; amber overstates | rebuild / VISIT-1 |
| Review step | Screens/Treatment/Steps/ReviewStepView.swift:49 | TreatmentFailureNotice (.save) + Try again | save failed | L3 | save error | rebuild / VISIT-1 |
| Saved step | Screens/Treatment/Steps/SavedStepView.swift:42 | InlineNotice .info, sage, "Appointment marked completed." | booking completed from here | REMOVE | confirmation of the button she just tapped (card disappears); toast | rebuild / VISIT-1 |
| Visit form step | Screens/Treatment/Steps/VisitFormStepView.swift:86 | InlineNotice .info, sage, "This record is locked" / "You can still add photos. To change what it says, add a correction from the visit's details." + Open visit details | record locked | L2 | action, not urgent | rebuild / VISIT-1 |
| Visit form step | Screens/Treatment/Steps/VisitFormStepView.swift:97 | InlineNotice .info, sage, "I did not hear anything" / "You can try again or write it yourself." | dictation empty | L1 | hint | rebuild / VISIT-1 |
| Visit form step | Screens/Treatment/Steps/VisitFormStepView.swift:108 | TreatmentFailureNotice (.save + Try again / others + Dismiss) | failure | REMOVE for .save (autosave line already says "Not saved yet. What you wrote is still here." + Try again); L1 others | duplicate of VisitAutosaveStatus | rebuild / VISIT-1 |

#### Ad-hoc warning lines (no notice component)

| Where (screen › place) | File:line | Today (component, tint, text en) | Shows when | Level | Why | Area/package |
|---|---|---|---|---|---|---|
| Visit form › empty | Screens/Treatment/Steps/VisitFormStepView.swift:65 | coral footnote/meta text under field, "Write or choose something before saving." | nothing to save | L1 (field error, keep inline) | validation beside its field; never a box | rebuild / VISIT-1 |
| Visit form › required field | Screens/Treatment/Steps/VisitFormStepView.swift:242 | coral footnote/meta text under field, "Fill this in to finalize. Your draft is saved." (else ink2 "Needed to finalize") | required missing on finalize | L1 (field error, keep inline) | validation beside its field; never a box | rebuild / VISIT-1 |
| Visit day sheet | Screens/Records/Visit/VisitDaySheet.swift:79 | coral footnote/meta text under field, problem text (date issue) | invalid date | L1 (field error, keep inline) | validation beside its field; never a box | rebuild / VISIT-1 |
| Saved step › complete booking | Screens/Treatment/Steps/SavedStepView.swift:79 | coral footnote "We could not save that change. Try again." | mark completed failed | L3 | save/send error shown as bare coral line; make it the L3 card like ErrorNotice | rebuild / VISIT-1 |
| Visit form › autosave line | Screens/Treatment/Form/VisitAutosaveStatus.swift:32 | coral footnote, exclamationmark.triangle "Not saved yet. What you wrote is still here." + link Try again (else ink2 status line) | autosave failed | L2 | already an action line; keep (and drop the duplicate ErrorNotice) | rebuild / VISIT-1 |
| Visit detail header | Screens/Records/Visit/VisitDetailHeader.swift:71 | amber meta "Finalized · editable for %@" | finalized, before lock | L1 | status; amber overstates | rebuild / VISIT-1 |
| Review card status | Screens/Treatment/Rows/ReviewCard.swift:95 | amber footnoteStrong "To review" | proposal pending | L1 | chip | rebuild / VISIT-1 |
| Camera step › consent | Screens/Treatment/Steps/CameraStepView.swift:191 | ink2 meta "No photo consent signed yet, so it can't be shared or used in a portfolio." | no consent | L1 | already L1; same fact as Photo detail/viewer InlineNotice (make those match this) | rebuild / VISIT-1 |
| Reuse visit sheet | Screens/Records/Visit/ReuseVisitSheet.swift:44 | FooterNote info.circle, ink3 icon + ink2 footnote, "Photos, result, reaction, visit day and signed documents are never copied." | always in that state | L1 | explanation footnote (already L1 look) | rebuild / VISIT-1 |

### MORE-1 (27 rows)

#### Clients (list, form, import)

| Where (screen › place) | File:line | Today (component, tint, text en) | Shows when | Level | Why | Area/package |
|---|---|---|---|---|---|---|
| Import › plan summary outcome | Screens/Clients/Import/Cards/ImportPlanSummary.swift:117 (nothingNew) | InlineNotice .warning, amber, "Everyone you chose is already in your list." | all chosen already saved | L1 | informs; import button disabled | rebuild / MORE-1 |
| Import › plan summary outcome | ImportPlanSummary.swift:117 (allFree) | InlineNotice .info, sage, "Everyone new is registered now. Free registrations left afterwards: %lld." | fits in free quota | L1 | explanation | rebuild / MORE-1 |
| Import › plan summary outcome | ImportPlanSummary.swift:117 (partlyFree) | InlineNotice .warning, amber, "Those waiting for a plan aren't saved, and nothing is charged. Import them again once you have one." | quota partly covers | L2 | action: get a plan | rebuild / MORE-1 |
| Import › plan summary outcome | ImportPlanSummary.swift:117 (needsPlan) | InlineNotice .warning, amber, "Your %lld free registrations are used. Nobody new is saved without a plan, and nothing is charged unless you subscribe." | quota used | L3 | blocks the import without a plan | rebuild / MORE-1 |
| Import › plan summary outcome | ImportPlanSummary.swift:117 (unlimited) | InlineNotice .info, sage, "Your plan has no limit: everyone new is registered." | plan active | REMOVE | obvious; nothing to decide | rebuild / MORE-1 |
| Import › choose › action bar | Screens/Clients/Import/Steps/ImportChooseView.swift:131 | InlineNotice .warning, amber, ImportProblem title/message (e.g. "Could not save the import" / "Check your iPhone's storage and try again. Anyone already saved stays in your list.") | import problem | L3 | save error | rebuild / MORE-1 |
| Import › mapping | Screens/Clients/Import/Steps/ImportMappingView.swift:93 | InlineNotice .info, sage, "Choose the column that has the names." | no name column mapped | L1 | instruction; Next is disabled | rebuild / MORE-1 |
| Import › result (blocked) | Screens/Clients/Import/Steps/ImportResultView.swift:149 | InlineNotice .warning, amber, ImportProblem title/message | import problem on rest import | L3 | save error | rebuild / MORE-1 |
| Import › sources | Screens/Clients/Import/Steps/ImportSourcesView.swift:75 | InlineNotice .warning, amber, "Could not read that file" / "Check that it is a CSV file under 20 MB..." / "That file has no rows" / "Contacts are turned off" (+ Open Settings) / "Import is not available" | source problem | L3 (file/unavailable) / L2 (contactsRestricted, has Open Settings) | blocks this source | rebuild / MORE-1 |

#### More › Clients settings (record template, tags, personalization)

| Where (screen › place) | File:line | Today (component, tint, text en) | Shows when | Level | Why | Area/package |
|---|---|---|---|---|---|---|
| Record template › list | Screens/RecordTemplate/RecordTemplateContentView.swift:90 | ErrorNotice, amber, VM error + Dismiss | save failed | L3 | save error | rebuild / MORE-1 |
| Record template › list | Screens/RecordTemplate/RecordTemplateContentView.swift:98 | ErrorNotice, amber, VM services error + Try again | services read failed | L2 | partial; retry | rebuild / MORE-1 |
| Field editor sheet | Screens/RecordTemplate/Sheets/FieldEditorSheet.swift:38 | ErrorNotice, amber, VM error | save failed | L3 | save error | rebuild / MORE-1 |
| Field editor sheet | Screens/RecordTemplate/Sheets/FieldEditorSheet.swift:40 | InlineNotice .warning, amber, "This field was deleted on another device." | field gone | L3 | blocks the save | rebuild / MORE-1 |
| Tag editor sheet | Screens/Tags/Sheets/TagEditorSheet.swift:45 | ErrorNotice, amber, VM save error | save failed | L3 | save error | rebuild / MORE-1 |
| Tags › list | Screens/Tags/TagsContentView.swift:56 | ErrorNotice, amber, VM load error + Try again | load failed | L3 | cannot load | rebuild / MORE-1 |
| Tags › list | Screens/Tags/TagsContentView.swift:64 | ErrorNotice, amber, VM save error + Dismiss | save failed | L3 | save error | rebuild / MORE-1 |

#### Saved answers (quick replies)

| Where (screen › place) | File:line | Today (component, tint, text en) | Shows when | Level | Why | Area/package |
|---|---|---|---|---|---|---|
| Quick replies › list top | Screens/QuickReplies/QuickRepliesContentView.swift:33 | ErrorNotice, amber, VM load error + Try again | load failed | L3 | cannot load | rebuild / MORE-1 |
| Quick replies › list top | Screens/QuickReplies/QuickRepliesContentView.swift:39 | ErrorNotice, amber, VM save error + Dismiss | save failed | L3 | save error | rebuild / MORE-1 |
| Quick reply editor sheet | Screens/QuickReplies/Sheets/QuickReplyEditorSheet.swift:44 | ErrorNotice, amber, VM save error | save failed | L3 | save error | rebuild / MORE-1 |

#### Ad-hoc warning lines (no notice component)

| Where (screen › place) | File:line | Today (component, tint, text en) | Shows when | Level | Why | Area/package |
|---|---|---|---|---|---|---|
| Field editor › options | Screens/RecordTemplate/Sheets/FieldEditorSheet.swift:126 | coral footnote/meta text under field, optionsError (e.g. need two options); else ink2 hint "One option per line. Add at least two." | options invalid | L1 (field error, keep inline) | validation beside its field; never a box | rebuild / MORE-1 |
| Quick reply editor › text | Screens/QuickReplies/Sheets/QuickReplyEditorSheet.swift:89 | coral footnote/meta text under field, issueText (empty / too long) | invalid | L1 (field error, keep inline) | validation beside its field; never a box | rebuild / MORE-1 |
| Quick reply editor › unknown words | Screens/QuickReplies/Sheets/QuickReplyEditorSheet.swift:116 | amber footnote "Not filled in: %@. They are sent as written." | unknown {placeholders} | L1 | informs | rebuild / MORE-1 |
| Quick replies › footer | Screens/QuickReplies/QuickRepliesContentView.swift:73 | FooterNote info.circle, ink3 icon + ink2 footnote, "Words like {name} are filled in for each client." | always in that state | L1 | explanation footnote (already L1 look) | rebuild / MORE-1 |
| Record template › footer | Screens/RecordTemplate/RecordTemplateContentView.swift:191-192 | section footer, ink2 footnote, "Shown when you register a visit." + "Switching a field off keeps what you already saved." | in that state | L1 | explanation footer | rebuild / MORE-1 |
| Record template › custom fields footer | Screens/RecordTemplate/RecordTemplateContentView.swift:238 | section footer, ink2 footnote, "You reached the limit of fields of your own for this profession." | in that state | L1 | explanation footer | rebuild / MORE-1 |
| Record template › required footer | Screens/RecordTemplate/RecordTemplateContentView.swift:307 | section footer, ink2 footnote, "Drafts still save without them." | in that state | L1 | explanation footer | rebuild / MORE-1 |
| Import choose › skipped footer | Screens/Clients/Import/Steps/ImportChooseView.swift:115 | section footer, ink2 footnote, "Fix these in your file or contacts and import again." | in that state | L1 | explanation footer | rebuild / MORE-1 |

### APPT-1 (30 rows)

#### Appointment detail and actions

| Where (screen › place) | File:line | Today (component, tint, text en) | Shows when | Level | Why | Area/package |
|---|---|---|---|---|---|---|
| Appointment › header | Screens/Appointments/AppointmentContentView.swift:94 → Components/MoveRefusedNotice.swift:44 | InlineNotice .warning, amber, "The new time was not saved" + message + buttons Choose another time / Message / Keep | client move refused by server | L3 | her change failed; client may be confused | rebuild / APPT-1 |
| Appointment › manual booking | Screens/Appointments/AppointmentContentView.swift:206 | InlineNotice .warning, amber, "Time taken online" / "Saved on your iPhone, but this time is taken on your booking page. Reschedule below and confirm with the client." | manual booking conflicts with online | L3 | double booking risk | rebuild / APPT-1 |
| Appointment › manual booking | Screens/Appointments/AppointmentContentView.swift:212 | InlineNotice .warning, amber, "Not on your booking page" / "Saved on your iPhone only, so the client has no online link for it yet. Try again." + button Try again | manual booking publish failed | L2 | retry, saved locally (not blocking) | rebuild / APPT-1 |
| Appointment › allergies | Screens/Appointments/AppointmentContentView.swift:226 | InlineNotice .safety, coral, "Allergy: %@" | client has allergies | L3 | safety | rebuild / APPT-1 |
| Before you start › top | Screens/Appointments/BeforeYouStart/BeforeYouStartContentView.swift:79 | ErrorNotice, amber, VM action error + Dismiss | an action failed | L3 | save error | rebuild / APPT-1 |
| Before you start › photo reminder | Screens/Appointments/BeforeYouStart/BeforeYouStartContentView.swift:171 | InlineNotice .info, sage, "Take the before and after photos. You set this reminder for %@." | service has photo reminder on | L1 | reminder she set, no button | rebuild / APPT-1 |
| Cancel appointment › top | Screens/Appointments/Cancel/CancelAppointmentContentView.swift:74 | ErrorNotice, amber, VM action error + Dismiss | cancel failed | L3 | save error | rebuild / APPT-1 |
| Cancel appointment › body | Screens/Appointments/Cancel/CancelAppointmentContentView.swift:85 | InlineNotice .info, sage, "This appointment can no longer be canceled." | !canCancel (whole screen) | L1 | explains a closed screen; could be the empty state | rebuild / APPT-1 |
| Cancel appointment › policy notice | Screens/Appointments/Cancel/CancelAppointmentContentView.swift:123 | InlineNotice .info, sage, "Canceled by you, so it does not count against %@." | she cancels | L1 | explanation | rebuild / APPT-1 |
| Cancel appointment › policy notice | Screens/Appointments/Cancel/CancelAppointmentContentView.swift:130 | InlineNotice .info, sage, "%1$@ is canceling in time (free up to %2$@ before). Nothing is noted." | client cancels in time | L1 | explanation | rebuild / APPT-1 |
| Cancel appointment › policy notice | Screens/Appointments/Cancel/CancelAppointmentContentView.swift:136 | InlineNotice .warning, amber, late-cancel text (lateText: window, counts, name) | client cancels late | L1 | informs a consequence; no action, not blocking | rebuild / APPT-1 |
| Edit appointment › service section | Screens/Appointments/Edit/EditAppointmentContent.swift:128 | InlineNotice .warning, amber, "With this service, the visit runs into another one. Change the time first, or keep the current service." | overlap with new service | L3 | blocks the save | rebuild / APPT-1 |
| No-show history › top | Screens/Appointments/NoShow/NoShowHistoryContentView.swift:57 | ErrorNotice, amber, VM action error + Dismiss | reset/action failed | L3 | save error | rebuild / APPT-1 |
| No-show history › after count card | Screens/Appointments/NoShow/NoShowHistoryContentView.swift:67 | InlineNotice .info, sage, "Online booking is open again. Count: 0." | just reset | L1 | confirmation | rebuild / APPT-1 |
| No-show history › online booking | Screens/Appointments/NoShow/NoShowHistoryContentView.swift:71 → Shared/OnlineBooking/OnlineBookingStatusNote | OnlineBookingStatusNote (see Shared row) | client online booking state not .open | (see Shared) |  | rebuild / APPT-1 |
| Mark no-show › top | Screens/Appointments/NoShow/NoShowMarkContentView.swift:76 | ErrorNotice, amber, VM action error + Dismiss | mark failed | L3 | save error | rebuild / APPT-1 |
| Mark no-show › body | Screens/Appointments/NoShow/NoShowMarkContentView.swift:91 | InlineNotice .info, sage, "A visit can be marked as a no-show only once its time has started." (or other unavailableTitle) | !canMark | L1 | explains closed screen | rebuild / APPT-1 |
| Running late › after delay | Screens/Appointments/RunningLate/RunningLateContentView.swift:68 | InlineNotice .warning, amber, "That is a long wait. Offer to reschedule if someone cannot stay." | long delay chosen | L1 | advice, nothing blocked | rebuild / APPT-1 |
| Session plan › top | Screens/Appointments/SessionPlan/SessionPlanContentView.swift:78 | ErrorNotice, amber, VM save error + Dismiss | save failed | L3 | save error | rebuild / APPT-1 |
| Session plan › status | Screens/Appointments/SessionPlan/SessionPlanContentView.swift:106 | InlineNotice .info, sage, ended title / "It's not in To reach out or offered when you book or record a visit. Its visits stay as they are." + button Resume plan | plan finished/stopped | L2 | state + action | rebuild / APPT-1 |
| Session plan › status | Screens/Appointments/SessionPlan/SessionPlanContentView.swift:115 | InlineNotice .info, sage, "Every session is done" / "If it goes on, add sessions." + Mark as finished | all sessions done | L2 | action, not urgent | rebuild / APPT-1 |

#### Ad-hoc warning lines (no notice component)

| Where (screen › place) | File:line | Today (component, tint, text en) | Shows when | Level | Why | Area/package |
|---|---|---|---|---|---|---|
| Before you start › Important | Screens/Appointments/BeforeYouStart/BeforeYouStartContentView.swift:141 | coral bodyStrong "Allergy: %@" inside the Important card | allergies | L3 | safety | rebuild / APPT-1 |
| Share fallback card (messages, waitlist, block done, cancel, no-show, late) | Screens/Appointments/Components/ShareFallbackCard.swift:18 | amber title "WhatsApp and Messages are not available" + "You can still send the message another way." + copy text | no share app | L2 | action (copy), not urgent; amber text on surface | rebuild / APPT-1 (used in now screens too) |
| Message client › aftercare | Screens/Appointments/Message/MessageClientContentView.swift:119 | Label info.circle ink2 meta "This service has no aftercare template, so the message has no care tips. Add one in Services." | service lacks aftercare | L1 | already L1 style | rebuild / APPT-1 |
| Message client › check-in later | Screens/Appointments/Message/MessageClientContentView.swift:140 | Label info.circle ink2 "Until the visit ends at %@, the message goes without the check-in link." | before visit end | L1 | already L1 | rebuild / APPT-1 |
| Message client › no link | Screens/Appointments/Message/MessageClientContentView.swift:160 | Label info.circle ink2 "Your booking page isn't online, so this message goes without your link." | page not online | L1 | already L1 | rebuild / APPT-1 |
| Appointment › reminder row | Screens/Appointments/Components/AppointmentReminderRow.swift:40 | amber meta Label clock, delivery state + "No answer from the client yet." | reminder sent, no reply | L1 | status (amber overstates) | rebuild / APPT-1 |
| Appointment / Before you start › pre-visit checks | Screens/Appointments/Components/PreVisitChecksCard.swift:29 | checks card rows tinted sage/amber/ink2 (health form, consent, patch test) | always on appointment | L1 rows (L3 when a safety check fails) | checklist, not a notice | rebuild / APPT-1 |
| No-show count card | Screens/Appointments/Components/NoShowCountCard.swift:25-54 | card text turns coral when limit reached + Change my rule | limit reached | L1 | status card; coral only at limit | rebuild / APPT-1 |
| Edit appointment › service footer | Screens/Appointments/Edit/EditAppointmentContent.swift:133-136 | section footer, ink2 footnote, "Changes here also show on your booking page. If the client left an email, we email them." | in that state | L1 | explanation footer | rebuild / APPT-1 |

### FORMS (8 rows)

#### Health and forms

| Where (screen › place) | File:line | Today (component, tint, text en) | Shows when | Level | Why | Area/package |
|---|---|---|---|---|---|---|
| Client health › history card | Screens/Health/Cards/HealthHistoryCard.swift:19 | InlineNotice .info, sage, "Filled in for someone under 18" / "A parent or guardian answered. Note their consent in the Consents list." | form is for a minor | L3 | safety / consent risk | rebuild / FORMS |
| Client health › error state | Screens/Health/ClientHealthContentView.swift:92 | InlineNotice .warning, amber, "Could not load the health record. Try again." + Try again | load failed (whole screen) | L3 | cannot load | rebuild / FORMS |
| Client health › error after content | Screens/Health/ClientHealthContentView.swift:101 | InlineNotice .warning, amber, "Could not load the health record. Try again." + Try again | later read failed, content kept | L2 | retry, content still shown | rebuild / FORMS |
| Form templates › error | Screens/Health/FormTemplates/FormTemplatesContentView.swift:68 | InlineNotice .warning, amber, "Could not load the forms. Try again." + Try again | load failed | L3 | cannot load | rebuild / FORMS |

#### Ad-hoc warning lines (no notice component)

| Where (screen › place) | File:line | Today (component, tint, text en) | Shows when | Level | Why | Area/package |
|---|---|---|---|---|---|---|
| Form templates › questions | Screens/Health/FormTemplates/FormTemplatesContentView.swift:95 | coral footnote/meta text under field, "Keep at least one question on." | all off | L1 (field error, keep inline) | validation beside its field; never a box | rebuild / FORMS |
| Form templates › save bar | Screens/Health/FormTemplates/FormTemplatesContentView.swift:150 | coral footnote, VM error | save failed | L3 | save/send error shown as bare coral line; make it the L3 card like ErrorNotice | rebuild / FORMS |
| Patch test sheet › save bar | Screens/Health/Sheets/PatchTestSheet.swift:125 | coral footnote, VM error | save failed | L3 | save/send error shown as bare coral line; make it the L3 card like ErrorNotice | rebuild / FORMS |
| Consent record sheet › save bar | Screens/Health/Sheets/ConsentRecordSheet.swift:224 | coral footnote, VM error | save failed | L3 | save/send error shown as bare coral line; make it the L3 card like ErrorNotice | rebuild / FORMS |

## Found on the way (fix where the package owns the file)
- Visit form: a failed save shows twice (`VisitAutosaveStatus` coral line with Try again, and `TreatmentFailureNotice(.save)` with Try again) (`VisitFormStepView.swift:81-108`).
- Onboarding Ready step shows the same save error as an amber InlineNotice and as a toast (`OnboardingViewModel.swift:320-325`).
- `OrganizePhotosContentView.swift:50`: the ErrorNotice button says "Dismiss" but its action reloads (`viewModel.loadAsync()`).
- Booking request "no-show limit" uses `.safety` coral for her own booking rule; coral is meant for allergies/reactions.
- Several `.warning` amber notices only inform (late cancel, late reschedule request, "nothing kept", "long wait", "Everyone you chose is already in your list.", booking confirmation "goes to your page when online").
- `InlineNotice(.warning, title: LocalizedStringKey(message))` in `ProfessionEditView.swift:32` and `ReadyStepView.swift:30` turns an already localized runtime String back into a key (it works only because no key matches; `ErrorNotice` is the component for that).
- Account and Language and region show a 3-second "Saved." InlineNotice for autosave; other settings screens say nothing.
- Booking page readiness: the amber "Add the required items to go online" repeats the section title "Before going online" right above it.
- "Changes apply only to new bookings." is a sage box at the top of Cancel policy and No-show policy, while each screen also has a lock FooterNote at the bottom.
- The photo consent fact has three looks: InlineNotice .info (Photo detail, Photo viewer), ink2 line (Camera step), FooterNote (share hint).
- Scheduling warnings stack one box per warning with no cap.
- Client merge "This can't be undone." is only an ink2 section footer (irreversible, but quieter than Account deletion's amber card).
- Save/send errors use two looks: `ErrorNotice` amber box (most) and a bare coral footnote (≈9 sites listed in the ad-hoc table).

## Owner

Nothing here waits for the owner. Choices taken under D125 that he may want to see on the device: the time-zone card on
Home becomes the Calendar's one-line row with its menu; the "Add the required items to go online" notice goes (the
section title says it); the no-show-limit reason on a booking request turns from coral to amber (coral stays for
safety); the offline and "changes waiting" pills become lines.
