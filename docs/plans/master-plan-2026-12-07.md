# Master plan, 2026-12-07 (everything the owner asked today, in order)

> **New session? Start at docs/plans/NEXT-SESSION-2026-12-08.md** (the ordered list of everything left).

One list so nothing is left behind. Agents: **MD** = multi-device (branch fix/import-save, worktree w32-import), **FI** = faithful form import (branch flow/form-import-fidelity, worktree w34-form-import). At most 2 agents (owner, 2026-12-07). Steps that need the owner's hands are batched into one booked session.

## Done today (on fix/import-save, installed on both Mansuelli iPhones)
- Import messages say the real cause; "check storage" only when the iPhone is really full.
- D201: key check before the app opens; "Continue without them"; a device whose key opens none of her records never publishes the page key and never acknowledges items it can't open.
- D202: the agenda stays current without notifications (tab, foreground, every 30 s on screen, pull-to-refresh).
- D203: the 12-word phrase is gone from the app (never shipped).
- D204: the page state is read from the server (being corrected: account slug wins, redirects ignored).
- Both iPhones hold one key (fingerprint 0c1ac4d6…) and one page key; the 17:00 booking shows on both. The page is live again at bellohub.app/mariabonita (/teste redirects).

**Deploy 2026-12-07 19:59 (tag deploy/prod/20261207-195928, functions only, from flow/form-import-fidelity 4f908ea4b, owner-approved):** the raised form caps are live. Any later deploy MUST include flow/form-import-fidelity (main lacks it), or the caps roll back.

## P0 — now (data, privacy, what clients see)
1. **MD:** the booking page is one per account. The server's slug and state win on every device, a device never claims its local slug, there are no stale republishes and no "Not online yet" flash. Install on both iPhones. Until then: don't touch the page on the 15 Pro.
2. **MD:** the client photo (avatar) never reached the client. Make it land on the right client once, on every device.
3. **MD:** multi-device risk map, every feature × scenario, in docs/plans/multi-device-2026-12.md. Show the owner the top risks before building past item 1. Seeds:
   - first-run gates per device;
   - free registrations (D59);
   - the send queue sending twice;
   - alerts;
   - booking requests;
   - form links and answers;
   - photos;
   - contacts import;
   - concurrent record edits;
   - subscription;
   - erase, delete and sign-out;
   - time zones;
   - iPad.
4. **MD, steps 1+4:**
   - one key per account, with a server fingerprint;
   - the same record IDs on every device, so nothing is duplicated (merge the two "iago Botton");
   - never delete what a device can't open;
   - accept and decline show filing errors;
   - a request handled on one device closes on all;
   - every account setting syncs live (page, profile, services, hours, policies, location, forms, plan, message texts); device-only settings stay per device.
5. **FI:**
   - the cause and fix of "Não foi possível criar o link";
   - the app enforces the server caps (cleanup B1);
   - fidelity criteria C1–C10: sections, verbatim text, answer types, details, photo requests, signature, professional-only fields, completeness summary;
   - a progress bar with a percentage above the orange button;
   - a 12–15 document corpus with golden files;
   - a device test on the 15 Pro.

## P1 — next
0. **FI, after its follow-ups (progress bar above the orange button, scans via RecognizeDocumentsRequest + OCR guard, the professional block filled in on answers):** home-visit address at booking, on a new branch flow/home-visit-address. Covers: required or both-ways choice, country-aware fields, a gentle out-of-area note, sealed end to end, "Open in Maps" in the app, and updates on reschedule. Owner approved 2026-12-07.
- **MD, before (a):** an Alerts decision made on one iPhone must clear the suggestion on the other, live (owner report 2026-12-07).
6. **MD:** minimums before going online:
   - required: name, link, a service with price and duration, one bookable day, where she sees clients, and the address (own place) or country + area (home visits);
   - the business country and time zone are explicit, never taken from the iPhone's region;
   - Go online takes her to the first missing item.
7. **MD, steps 2+3:**
   - a new device is approved by the old one (code + Face ID);
   - an optional recovery key in Apple Passwords;
   - Apple's iCloud Keychain is the normal path.
8. **Copy:** the copywriter, then the translator, over every new string (fix-import-key.json and the MD and FI batches). One agent at a time.
9. **Ship round:**
   1. Merge MD and FI.
   2. Run test.sh full + audit (today's audit was stopped at 71/108 to free the Mac), test-web full, test-firebase all and check-warnings.
   3. Run the capture and compare it with the canvases (prototype.sh all + test).
   4. Deploy server and web (me).
   5. Install on the 3 iPhones.
   6. Open the PRs to main; the owner merges.

## Loose ends (2026-12-07 23:10)
- D206: the client photo offer and "Is this …?" in Alerts.
- D208: the doubled-client notice (copy).
- FI: 2 continuation lines left out by the AI on the acne scan.
- Push the deploy tag 20261207-195928.
- Delete the read-only store copies and the kit in the scratchpad.
- Run clean-worktrees after the merges.

- **Owner 2026-12-07 23:25:** after an import, she must be able to complete the form.
  - Today: once saved, the form editor's Add menu offers Question, Photos and Files. Signature and Section exist in the model (FI) but can't be added by hand.
  - FI to do:
    - add "Signature" and "Section" to the editor's Add menu (caps: 2 signatures);
    - an "Add" action at the end of the import review (question, photos, files, signature, section), so she completes it before saving;
    - tests.

- **Bug, owner 2026-12-07 23:24 (iago Lima):** importing the Codex forms from iCloud Drive says "Não foi possível abrir". In the picker those files show the cloud icon, so they are not downloaded.
  - Cause: FormTextReader.load reads Data(contentsOf:) straight away, so an iCloud placeholder fails as .unreadable. The same pattern is in SystemConsentDocumentReader and in every other file import.
  - Fix:
    - read through NSFileCoordinator (coordinate readingItemAt), which downloads the file first, with progress and a timeout;
    - an honest message when the file can't be downloaded (offline);
    - a test with a ubiquitous placeholder if possible;
    - check every .fileImporter in the app.

- **Owner decision 2026-12-07 (replaces D200; next free D-row number, D217+):** booking and consent are NOT tied together.
  - Remove the booking-time consent step (G7) from the app, the web page and the server: booking never asks for a signature.
  - The professional can send a consent at any moment, as today, and the client can sign it at any moment, with no time lock.
  - In the visit, offer "Consent to sign" (sign here on her iPhone, or send the link) as a shortcut, never as a booking requirement.
  - Add tests, and update DESIGN.md and docs/flows.

- **Owner 2026-12-07:** "Ask for a signature" from the client's documents, option "Em branco".
  - A consent is usually text with the signature at the end, so the blank option needs a text box to write or paste the whole text. First check what the blank option shows today (ConsentEditorRules.blank).
  - Also allow attaching her own document (PDF, Word or a photo). The client opens it on her phone through the sealed link, reads it, ticks "Li e aceito" and signs.
  - The signed copy keeps the document's hash (D188 ConsentTextHash) and is filed in the client's documents.
  - Nothing goes to the server in clear.
  - Covers app, web and server, with tests and copy.

- **Owner 2026-12-07: a practical flow review of forms, consents and documents** (More › Forms and the client's Documents › Add). Check the uses against real moments between client and professional, then propose fixes (canvas first for UI changes). Moments to cover:
  - before the first visit (health form by link);
  - at reception, in person, on her iPhone (form or consent filled or signed right there);
  - during the visit (photos before and after, notes, patch test);
  - after the visit (aftercare, a photo request, a follow-up form);
  - any time (send a consent or document; the client signs on her own phone);
  - her paper form brought in (import), and the blank consent (text, or an attached document);
  - returning clients (update the health form, re-sign a changed consent).
  - **Owner note on the Forms tab:** "Novo consentimento" sits at the very bottom, below "Seus formulários", which is confusing. Study how professionals and market references (Fresha, Pabau, Timely, Jane, Vagaro consult forms) organize forms against consents, then propose in a canvas. Likely: both create actions at the top, and two clear sections, "Formulários" (questions) and "Consentimentos" (text to sign), each with a one-line explanation. The owner says he has little expertise here, so explain the difference simply.
  - **Findings from the owner's video (23:58, iago Lima):**
    1. BUG: client Documents › Add › "Pedir assinatura" › "Em branco" opens the FORM builder ("Montar", questions) instead of the consent editor (text + signature). "De um modelo" there must list consent templates.
    2. GAP: in "Adicionar documento", the "No seu iPhone" section has only Papel assinado, Arquivo and Teste de alergia. Add "Preencher formulário aqui" and "Assinar consentimento aqui" for in-person use at reception, handing her the iPhone.
    3. CONFUSION: the owner made "Consentimento de saúde" as a FORM (4 questions), and "Seus consentimentos" says none. When a title or text looks like a consent, suggest the Consent type, and explain the difference at the point of creation.
    4. The Forms tab: "Novo consentimento" sits at the bottom, under the forms list (see the owner note above).
  - **Owner principle (2026-12-08):**
    - Signature, photos and files work in BOTH forms and consents.
    - Every form and consent has two modes:
      - by link, on the client's phone;
      - on the spot, in the professional's app (she hands over the iPhone; it locks back to her with Face ID after).
    - Same items, same rules, one shared component for each step (signature pad, photo request, file request) in the app's in-person mode and on the web page.
    - Results file to the same place whichever mode was used.
  For each moment, check the path from More and from the client's Documents: number of taps, whether "fill here" and "send" are both possible, what the client sees, and where the result is filed. The owner will send screenshots of the current screens.

- **FIRST when tokens return:** launch the forms-flows study from docs/plans/forms-flows-review-brief-2026-12-08.md (one agent, plan and canvas before code), in parallel with resuming MD and FI as slots allow.

- **APPROVED by the owner 2026-12-08.** Build plan: docs/plans/forms-flows-build-2026-12.md (branch design/forms-flows-canvas). Build after or alongside FI, which owns the import.
- **Canvas formularios-fluxos-2026-12** (simplified pass 2026-12-08, branch design/forms-flows-canvas 08e53fa72; earlier 4de5ca453): https://claude.ai/artifact/7UeVGwbtjM7Ei9jJXqZeDF. Waiting for the owner. Correct it: links last 30 days (FORM_LINK_DAYS), not the canvas's 7.

- **Owner 2026-12-08: use the Apple Intelligence logo as Cue Studio does.** This replaces the old "name in text only, never Apple's symbol" (docs/plans/forms-documents-2026-12.md:120; the IntelligenceButton header comment).
  - IntelligenceButton shows Image(systemName: "apple.intelligence") before "Apple Intelligence", filled with the IntelligencePalette gradient, only when Apple Intelligence is available.
  - Apple's SF Symbols rule allows the symbol only to refer to Apple Intelligence itself, which is our use.
  - Write a D-row, update DESIGN.md, and update the FormDoors snapshot.

## P2 — waiting for the owner
10. **Cleanup** (docs/plans/cleanup-2026-12.md, on plan/cleanup): his "ok" and the B answers. Recommended:
    - B1: cap the fields (FI does it);
    - B2: keep the portal;
    - B3: remove the old functions after v1;
    - B4: keep the AI code;
    - B5: archive the handoff files.
11. **D200:** the booking consent uses the most recently changed consent (Pro only). Needs his review.
12. **Owner test session:** booked in advance, when MD/FI need his hands (Face ID, taps).
13. **Motion ideas:** only when he picks.

## P3 — after the merges
14. Run the cleanup (13 commits, about 11 h, then full overnight) AFTER MD and FI are merged, so the three branches don't collide. If MD isn't merged by Wednesday, the cleanup starts with the parts MD doesn't touch.
15. Leftovers from earlier rounds:
    - HealthAudit at AX5 in de/hi (the pinned header covers the grid; a design call);
    - 178 old catalog link gaps;
    - the Arabic AX5 follow-up Message button (check with VoiceOver);
    - the scanner and Word import on the 18 Pro Max (folded into FI's device test).
16. Round end: scripts/clean-worktrees.sh, then delete the scratch files.
