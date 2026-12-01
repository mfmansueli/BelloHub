# APPT-1: "Before you start" and the appointment detail (D127)

Owner 2026-11-30: the two screens opened from Home's next-visit card, "Antes de começar"
(`Screens/Appointments/BeforeYouStart/**`) and "Abrir" (the appointment detail, `Screens/Appointments/AppointmentView`
+ `Components/**`), must match the approved prototype (`design/prototype/clientes-2026-11/`), lose their redundancy,
and may be deleted if not needed. The prototype itself already decides the first part: its coverage table lists
"Antes de começar (último atendimento, alergias)" as **Juntado: junto com o topo compacto do registro**.

Principles used for every row (the prototype's, the owner's): one place per piece of information; the compact client
header with Importante saber at the top of every flow about one client; fewer elements; the next step obvious; notices
by level (1 quiet, 2 attention, 3 act now), one at a time, gone when resolved; stacked full-width buttons, no tiles
(D123); native components; the words table ("As mesmas palavras").

## Decision (D127)

1. **"Antes de começar" is deleted** (sheet, view model, last-visit view, `AgendaSheet.beforeYouStart`,
   `AppointmentAction.beforeYouStart`, its strings and tests). Everything it showed already lived on the appointment
   detail (checks, previous visit, plan, Register / Mark completed) or moves there (rows 4-9, 11, 13-14 below). Two
   screens that showed the same checks with the same component, one tap apart, were the redundancy.
2. **The appointment detail is the one screen about a booking** and is refined to the kit: the compact client header
   (`ClientSummaryHeader`, Importante saber, tap opens the record) on top, then the visit's title block, the booking's
   state, a "Antes de começar" section while the visit still holds its time, the last visit, the details, and the
   actions. The main action is pinned at the bottom (safe-area inset), so the next step is visible without scrolling.
3. **Home's next-visit card keeps "Abrir" only** (one full-width `belloOnHero` button) and the "Running late? Tell
   <name>" link. Alerts' "Próximo agendamento" card opens the detail with "Abrir" (same key as Home).
4. **Actions** (`AppointmentActionRules`): before the visit there is no "Before you start" primary any more. More than
   an hour ahead: no primary; Message and Running late. From an hour before (CA-05): Register visit (or Continue) is the
   primary. During: Register / Continue primary, then Mark completed and Message. After, completed, cancelled, no-show:
   unchanged. The quick actions become stacked full-width secondary buttons instead of the tile row (owner rejected
   tiles, D123); Reschedule / No-show / Cancel stay links.
5. **Words** (words table): the booking's "Concluir" becomes **"Marcar como feito"** (`appointment.action.complete`);
   "Registrar atendimento", "Tentar de novo", "Editar" as they are. No new wording for what moved: the moved texts keep
   their translations under `appointment.*` keys.

## Coverage: "Antes de começar" (3.3)

| # | Function / information today | Also exists in | Proposal | Why |
|---|---|---|---|---|
| 1 | Sheet with title and ✕ | - | **Remove** | The screen is deleted. |
| 2 | Summary row: avatar, name, service, day and time | Detail header + when line; Home card | **Merge** into the detail's `ClientSummaryHeader` + title block | Same facts, one tap apart. |
| 3 | Error notice when Mark completed fails | Detail (alert) | **Merge** into the detail's error alert | Same action, same failure. |
| 4 | Importante: allergies (coral) | Detail allergy notice; record; export | **Merge** into `ClientSummaryHeader` (Importante saber) | The prototype's one place for allergies before work; the detail's separate allergy notice goes too. |
| 5 | Importante: her important note | Record › O que lembrar | **Merge** into `ClientSummaryHeader` (Importante saber); if the kit header has no room for it, the first line of the detail's "Antes de começar" section | The record editor calls this field "Importante saber: algo para ter em mente antes de cada atendimento". |
| 6 | Importante: sensitivities | Record › O que lembrar | **Merge** into `ClientSummaryHeader` | As the prototype's compact header. |
| 7 | Importante: preferences | Record › O que lembrar | **Remove here** (kept in the record, one tap from the header) | Not safety; the prototype's Importante saber is allergies, sensitivities and the fields she marks "Mostrar em Importante saber". |
| 8 | "O que você sabe do cliente · anotado por você" footnote | - | **Remove** | The header says "Importante saber" and opens where she wrote it; one less line. The organizer stance (her own notes, no verdict) is unchanged. |
| 9 | Photo reminder of the service (WORK-17) | - | **Keep, moved** to the detail's "Antes de começar" section, level 1, while the visit holds its time and no finalized record exists | Her own reminder, said before she starts. |
| 10 | Plan row (session n of m) → plan | Detail plan row (same data, other words) | **Merge**: one plan chip in the detail's title block, tap opens the plan | Prototype "Plano da sessão → Selo do plano"; two rows said the same. |
| 11 | "Lembrar para hoje" (her note from the last visit) | Calendar "Lembrar" mark (D118, same rule) | **Keep, moved** to the top of the detail's "Antes de começar" section, level 2 | Written for this visit; Calendar's mark stays (`AppointmentRecords.rememberToday`, `VisitRemindersReader`). |
| 12 | Last visit card with photos (tap opens it) | Detail "previous visit" card (same `VisitTimelineCard`) | **Merge**: one "Última visita" section on the detail | Identical component on both screens. |
| 13 | Last visit's written technique, products, result, reaction | Visit detail; "Usar como base" in Registrar atendimento | **Keep, moved** under the detail's last-visit card (rule moves to a tested `Support/` type) | What she reads before repeating a treatment. |
| 14 | Last visit without a record (service · day) | Client record timeline | **Keep, moved** as the last-visit section's fallback line | The only hint when nothing was written. |
| 15 | Pre-visit checks card (form, consent, patch test, contraindications) | Detail (identical card) | **Merge**: one card on the detail, in "Antes de começar" | Duplicate. |
| 16 | "<service> não pede teste de alergia." neutral line | Detail | **Remove** (both screens) | A fact of her catalog with nothing to do: fewer notices. The line shows only when it says something (missing, observing, clear, reaction). |
| 17 | "Enviar ficha de saúde" secondary button | Detail (same button) | **Merge** into the health-form line of the checks card, as its action link (like "Adicionar consentimento") | The action sits on the line it answers; no loose big button. |
| 18 | "Abrir saúde e consentimentos" link | Record › Documentos (RECORD-1 merges health into Documentos) | **Keep once**, as the checks card's last row | One way in from the place it concerns; the loose link goes. |
| 19 | Register visit / Continue (bottom bar, from an hour before) | Detail primary (same rule) | **Merge** into the detail's pinned primary | Duplicate. |
| 20 | Mark completed + "Registrar agora / Depois" | Detail (same) | **Merge** into the detail | Duplicate. |
| 21 | Loading, error, removed states | Detail (same `VisitStateView`) | **Merge** | Duplicate. |
| 22 | Close after completing with an Undo toast | Detail: chip + undo link in place | **Remove** | The detail shows the change in place and offers undo there. |

## Coverage: the appointment detail ("Abrir", 3.2)

| # | Function / information today | Also exists in | Proposal | Why |
|---|---|---|---|---|
| 1 | Title "Agendamento", back | - | **Keep** | |
| 2 | "Editar" in the toolbar (D62-7) | - | **Keep** | |
| 3 | Header: avatar + name, tap opens the record | Record hero | **Refine** to `ClientSummaryHeader` (kit) with Importante saber | The prototype's compact header on every flow about one client. |
| 4 | Service · duration under the name | Home card | **Refine**: the service is the title block's title, duration in its meta line | Prototype "Atendimento": meta line, title, chips. |
| 5 | Status, home-visit and late chips | Home card (status, home visit) | **Keep** in the title block | |
| 6 | Day and time line | Home card | **Keep** as the title block's meta line | |
| 7 | Manual booking sync notice (conflict / failed + Tentar de novo) | - | **Keep**, level 3 (failed, with action) / level 2 (conflict) | Act-now, only when it happens. |
| 8 | Move refused notice (choose time / message / keep) | - | **Keep**, level 3 | |
| 9 | Allergy notice | Before you start; header | **Remove** (in `ClientSummaryHeader`) | Duplicate. |
| 10 | Pre-visit checks card | Before you start | **Keep once**, in "Antes de começar", only while the visit holds its time | After the visit the checks no longer guide anything. |
| 11 | "Enviar ficha de saúde" button | Before you start | **Merge** into the checks card's health-form line | See 3.3 row 17. |
| 12 | Reminder / confirmation row (Já enviei, Marcar como confirmado, Lembrar de novo) | - | **Keep**, refined to the level-2 notice look (today a loud amber box) | The booking's own state; quieter. |
| 13 | Previous visit card | Before you start | **Merge** with 3.3 rows 12-14 into "Última visita" | |
| 14 | Plan row | Before you start | **Merge** into the plan chip | |
| 15 | No-show history row (when something counts) | - | **Keep** | |
| 16 | Extras: add-ons, guests, private note, cancel reason | - | **Keep** | Only here. |
| 17 | Primary action (rules by time and status) | Before you start bottom bar | **Keep**, pinned at the bottom; rules without "Before you start" (decision 4) | Next step always visible. |
| 18 | Quick actions as a row of tiles | - | **Refine** to stacked full-width secondary buttons | D123: the owner rejected tiles. |
| 19 | Secondary links (Reschedule, No-show, Cancel, undo) | - | **Keep** | |
| 20 | "Registrar agora / Depois" after Mark completed | Before you start | **Keep** (one place) | |
| 21 | Live updates, pull to refresh, error alert, loading / missing states | - | **Keep** | |

## Other entry points

| Place | Today | Proposal |
|---|---|---|
| Home next-visit card | "Antes de começar" + "Abrir" stacked, "Running late?" link | "Abrir" only + the link (decision 3) |
| Alerts › Próximo agendamento | "Antes de começar" (sheet) | "Abrir" (pushes the detail); its message "Veja o que importa antes de começar" stays true |
| Calendar day: visit block / row | push the detail; "Lembrar" mark | unchanged (same rule) |
| Push "your next visit is about to start" | opens the detail | unchanged |
| Registrar atendimento | no client header | VISIT-1 adds the compact header with Importante saber and "Usar como base" (the prototype's "junto com o topo compacto do registro") |
| Client record | hero, O que lembrar, próximo agendamento | RECORD-1; its "Próximo agendamento" opens this detail |

## Implementation (STEP 2, after KIT-1)

- Delete `Screens/Appointments/BeforeYouStart/`, `AgendaSheet.beforeYouStart`, `AppointmentAction.beforeYouStart`,
  their strings (all 14 localizations), `BeforeYouStartViewModelTests`; port its tests that still apply to
  `AppointmentViewModelTests`.
- Detail: `ClientSummaryHeader`, title block (+ plan chip), notices by level, "Antes de começar" section, one
  `AppointmentLastVisitSection` (replaces `AppointmentPreviousVisitCard` and `BeforeYouStartLastVisit`), extras,
  no-show row, actions (pinned primary, stacked secondary buttons, links).
- Pure, tested rules in `Screens/Appointments/Support/`: which sections show (`AppointmentDetailSections`), the last
  visit's written details (`LastVisitDetails`), the checks lines that show (patch "not required" hidden), the action
  layout without Before you start.
- Home card and Alerts card buttons; HomeCardsSnapshotTests; UI tests: HomeUITests (record starts from the detail ahead
  of time; card shows Abrir), the appointment UI class; audit walkers that opened Before you start drop that step.
- Copy: copywriter + translator for "Marcar como feito" and any moved line whose context changes; DESIGN.md, docs/flows
  (daily-work 3.2 / 3.3, home-and-alerts, journeys), D127.

## Not done here / for the owner

- The prototype page has no Hoje/Proposta states for these two screens (asked 2026-11-30 00:16); this table and the
  real-app shots (`w5-appt-shots`) stand in for them. Adding them to the prototype is a separate small task if wanted.
- Reversible choice: the next-visit card could show "Registrar atendimento" from an hour before as its second button;
  not done (Home already has "Registrar atendimento" at the top, and the owner asked for fewer elements).
