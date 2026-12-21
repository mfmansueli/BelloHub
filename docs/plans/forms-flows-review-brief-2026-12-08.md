# Brief: forms, consents and documents in real care moments (owner, 2026-12-08)

Owner: "Study these things well and propose improvements and refinements in every situation of the app, to make it more organized, with better UI/UX, without big visual changes, and add new improvements where they make sense."

## Inputs
- The owner's videos, 2026-12-07 (iago Lima). Findings are in master-plan-2026-12-07.md under "Findings from the owner's video":
  - blank "Pedir assinatura" opens the form builder;
  - no in-person fill or sign;
  - a "consent" made as a form;
  - "Novo consentimento" at the bottom of the Forms tab.
- Decisions:
  - booking never asks for a signature (memory: project-consent-at-visit);
  - signature, photos and files belong to forms AND consents, by link AND in person (project-forms-two-modes);
  - the blank consent takes text or an attached document;
  - nothing was ever launched, so there is no back-compat (project-not-launched-test-data).
- Screens:
  - More › Formulários: FormsHost, Builder, Consent editor, Import;
  - the client's Documents › Adicionar documento: Enviar formulário, Pedir assinatura, Papel assinado, Arquivo, Teste de alergia;
  - Send sheet; the received answers review; "Your part of the form";
  - the web form and consent pages.

## Study
1. Map every real moment between client and professional:
   - before the first visit;
   - at reception (in person);
   - during the visit (before and after photos, patch test, notes);
   - after the visit (aftercare, follow-up photos and forms);
   - any time (a consent or document sent);
   - a returning client (update the health form, re-sign a changed consent);
   - her own paper or PDF (import);
   - a blank consent.
   For each moment: today's path (taps, screens, what the client sees, where the result is filed), what breaks or confuses, and the target path.
2. Market references, as patterns only and never copying a look: Fresha, Pabau, Timely, Jane App, Vagaro, Phorest consultation forms and consents. How they separate forms from consents, in-person "kiosk" mode, re-sign on change, expiry, and photo consent.
3. A matrix: {form, consent} × {by link, in person} × {signature, photos, files}. Every cell works with one shared component per step, and results file to the same place.

## Initial proposal (mine, 2026-12-08; the agent validates it against the code and the references, then refines it)
A. **More › Forms, organized:**
   - Two create actions at the top: "New form" and "New consent". Each offers Blank, From a template, and From your paper (Apple Intelligence).
   - Sections in this order: Health form (pinned, free), Forms, Consents, and Drafts/archived (collapsed). Each section has a one-line explanation.
   - A row shows kind, count and last used. Tapping it opens a detail with "Send" and "Fill here".
B. **Creation:**
   - The import suggests the kind (Form, Health form or Consent) and she confirms.
   - The consent editor takes text or an attached document. Name + signature are always on; selfie, image use as a separate tick, and initials are optional.
   - The builder's Add menu offers Question, Section, Photos, Files and Signature.
   - Consent templates per profession.
C. **The client's Documents › Add,** in two blocks:
   - "Send to her phone": Form, Consent.
   - "Do it now on your iPhone": Fill a form, Sign a consent, Signed paper, File, Allergy test.
   - Then one screen: who, what, and how (link or here).
D. **In person (hand her the iPhone):**
   - A full-screen client mode with only the form: no tabs and no other clients. It ends with "Hand back", and Face ID unlocks it.
   - It locks itself if left idle.
   - The result is filed as "signed in person". Photos use the camera, files the picker.
E. **By link:**
   - WhatsApp direct.
   - The status shows in her Documents: Sent → Opened → Answered/Signed.
   - "Remind her" after a few days; expiry and resend.
   - Answers to review go to Alerts.
F. **Shortcuts where they happen (suggestions only, never required):**
   - New client: "Send the health form".
   - The visit in the agenda gets a "Before you start" card: is the health form up to date, and is the service's suggested consent signed? With "Sign here" and "Send". A service may name a suggested consent.
   - After the visit: aftercare, and "Ask for follow-up photos".
   - Returning client: a health form older than N months suggests an update; a changed consent suggests "new version to sign".
G. **Results:**
   - Allergies she recorded show in the record header (organizer, not clinical).
   - "Your part of the form".
   - "Changed since last time" on repeated forms.
   - A signed consent PDF with the text, the signature, the selfie, the date and how it was signed (link or in person).
H. **Small refinements:**
   - One word for consent vs term, chosen by the copywriter.
   - Empty states that explain the difference.
   - Search, and counts.

## Deliverable (no code before the owner approves)
- docs/plans/forms-flows-review-2026-12.md with:
  - the moment map;
  - the issues, classed as bug / refinement / new improvement;
  - the proposals, each with the user benefit, the change, its size and its risk.
- A canvas in design/prototype/formularios-fluxos-2026-12/ in the current design language, with no big visual changes. Show only the changed screens, before and after, published as an artifact for the owner.
- Bugs that need no UI decision (the blank consent opening the form builder) can be fixed right away, with tests.

## Constraints
- CLAUDE.md: native components first, DESIGN.md updated with the UI, one type per file, tests with the feature.
- Copy by bellohub-copywriter, then bellohub-translator.
- Privacy: docs/06; everything sealed; the lock screen stays generic.
- One agent; at most 2 agents in parallel (the owner's rule).
