# w5-copy6: accessibility statement after R3-R4 (copywriter)

Branch `flow/w5-copy6` from `flow-completeness` (4bb55a52). Worktree `.claude/worktrees/w5-copy6`. Nothing pushed or
deployed. Statement `legal/accessibility-statement/<loc>/2026-11.md` edited in place (not published or accepted yet, as
w5-copy3 did); version stays 2026-11.

## Sources

docs/agent-notes/w5-axv.md (rotors, Calendar reading order), w5-axm.md (reorder actions, swipe twins, Esc/Return, Voice
Control input labels), w5-axf1.md (week grid 24 pt), w5-axf2.md (44 pt text buttons, MenuRow names, 56 pt treatment
flow and camera); docs/plans/accessibility-findings.md and `AccessibilityFindings.known` (what is still open);
DESIGN.md "Accessibility".

## What changed (English master, then 13 localizations)

| Line | Section | Before (en) | After (en) | Why |
|---|---|---|---|---|
| Rotor | Known limits -> What works | "VoiceOver cannot yet jump from visit to visit with the rotor." | "With the VoiceOver rotor, you can jump from appointment to appointment on Home and in Calendar, move through the free hours of a day, reach what is waiting for your answer in Alerts, find clients with allergies or who cancel often, and go through a client's History." | AX-V rotors (Appointments, Free hours, Waiting for you, Allergies, Cancels often, History) |
| Calendar order | new, What works | - | "VoiceOver reads Calendar in time order, and each day of the week says how many appointments and free hours it has." | AX-V reading order, day summary |
| Reorder | Known limits -> What works | "Some lists ... can only be reordered by dragging." | "Every list you can reorder by dragging also offers Move up, Move down and Move to top: touch and hold an item, or choose them from VoiceOver's actions." | AX-M ReorderActions (7 lists); the "or" covers Client knowledge, which has named actions only |
| Swipe | new, What works | - | "Anything you can do by swiping an item is also in the menu that opens when you touch and hold it." | AX-M swipe twins; check-accessibility.sh baseline empty |
| Voice Control | Known limits -> What works | "With Voice Control, a few buttons that show only an icon may answer to a different name than you expect." | "With Voice Control, buttons answer to the words they show and menus to their title and choice; some icon buttons also answer to a short word, such as Add or More." | F2-18 (MenuRow "title, value"), AX-M P4 aliases on 8 sites: "some", not "every" |
| Keyboard | new, What works | - | "With a keyboard, Esc closes a sheet and Return confirms it." | AX-M: Escape on Cancel/Close, Return on Save/Add/Done |
| Targets | new, What works | - | "Touch targets are at least 44 by 44 points, and each appointment in the Week view at least 24 points. While you write a record and take its photos, controls are 56 points, easy to tap with gloves on." | F1-02, F2-05/08/13/15/17/19 |
| Text size | new, Known limits | - | "On a few screens, such as a client's History and Record fields, some lines may not grow as much as the rest of the text." | F2-01, F2-02, F2-03 (hi), F2-11 (Record fields) still in `known` |
| Separator | new, Known limits | - | "On the client list, a client's record and a few screens in More, VoiceOver may read out the dot that separates two details." | V-01, V-02, V-03 ("may": AX-V adopted spoken lines there, no audit run has cleared them yet) |
| Backup key | new, Known limits | - | "On the Backup key screen, VoiceOver may read a hidden word as a row of dots instead of saying it is hidden." | V-04 |

pt-BR, same order: "Com o rotor do VoiceOver, você pode ir de agendamento em agendamento no Início e na Agenda ..."; "O
VoiceOver lê a Agenda em ordem de horário ..."; "Toda lista que dá para reordenar arrastando também tem Mover para cima,
Mover para baixo e Mover para o início ..."; "Tudo o que você faz deslizando um item também está no menu ..."; "Com o
Controle por Voz, os botões respondem às palavras que mostram ..."; "Com um teclado, Esc fecha a janela e Enter
confirma."; "As áreas de toque têm pelo menos 44 por 44 pontos ..."; limits "Em poucas telas, como o Histórico de um
cliente e Campos do registro ..."; "Na lista de clientes, na ficha de um cliente e em algumas telas de Mais ..."; "Na
tela Chave de backup ...".

Kept unchanged: "we do not claim full conformance", 5 business (en-GB working) days, the contact and
`{{OPERATOR_ADDRESS}}` (D84, no invented address), no UK representative (D81), "not yet tested with people who have
disabilities or with a braille display", How we check.

Per localization: every app name is the app's own string in that language (tabs Home/Calendar/Alerts/More, History,
Record fields, Backup key, Week, the reorder items `reorder.*`, `voiceControl.add/more`); iOS names as the statement
already wrote them (LANG-16: VoiceOver, rotor/rotore/Rotor/रोटर/الدوّار, Controle por Voz, Controlo por voz, Control por
voz, Controllo vocale, Contrôle vocal, Sprachsteuerung, Sesle Denetim, Kontrol Suara, वॉइस कंट्रोल, التحكم بالصوت);
glossary terms (agendamento/marcação/cita, ficha/scheda cliente/dossier/Akte/müşteri dosyası/berkas klien, fiche de soin,
Behandlungseintrag, uygulama kaydı, catatan perawatan, ट्रीटमेंट रिकॉर्ड, سجل الجلسة); legal register (de Sie, fr vous,
tr siz, id Anda, pt-PT no você, es tú); de „“, hi “”, ar «» around names as in the rest of each file. en-GB from en
(no new British spelling needed); es-419 a copy of es-MX.

## Checks

- `python3 scripts/check-legal-status.py`: exit 0 (112 documents, every rule green).
- `scripts/sync-legal-resources.sh`: 101 texts, 0 changed (the statement is web-only); `scripts/check-legal-resources.sh`: ok.
- `scripts/test-web.sh quick`: WEB TESTS SUCCEEDED.

## For the translator (language, not meaning)

- Key names: en Esc / Return; fr Échap / Entrée; de Esc / Eingabetaste; es Esc / Intro; it Esc / Invio; pt-BR, pt-PT,
  es-MX, tr, id, hi, ar Esc / Enter. Written as the keys are commonly labelled, not read from an iOS bundle: confirm.
- "Touch and hold" per language (toque e mantenha pressionado, mantenha premido, mantén presionado / pulsado, tieni
  premuto, maintenez le doigt, den Finger halten, dokunup basılı tutun, sentuh dan tahan, टच करके दबाए रखें, اللمس مع
  الاستمرار): Apple's gesture words from memory; ar "swipe" is written "تمرير العنصر جانبًا" so it does not read as the
  drag (السحب) of the line above.
- tr "Daha fazla sekmesindeki" and hi "“और” की कुछ स्क्रीन": the More tab named in a sentence.

## Flags (product, not words)

- V-01..V-03 may already be fixed (AX-V's spoken lines, c51d07e6); the lines say "may". Drop them when the
  coordinator's audit run clears the entries.
- F2-01..03 and F2-11 may be the audit's false positives (w5-axf2 "Left"); drop the text-size line when the AX5 check by
  hand clears them.
- Rotors in lazy lists (Clients, History) are proven by unit tests only; the device pass (H23) is the owner's. If it
  finds a gap, the line goes back to Known limits.
- Not written as a limit: the 390 pt iPhone 17e forecasts in German (w5-axf2 "Left"), unverified on the suites' phone.
- D95 says a fixed limit means a new version; this pass edits 2026-11 in place because nothing has published it (the
  task's instruction, as w5-copy3 decision 7). Once /accessibility is live, the next change is `2026-12`.
