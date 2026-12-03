# Client record (D161): where every element went

Left: the record before D161. Right: where it is now. Nothing was dropped without a line here.

## Top of the screen

| Before | Now |
|---|---|
| Hero card with the mist | Cover: photo to the top edge, or the mist with her initials (`ClientCover`) |
| Avatar and its photo menu (view, crop, library, camera, remove) | The same menu on the cover photo or the initials (`clientProfile.photoMenu`) |
| Name | Cover, and the bar once she scrolls |
| "Client since" | About › Details (the line of the cover is the one of C3) |
| "Visits: 12" | Habits, folded row and first row (C10: the registered visits too) |
| Today or next visit, last visit | The line under the name (`ClientCoverLine`) |
| Card before a visit: last written record under an unwritten visit | Its line in History |
| Card before a visit: "See N more in About" | The red line opens About, where all of it is |
| Suggested return | Its own line under that one |
| Chips: tags, cancels often, no-shows, booking paused, archived | Under the line, same destinations |
| Form link chip | History line, and Documents › Waiting for an answer |
| Next step button (book, register, message) | The orange one of the four round actions |
| Message | Round action; with a booking ahead it opens the message about it |
| Message without a phone (CLI-21) | ⋯ menu |
| Call, and the call failed alert | Round action, same alert |
| Edit button | ⋯ menu, and Edit in About › Details |
| Register visit | Round action, and the bar once she scrolls |
| Card before a visit: allergies and sensitivities | Red line under the actions, opens About |
| Card before a visit: the rest to remember | About (first rows). The card stays on Home, the appointment and the visit form |
| Card before a visit: last time (opens the visit, or the form when nothing is written) | The cover line with the same tap, when it says the last time; with a visit booked the line says that one, and the last time is the first visit of History |
| "To see" line | Amber line under the actions, same destinations |
| ⋯ menu: edit, new appointment, new plan, send form, send booking link, reaction, export | Same items |
| Tabs | Same, pinned under the bar |

## History

| Before | Now |
|---|---|
| Four kind chips | One Filter menu (`clientRecord.timeline.filters`) |
| Rows with the icon column in cards | Timeline: date, colored dot, title, one detail line; month headers |
| Visit, draft, pending record with Fill in, cancelled, no-show, reaction, check-in, answer, health form, link, change of About | Same rows, destinations, chips, rotor and identifiers |
| Visit with no day | Hollow dot, "Written that day, no visit date"; a line with no date at all sits under "No date" |
| "To see" and "Before" headings | Same |
| Photos with no visit card | Same card |
| Next booking (was in About) | First line of History (`clientProfile.next`) |
| Book from About; "Nothing booked" | Round Book; nothing is said when nothing is booked |

## Photos

| Before | Now |
|---|---|
| Kind chips | One Filter menu (`clientRecord.photos.filters`) |
| Compare bar; "First and last photo" card with its own Compare | Latest before and after on top, one Compare, orange Create post. "Choose other photos" is inside Compare |
| Compare opened by picking two | Opens with the first and the last; picking two is one tap away |
| One photo notice | Same, under the photo |
| Visit cards with the pair, the rest and Create post | Title, the visit's photos, Create post as a link |
| Sessions card with Create progress post | Title with the count, the photos, the link; no card |
| Photos with no visit | Grid with Organize |
| Long press: Type, and its VoiceOver actions | Same |
| Privacy note | Same, with the counts (from Documents) and "Photo consent signed." |
| Full-screen viewer | Same |

## About

| Before | Now |
|---|---|
| Two column table with empty rows and Add / Fill in | Only what is filled in; the Add button lists what is empty, plus New field |
| Allergies, sensitivities, lists | Red words; chips |
| Note with dated lines, its sheet and Undo | Same |
| Turned-off field, highlighted field, "since … from an answer" | Same |
| Phone and e-mail, Edit | Details |
| Next booking | History |
| Plans and past plans | Progress bar on each plan; past plans folded, with the newest one named |
| Habits table and the no-shows row | Folded in one row; opens to the same facts and privacy note |

## Documents

| Before | Now |
|---|---|
| Forms and answers, Consents, Patch tests | One list: waiting for an answer, to see, kept |
| Send form, Add consent, Record patch test | One Add with the three choices |
| Health review line | Amber line on top when it is due (opens the form); under the list otherwise |
| Photos and export: what each photo's visibility is | Photos, under the privacy note |
| Export record | Last row, and the ⋯ menu |
| Rows open the link, the form, the answer, the paper, the test | Same |

## States

| Before | Now |
|---|---|
| Loading skeleton | New shape (`ClientCoverSkeleton`) |
| Could not read, with Try again; profile no longer here, with Go back | Same |
| Empty History, Photos | Same words, on the mist with the floating art |
| Empty About, Documents (one line per part) | One empty state each, with Add |
| None of a kind (History, Photos) | Same, with the Filter menu still there |
| Photo that did not open | Sign and "Didn't open" on the tile |
| Toasts, pull to refresh, sheets chained after a save | Same |

# The boards of `design/prototype/ficha-2026-12` and the screen that builds each one

Compared by reading the drawing beside the code. The screens were not captured yet (no test ran), so the picture by picture
check on a device is still to do, with the captures of `ClientRecordUITests` and `PrototypeShotsUITests`.

| Board | Built by | Difference and why |
|---|---|---|
| Empty states V2 (Photos, About, Documents) | `EmptyState`, `EmptyArtDrift`, `RecordEmptyPart` | None. The older "Vazio (animado)" boards of parts 3 to 6 draw other art; V2 is the approved one and is everywhere |
| Cover: nothing booked, next booked, visit today | `ClientCover`, `ClientCoverLine`, `ClientCoverActions` | The last time has a small chevron and 44 pt height: it opens the visit (coordinator, 2026-12-03) |
| Cover: news, labels, paused or archived, long name | `ClientCoverNotices`, `ClientCoverChips`, `ClientCoverWords` | Labels that open something keep their chevron (CLI-07) |
| Cover: no phone | `RoundActionRow` with two | Message stays in the ⋯ menu (D167) |
| Cover: first time, no photo | `ClientCover`, `MistBackdrop` | The mist is the newer one of D164 |
| Cover while scrolling | `coverBar` | The system bar on its own material, not drawn by hand |
| History, scrolled | `RecordTimelineSection`, `TimelineRow` | None |
| History: every line | `RecordTimelineLine` | Chips stay words as today ("Draft", "To see") |
| History: opened by the news notice | `RecordTimelineSection` (To see, Before) | None |
| History: filter with no result | `RecordTimelineSection` | None |
| History: photos with no visit | `UnlinkedPhotosCard` | None |
| History: large text | `TimelineRow` one column | None |
| Photos, scrolled | `ClientPhotosSection`, `ClientPhotosLatest`, `ClientPhotosCompareBar` | Photo tiles keep their kind word over the corner in the grids (D143); under the first two it is the caption |
| Photos: one photo | `ClientPhotoVisitGroup` (single), `ClientPhotosNeedTwo` | The visit title stays over the photo, because it opens the visit |
| Photos: choosing two | `ClientPhotosSection` (pick) | The sessions row hides while she picks: its photos are in their visits, so each is picked once |
| Photos: loading, did not open, no visit | `RecordThumbnail`, `ClientPhotosSection` | Loading is the quiet square and not a shimmer: many tiles would shimmer at once |
| Photos: filter with no result | `ClientPhotosSection` | None |
| Photos: sessions | `ClientPhotoSessionsCard` | "Create progress post" is kept as a link (nothing may be lost) |
| About, whole screen | `ClientInfoSection`, `AboutClientCard`, `SessionPlanCard`, `HabitsCard` | "Details" and not "Contact and details" (the app's key stays); Client since is the whole date, as today; the plan card keeps its layers icon (D167) and a chevron, because it opens |
| About: little noted, and the Add list | `AddChoicesSheet` | The client with nothing noted still has Details and Habits under the empty state; the drawing stops before them |
| About: field off, new answer, past plans | `AboutClientRowView`, `AboutEntryChip`, `ClientPlansSection` | None |
| About: habits open | `HabitsCard` | A native fold with the privacy note inside, instead of a new title with "Only you" |
| About: saved, taken out, could not save | Toasts of `ClientRecordToast`, `ClientAboutPresenter` | None |
| Documents, whole screen | `ClientDocumentsSection`, `ClientDocumentRow` | Waiting, to see, kept (row D1); a patch test says its product as the title, the word she typed |
| Documents: sent, arrived, not signed, reaction | `ClientDocumentRow` | None |
| Documents: review overdue | `ActionLine` (amber) | Says "View" at its end, as every line of this level |
| Loading | `ClientCoverSkeleton` | None |
| Could not open; profile gone | `EmptyState` on the mist | None |
| Call that did not start | System alert | None |
| Light, and light empty | `ClientCover`, `CoverPalette` | None |
| 3C with photo; 3C empty | `ClientCover` | The mist is D164 |
