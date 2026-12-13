# W2 shared foundation: strings for the copy pass

Batch: `Config/Locale/strings/w2-foundation.json` (merged with `scripts/merge-strings.py`; es-419 and en-GB derived).
Every value is a draft (`needs_review`) for the copywriter and the translator.

**Copy and language pass, 2026-12-11 (LANG-63, docs/07 §4.31):** English unchanged. (a) One retry word in the whole app:
pt-BR *Tentar de novo*, pt-PT *Tentar novamente*, es-MX and es *Intentar de nuevo*, applied to every "Try again" key in
its own batch file. (b) `itemState.off` is generic: fr *Désactivé*, ar *تم إلغاء التفعيل*. (c) "Only you see it." stays
on the appointment note as its own key, `appointment.note.onlyYou` in `strings-drafts/agenda-d.json` (track D); the
draft's own appointment live lines now reuse `note.appearsIn.appointmentDay`.

| Key | English | Where | Note for the copy pass |
|---|---|---|---|
| `common.save` | Save | `editorToolbar`'s corner word in every editor (D271, MR-R2) | Copied from `services.editor.saveAction` in every language. |
| `common.tryAgain` | Try again | `FailureNotice`'s action (D275, MR-R8) | Copied from `alerts.mailbox.request.retryDeletion`; pt-BR "Tentar de novo" as the canvas writes it (Services' own `services.retry` says "Tentar novamente": pick one). |
| `itemState.off` | Switched off | `ItemStateLine` under a switched-off item (D273) | Copied from `services.row.off`; Arabic is feminine (a service): check a neutral form for fields and other items. |
| `itemState.switchOff` | Switch off | `ItemStateSwipeButton` (D273) | Copied from `services.switchOff`. |
| `itemState.switchOn` | Switch on | `ItemStateSwipeButton` (D273) | Copied from `services.switchOn`. |
| `note.appearsIn.importantToKnow` | Shows in: About › Important to know, and at the top of Before you start, at every visit. | `BelloNoteField(appearsIn:)` via `NotePlace.importantToKnow` (D278, CV-NT1) | New; English from copy-client-visit CV-NT1. Screen names must match `clientRecord.section.about`, `clientForm.note`, `appointment.beforeYouStart`. |
| `note.appearsIn.appointmentDay` | Shows in: Before you start, only on %@. | `NotePlace.appointmentDay` (D278, CV-NT1, CV-NA8) | New; %@ is the formatted day. CV-NA8 adds "Only you see it." on the New appointment board: decide one line. |
| `note.appearsIn.visit` | Shows in: this visit, and in “Last time” at the next one. | `NotePlace.visit` (D278, CV-NT1) | New; "Last time" = `home.next.lastTime`. |

Now unused by code but still authored (left for the closing prune, other branches may use them): `services.add.menu`
(AddMenu says `common.add`). `services.switchOff` / `services.switchOn` / `services.row.off` stay used by nothing in
Services after W2; `addOns.row.off` stays (the add-on row keeps its own word).
