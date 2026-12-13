# W3 track A: strings for the copy pass

Track A drafted these in all 14 localizations; the copywriter and translator review them in the next language pass.

## New keys (`Config/Locale/strings/w3-track-a.json`)

| Key | English | Why |
|---|---|---|
| `bookingSettings.thumbnail.book` | Book appointment | The thumbnail's booking button; same words as web `bk1.book`. |
| `bookingSettings.thumbnail.whatsApp` | Message %@ on WhatsApp | The thumbnail's WhatsApp button; same words as web `bk1.messageWa`. |
| `bookingSettings.thumbnail.training` | Training and credentials | The thumbnail's training block and the Training row on Booking page; same words as web `bk1.credentials`. |
| `bookingSettings.linked.inAvailability` | In Availability | Where the time between clients is changed (`LinkedSettingRow` on Booking page, R11). |
| `bookingSettings.fullPreview.failed` | Couldn't open the whole page. Try again in a moment. | The full-page preview when the server did not create it (not offline). |

## Changed values

- `bookingPolicy.title`: es and es-MX "Cancelaciones e inasistencias", it "Disdette e assenze" (the drafts did not
  fit the inline navigation title, `NavigationTitleFitTests`, 250 pt). Copy pass 2026-12-11: es and es-MX confirmed (inasistencia is the es app short form, `noShowMark.title`); it is now "Annullamenti e assenze" (annullamenti as in `clientProfile.habits.cancelled`; the glossary note records the title form).

## Reused keys

- The no-show limit menu label reuses `clientProfile.chip.noShows` ("%lld no-shows").
- The pause sheet's live line reuses `bookingSettings.live.quote` ("Clients see: “%@”") around the page's own pause
  notice (`policy.rule.pausedTitle` + `pausedBack` / `pausedNoDate`), so the app quotes the page word for word.

## Removed (superseded or no longer shown)

- `cancelPolicy.*` and `noShowPolicy.*` of the two old screens (merged into `bookingPolicy.*`, D285), except
  `noShowPolicy.period.months`, still used.
- `credentials.preview*` (the preview sheet went, D287); `clientWhatsApp.section/intro/field/hidden.title/row.none`
  (the screen went, D288).
- `bookingSettings.{section.rules, section.taking, rules.cancel, rules.noShow, cancel.summary, noShow.on/off,
  link.more, guests.count, accepting.pausedSubtitle, requirements.title, rules.moreOptions, rules.bufferExample}`
  (proposal B, D286).
- `onb.ready.title`, `onb.ready.almost`, `workplace.area.optional` (superseded by MR-O1/O3 keys).
- Drafts of more-a not used, because the screen already says it once: `bookingSettings.name.subtitle`,
  `bookingSettings.services.noPrice`, `bookingSettings.availability.value`, `onb.ready.setPrices` (the readiness
  checklist names, prices and opens these), `bookingSettings.offline.status` (no connectivity source, D289),
  `bookingSettings.pause.live` / `pause.liveNoDate` (replaced by the quote above).

## Kept for another track

- `bookingSettings.status.notOnline` and `bookingSettings.status.seeMissing`: track E's More row (MR-M1).
