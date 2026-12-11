# Forms fix batch: strings for the copy pass (2026-12-10)

Branch `fix/forms-batch`. Every key below is drafted in all fourteen localizations (twelve written, es-419 and en-GB
derived) and stays `needs_review` until the copywriter and the translator pass it.
- App strings: `Config/Locale/strings/w10-forms-fix.json` (then `scripts/merge-strings.py`).
- Web strings: `web/src/i18n/<id>.json` (then `web/scripts/derive-locales.py`).

## App

| Key | English draft | Where and why |
|---|---|---|
| `consent.which` | Which consent | Signed paper sheet: the row where she picks which of her own consents this paper is. |
| `consent.which.none` | None of yours | Signed paper sheet, 'Which consent' row: the paper is none of her consents. |
| `consent.which.note` | Counts as signed in Before you start. | Signed paper sheet, under 'Which consent' once one is chosen: the paper now counts as that consent signed in 'Before you start' (the visit's checklist). |
| `formSend.batch.messageNote` | The message opens in the client's chat, ready to send or change. | Send several (record's Send sheet), one line under the list: the message opens ready in the client's WhatsApp chat and she can still edit it there before sending. |
| `formSend.all.mixed` | Other forms and consents | Send sheet, header of the list after 'Recently sent' when it holds both forms and consents. |
| `formSend.all.consents` | Other consents | Send sheet (ask for a signature), header of the list after 'Recently sent': her other consents. |
| `clientMode.header.short` | For %@ | Client mode bar at large text sizes, when the full 'For Ana · Hand back at the end' does not fit on one line. %@ is the client's first name. |
| `clientMode.choose.health.detail` | Free · opens with the last answers, if any | 'Fill in a form' list (client mode chooser): the health form's line under its name. Free; the client's last answers are in place when there are some. |
| `formsStart.ownForm.detail` | Photo, PDF or scan: it becomes a form or a consent | Forms and consents: the line under 'From your own form' (the paper door). She photographs, picks a PDF or scans her own paper form and the app turns it into a form or a consent. |

## Web (booking site)

| Key | English draft | Where and why |
|---|---|---|
| `cl4.whatChanged` | Answer as you are today, so {name} can see what changed since last time. | Health form by link, under the title, only when the client gave a health form before (W9, D253 option 3). `{name}` is the professional's first name. |

## Points for the translator

- de and id follow the app's informal address (du, kamu); fr and tr the formal one, as the existing keys do. The web
  key speaks to the client: de *Sie*, id *Anda* (copy and language pass, docs/07 §4.29).
- `formSend.batch.messageNote` says "her chat": the professional reads it; the client's gender is unknown, so other
  languages avoid a gendered client where they can.
- ar `cl4.whatChanged`: settled as *يُرجى الإجابة…*, with the verb agreeing with *ما تغيّر*, not with `{name}` (§4.29).
- tr `consentCopy.footer` (existing, not changed here): "%@ kişisinin iPhone'unda" reads awkwardly; the leftover asked
  to check the tr/ar PDF footer. The name is now isolated (bidi) in the PDF; the wording is for the translator.
