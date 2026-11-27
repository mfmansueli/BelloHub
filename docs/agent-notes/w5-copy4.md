# w5-copy4: copy pass on the AX-M and AX-V keys (wave 5, R4)

Branch `flow/w5-copy4` from `flow-completeness` (d54734f3). Scope: the keys of Config/Locale/strings/w5-axm.json and
w5-axv.json (docs/agent-notes/w5-axm.md, w5-axv.md). English first, then every localization. Nothing pushed or deployed.

**Source of iOS's words.** Not memory: the iOS 27.2 simulator runtime's own strings, read with plistlib.
- Move up / Move down: UIKit.axbundle `table.cell.reorder.action.move.up` / `.down`, the VoiceOver action iOS gives a
  row of any reorderable list (pt and pt_PT, es_419 and es, it, fr, de, tr, id, hi, ar). Full Keyboard Access and
  Reminders agree with it in most languages.
- Move to top: Reminders' "Move To Top" (RemindersUICore).
- Add / More: UIKit.axbundle `add.button`, `uibutton.navbar.add.button.title`, `document.action.more` and
  AccessibilitySharedSupport's SymbolNameOverrides for `ellipsis` / `ellipsis.circle` (the name iOS gives a ⋯ button).
- Rotor names: VoiceOverTouch.app `search.rotor.*` (style only: plural nouns; Arabic mostly indefinite).

## Changes

| Key | Where it is heard | en before → after | pt-BR before → after | Why |
|---|---|---|---|---|
| reorder.moveUp | long-press menu, VoiceOver / Voice Control action | Move up (kept) | Mover para cima (kept) | iOS's word already in en, pt, fr, tr, id. Changed: es-MX/es *Subir*, it *Sposta verso l’alto*, de *Nach oben bewegen*, hi *ऊपर मूव करें*, ar *تحريك لأعلى* (UIKit's action) |
| reorder.moveDown | same | Move down (kept) | Mover para baixo (kept) | same: es-MX/es *Bajar*, it *Sposta verso il basso*, de *Nach unten bewegen*, hi *नीचे मूव करें*, ar *تحريك لأسفل* |
| reorder.moveToTop | same | Move to top (kept) | Mover para o início (kept) | Reminders' words: es-MX *Poner hasta arriba* (Apple es_419), it *Sposta all’inizio*, de *Ganz nach oben bewegen*, hi *सबसे ऊपर मूव करें*; own form where Reminders repeats Move up (below) |
| voiceControl.add | Voice Control input name only | Add (kept) | Adicionar (kept) | every language already says iOS's word for a + button |
| voiceControl.more | Voice Control input name only | More (kept) | Mais (kept) | de *Mehr* → *Weitere*, hi *और* → *अधिक*: the name iOS gives a ⋯ button, so the word people already say; hi और is also "and" |
| rotor.visits | VoiceOver rotor, Home and Calendar | Appointments (kept) | Agendamentos (kept) | ar *المواعيد* → *مواعيد*, indefinite like iOS's rotor names (روابط، عناوين) |
| rotor.freeTimes | VoiceOver rotor, Calendar day | Free times → **Free hours** | Horários livres → **Horas livres** | the stops are whole free hours, and the day's hint ("Tap a free hour to book it") and the week heading ("2 free hours") already say hour; one word for one thing. All languages follow their own hint and count words (ar *ساعات متاحة*) |
| rotor.needsAnswer | VoiceOver rotor, Alerts | Needs your answer → **Waiting for you** | Precisa da sua resposta → **Aguardando você** | the rotor crosses both Alerts sections, "Needs your attention" (refused moves, overlaps, "Is this …?", data requests) and "Waiting for your answer" (requests). "Needs your answer" nearly repeated the second title, so she would expect only requests, and an overlap is not a question. pt-PT *À sua espera*, es *Esperándote*, it *Ti aspettano*, fr *Vous attendent*, de *Warten auf dich*, tr *Sizi bekliyor*, id *Menunggu kamu*, hi *आपका इंतज़ार*, ar *بانتظارك* (neutral suffix, COPY-01) |
| calendar.week.freeHours | VoiceOver, week heading | %lld free hour(s) (kept) | %lld hora(s) livre(s) (kept) | already matches the hint in every language |

The Swift defaultValues of rotor.freeTimes (DayTimelineView) and rotor.needsAnswer (AlertsContentView) follow; the doc
comments that name the rotors, two test display names, DESIGN.md, docs/14 (H23 step 1) and the flow map too. The keys
keep their ids. Revert = the values in the two batch files and the two defaultValues.

## Decisions (native language, taken here)

1. **Move to top where Reminders says Move up**: fr Reminders says *Déplacer vers le haut* for both, id *Pindahkan ke
   Atas* for both, ar *نقل إلى الأعلى* next to *تحريك لأعلى*. In one menu that is two items that sound the same, so fr
   *Déplacer tout en haut* (iOS's verb, "all the way up"), id *Pindahkan ke paling atas* (kept), ar *تحريك إلى أول
   القائمة* (UIKit's تحريك, then "to the start of the list").
2. **es Move to top** stays *Mover al principio* (Reminders, Spain) next to *Subir* / *Bajar*; es-MX takes Apple's Latin
   American *Poner hasta arriba*, and es-419 derives it.
3. **hi *मूव करें***: iOS's word for the reorder action in Hindi (UIKit, Reminders, Full Keyboard Access, 12 of 13
   uses). It replaces *ले जाएँ*, so the menu and VoiceOver say what the system lists say.
4. **tr More** stays *Daha fazla* (iOS's ⋯ name, SymbolNameOverrides *Daha Fazla*); Voice Control ignores case.
5. Glossary "more (tab)" got a note: the ⋯ button's Voice Control name is iOS's word, not the tab's.

## Open questions

- **fr *Déplacer tout en haut*** and **ar *تحريك إلى أول القائمة*** are not iOS strings (iOS has no distinct one). A
  native check on the device pass (H23) would settle them.
- **es-MX *Poner hasta arriba*** is Apple's es_419 word; it reads Mexican and may sound regional to a Southern Cone ear
  (es-419 derives it). Kept because it is what iOS says there.
- **The calendar hint in ar says *ساعة فارغة***, the rotor and the week count *متاحة*. Not changed here (calendar.day.freeHourHint
  is outside this batch); the translator may want one adjective for the free hour in ar.
- Device pass (H23 step 1 and 2): hear the three rotor names and say "Tap Add" / "Tap More" (de "Tippe auf Weitere",
  hi "अधिक पर टैप करें") in en and pt-BR at least.

## Checks

`python3 scripts/merge-strings.py` (3286 strings, es-419 and en-GB derived); `scripts/check-strings.sh --final` passed
(3286 keys); SwiftLint clean on the changed Swift files. No web string changed.
