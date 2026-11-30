# Overnight 2026-11-30: everything discussed, implemented

Owner (2026-11-30 ~02:10): "Continue autonomously overnight and finish every improvement we discussed, including the
canvas refinements, which must be implemented in the app now. Plan first so nothing is left behind. Preserve Bello Hub's
identity; a cohesive, tested implementation ready to evaluate when I wake up. Anything that depends on me: record it and
continue." Integration branch: `layout-tweaks`. Coordinator merges, tests, installs and deploys.

## Spec

- The approved prototype: `design/prototype/clientes-2026-11/index.html` (open it in a browser; states by hash
  `#t-<id>`; overview has the kit "Um só jeito", the coverage table "Nada fica para trás" (133 functions, each with
  its place), the words table "As mesmas palavras", and the 1/2/3 legend). Screenshots of every state:
  scratchpad `proto-clientes/shots/` and `shots/p3/` (1440/400, dark/light).
- Today's app: `design/prototype/clientes-2026-11/inventory/` (INVENTORY.md + parts) and the real screenshots in the
  scratchpad `client-tour/` (regenerable from flow/w5-tour, ClientFlowsTourUITests).
- Decisions in force: D121 (forms are Pro; when Pro ends nothing disappears), D122 (templates: neutral ranges, empty
  texts), D123 (Home: next-visit card first, stacked buttons, iCloud badge), D119/D120 (web). The client never sees
  points, indicators or results; the health form stays free; free builder for any topic; organizer, never clinical
  verdicts; clinical data never leaves the vault or the sealed mailbox; push texts generic; toasts never name a client.
- Owner taste (memory): native components, short words, fewer elements, next step obvious, one shared component per
  pattern (a change covers the whole app and the booking site), stacked full-width buttons (he rejected tiles).

## Everything discussed (checklist; nothing left behind)

| # | Item | Package |
|---|---|---|
| 1 | Shared kit for everything about the client (compact client header with Importante saber; before → after change view + confirm sheet; option chips with Respostas salvas and "Nova opção"; one archive/delete confirmation; notice levels 1/2/3 views; settings-list pattern helpers; one sheet head/foot) | KIT-1 |
| 2 | Notice levels (owner 2026-11-30): fewer, quieter, by priority, one at a time, where it matters, gone when resolved, AA contrast; app AND booking site; Quick access iCloud line becomes level 1/2 | NOTICE-1 |
| 3 | Section switchers never hide options: wrap to two rows instead of a menu (record sections, Ficha/Atendimento tabs...) | FIX-1 (D124) |
| 4 | Client record per prototype: hero card with the animated mist, contact, chips incl. link status chip, one "Para ver" line, unified timeline, "O que mudou nos seus registros", Informações "O que lembrar", Fotos compare, Documentos, Exportar, ⋯ menu words, Clients list refinements | RECORD-1 |
| 5 | Registrar atendimento + visit detail per prototype: compact header, chips from Respostas salvas, fields like record fields, Ditar review "Usar / Não usar", finish summary, saved step next steps, corrections after 24 h with before → after; bugs: draft-saved time off by the time zone, Close dialog missing "Continuar escrevendo" | VISIT-1 |
| 6 | Mais › Clientes per prototype: Formulários first, names (Ficha e atendimento, Respostas salvas, Importar clientes), one field editor sheet, settings-list pattern, swipe archive/delete + same confirm, Editar to reorder, renaming a saved answer in use with before → after, Etiquetas editor, Importar | MORE-1 |
| 7 | "Antes de começar" and the appointment detail ("Abrir"): coverage table, refine to the kit, remove redundancy, delete what is not needed (coordinator delegated) | APPT-1 (D127) |
| 8 | Her own forms (Pro): model, scoring engine (values per answer per indicator, indicators named by her, ranges with her texts), versions, vault storage, profession templates (D122), builder, preview, Mais › Formulários library (her forms, templates, health form), Pro gate and Pro ending (D121) | FORMS-A |
| 9 | Forms link and client web: publish questions only (never points), individual link (created / shared / answered), web form for her forms, sealed answers through the existing mailbox, app receives and opens them; send sheet with "Criar formulário novo" that returns with it chosen | FORMS-B |
| 10 | Answer review: result by her rules (only she sees), answers that counted, comparison with the previous compatible answer, note, decision (history only / update a field with before → after), timeline items, "Para ver" hooks, "O que mudou" rows | FORMS-C |
| 11 | Web: 3 booking calendar specs failing by date (two-month window); BookingSync* flaky tests; Arabic digit consistency (translator) | FIX-1 |
| 12 | Round end: full + check-warnings (+ audit if time), install on both iPhones, deploy web/functions/rules to bello-hub, clean worktrees, morning report | Coordinator |

Superseded: the prototype's "Hoje" accuracy pass (the app now implements the proposal).

## Phases

1. Now: KIT-1, FIX-1, FORMS-A (model/engine/repository/templates first, contract committed early), NOTICE-1 (inventory,
   classification, web part), APPT-1 (coverage + decision first).
2. After KIT-1 is merged: RECORD-1, VISIT-1, MORE-1, NOTICE-1 app call sites, APPT-1 implementation, FORMS-A UI,
   FORMS-B (after FORMS-A's contract).
3. After FORMS-A/B and RECORD-1: FORMS-C.
4. Integration: merges, fast, touched UI classes, full, check-warnings, install, deploy, report.

Reserved decision numbers: D124 FIX-1, D125 NOTICE-1, D126 KIT-1, D127 APPT-1, D128 RECORD-1, D129 VISIT-1,
D130 MORE-1, D131 FORMS-A, D132 FORMS-B, D133 FORMS-C.

## Depends on the owner (recorded, not blocking)

- ~~minInstances for sendEmailCode~~: decided D134 (owner 2026-11-30): off until there are paying customers.
- PR layout-tweaks → main; anything App Store.
- Device-only checks: camera path, Sign in with Apple revocation, H23.
- de "sorgeberechtigt" waits for the next legal version.
- Copy: every text goes through bellohub-copywriter + bellohub-translator tonight; the owner reviews in the morning.

## Status 2026-11-30 14:35 (coordinator audit after the owner's review)

| # | Item | Status | Left behind (owner of the fix) |
|---|---|---|---|
| 1 | KIT-1 | merged | review shots never taken (integration); old per-feature deletionDialogs move to removalDialog when touched |
| 2 | NOTICE-1 | web merged (not deployed); app running | app shots; deploy web |
| 3 | Section switcher | merged as 2x2 (D124) | D136 one row always (RECORD-2, running) |
| 4 | RECORD-1 | merged | "O que lembrar" editor diverges from the canvas + tall "+" chip (RECORD-2, running); "Retorno sugerido até"; Forms button + link status on the Clients list; record shots (FINISH-1) |
| 5 | VISIT-1 | running | "Depois do atendimento" section with "+ Anotar uma reação" (FINISH-1) |
| 6 | MORE-1 | merged | Respostas salvas rows "Usada em N registros" + chevron at AX3; tag suggestions per profession (FINISH-1) |
| 7 | APPT-1 | merged | prototype had no states; covered by the coverage table |
| 8 | FORMS-A | merged | answer counts and export (FORMS-C, running) |
| 9 | FORMS-B | merged (compile pending in FORMS-C step 0) | functions + web not deployed; app shots; ar strings with لـ%@ (FINISH-1) |
| 10 | FORMS-C | running | — |
| 11 | FIX-1 | merged | full e2e after the digit change (integration web run) |
| 12 | Round end | pending | 133-row coverage check against the app, side-by-side shots vs canvas at the owner's text size, full + check-warnings, install, deploy, report |
| — | German | — | one health-form word (D135c), "Akte und Besuch" cut at AX3, 2 off-glossary keys (FINISH-1 with the translator) |
| — | pt-BR concluído, LANG-02 (D135a/b) | — | integration |

Gate from now on: nothing is merged or installed until the coordinator has looked at its shots at the owner's text size (about AX1–AX3), dark mode, side by side with the canvas state.
