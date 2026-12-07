# Forms, client photos and files, consents by link, her own paper form (plan, 2026-12-05)

Status: **approved by the owner on 2026-12-05 (D188, D189); Q5 open (default Pro). Build order: `forms-documents-2026-12-implementation.md`.** Nothing here is built yet, except the squarer
segmented control (D187), which is already on `flow/services`.

Canvases (the newest wins, [[last-canvas-is-base]]):

- Forms made easier: `design/prototype/formularios-refino-2026-12` (items 1 to 11)
- Photos and files in forms: `design/prototype/formularios-fotos-2026-12`

## 1. What the owner asked (2026-12-05)

- Forms: "the easiest and most inviting way to start a new form, or to pick one she has". A refinement of what
  exists, not a revolution. "Building forms has to be easy and inviting."
- The form builder can also ask for **photos** (with the purposes the app already uses, so they land in the right
  place) and **files** (exams, reports). It needs a box where the client authorizes sending them, says Bello Hub does
  not read them and is not responsible, and says they stay on the professional's iPhone. "Well tied into how Bello
  Hub works."
- **Her own paper form**: she brings the form she already uses (a photo, a PDF or a Word file on her phone) and the app
  turns it into questions. Apple Intelligence where the iPhone has it, shown on a full-width button with a "tech"
  effect in the app's style.
- **Consents by link**: the same import turns her paper consent into a link. The client reads it, accepts it, signs
  with her name, and the app marks it signed by itself.
- Everything fits the client record as it is today (History, Photos, About, Documents). The only new thing there is a
  **filter in Documents → Kept**, so she finds health forms, forms, consents, files and patch tests by kind.
- Adapt all of this to every profession, including the four new ones (D181), with no new canvas. Then plan
  everything, review it, and tie it together so Bello Hub stays easy to use and easy to understand.

## 2. What gets built

Each part names the canvas item it comes from.

### A. The Forms screen (refino item 1, 2, 5)

1. A "New form" card at the top with three doors:
   - Blank
   - From a template
   - Her own form: full width under the first two, the Apple Intelligence button (section F)
2. Each of her forms has a Send button on its own row.
3. Templates show their first two questions. Tapping one opens a preview sheet with "Use this template", and the sheet
   says when to send it (before the first visit, after the visit, and so on).
4. The send picker lists her recently used forms first. It can also create a blank form or a form from a template,
   in place.
5. Her consents by link sit in the same list "Your forms", marked "Consent" (section G).

### B. The builder (refino items 3, 4)

1. It starts with no warning. The keyboard is already in the name field.
2. Under the name there are three tiles: Question, Photos, Files.
3. There are no ready-made questions in a blank form: whoever picks Blank already knows what to ask.
4. The question editor shows a small "How the client sees it" preview. "Next question" saves the question and opens a
   new blank one, so she writes all of them in a row.
5. The warning "At least one question" shows only when she tests or saves an empty form.

### C. Photo and file requests (photos canvas, all of it)

1. **A photo request** has:
   - what to photograph;
   - its purpose, with the app's three: Before, Progress, After;
   - how many photos (1 to 4);
   - whether it is required;
   - "Show photo tips".
2. **A file request** has:
   - what file to ask for;
   - how many (1 to 3);
   - whether it is required.

   It takes a PDF or a photo, up to 10 MB each, with at most 10 items per form.
3. **The authorization box**, before Send: it starts unticked, and without it the client cannot send. The answer keeps
   the proof: the date, the time and the version of the text.
4. **How it travels:** the client's browser makes each photo smaller (at most 2048 px), removes its location and
   seals it. Each item goes in its own envelope. The server keeps only the sealed envelope, which it cannot open, and
   deletes it when the iPhone has it, or after 30 days.
5. **Where it lands:** photos go into the visit, with their purpose and a "From the client" mark. Files go to
   Documents → To see. The answer page shows the questions, photos and files together, and when the client
   authorized.
6. **Push:** "A client answered a form", with no name, as today ([[push-text-generic]]).

### D. The client's page (refino item 6)

1. The start of the form says which appointment it is for, when it was sent from a booking.
2. After Send: "Back to the chat with Maria".

### E. Test before sending (refino item 7)

The test looks like the client's page, with a lilac strip that says "Test, nothing is sent or saved". First it shows
the message the client will get. The end of the test shows the points, and where the photos and files would land.

### F. Her own form: photo, PDF or Word (refino item 8)

1. **Where it comes from:**
   - scan the paper (the document camera that "Scan paper" already uses);
   - a photo from her library;
   - a file (PDF or Word) from Files, iCloud Drive or a WhatsApp download.
2. **What it is**, chosen after the import (three choices; the third one is new from the review, section 10, item 3):
   - **Health form (anamnesis):** each line that matches a question of the health-form catalog switches that
     question on (allergies, medication, pregnancy and so on). The rest become her own questions in the health form.
     This needs "Add my own question" (business-settings flow, today "missing").
   - **Other questions:** they become one of her forms.
   - **A consent to sign:** it becomes a consent by link (section G).
3. **Reading the text** works on every iPhone with iOS 26 and no Apple Intelligence:
   - Vision for photos and scans;
   - PDFKit for a PDF;
   - for Word, WebKit shows the document, the app turns it into a PDF in memory, and PDFKit reads that PDF.
4. **Building the questions:**
   - **With Apple Intelligence:** Foundation Models on the iPhone (iOS 26) guesses each question's kind (yes or no,
     one choice, several choices, text, number) and its options. It needs an iPhone 15 Pro or newer, Apple
     Intelligence turned on, and a supported language: not hi, ar or id. Check
     `SystemLanguageModel.default.availability` at runtime. On iOS 27 the model can also read the picture of the page
     (checkboxes, columns), behind `#available`.
   - **Without it:** a simple rule. A line ending in "?" becomes a question, "Yes / No" becomes yes or no, and
     everything else becomes text.
5. **She reviews before saving**, always. Nothing leaves the iPhone. The model only copies her form. It never
   concludes or adds anything (D9, [[positioning-organizer-not-clinical]]).
6. **The button:**
   - It is full width, at the height of the two buttons above it.
   - A light turns along the border in the hero's colors (blue, violet, rose, orange), and a gloss passes inside, as on
     the Pro button.
   - It stays still with Reduce Motion.
   - The name "Apple Intelligence" shows in text only, never Apple's logo or symbol.
   - On iPhones without Apple Intelligence, the button is the same, without the name and without the light.
7. **Timing:** D69 put all AI after launch. See question Q3.

### G. Consents by link (refino item 9; changes D55, question Q2)

1. **The text is hers:**
   - It comes from her paper, PDF or Word.
   - It is copied as it is, with no AI. She checks it once.
   - Bello Hub writes no consent text. That part of D55 stays.
2. **Versions:** each consent has a version and a hash of its text. Changing the text makes a new version, and a signed
   copy always keeps the exact text that was signed (D49 comes back).
3. **The client's page:**
   - the text, and a link to the original file;
   - "I have read and agree", unticked at the start;
   - her full name;
   - Sign.

   For a client under 18, the page asks for the guardian's name and how they are related to her (D17, the same rule as
   the intake page).
4. **Sealed:** the signature goes back in a sealed envelope, as form answers do (D21 already lists "consent
   signature").
5. **What she sees in the app:**
   - The consent waits in Documents → Waiting for reply, then moves to Kept, marked "Signed", with the date.
   - Its copy is the text, the name, the date and the time, and opens as a PDF.
   - No "To see" and no Alert: a signature is done, not something to check ([[notice-levels]]). One line goes in
     History.
6. **Paper stays possible**, as today: "Paper" with a photo of the signed sheet.
7. **Booking:** when her intake settings ask for a consent (`IntakeItem.consentForm`) and she has a consent by link,
   a new client who books online gets it right after the health form.
8. **Legal:** the Terms of use get a new version saying the text and its legal validity are hers. Published texts are
   never rewritten, so this is a new version in 14 localizations, through the copywriter.

### H. Inside the client record (refino item 10)

1. **Documents** stays one list, in today's order:
   - Waiting for reply
   - To see
   - Kept
2. **Kept gets the History filter:**
   - It is the same `FilterMenu`, at the end of the "Kept" title.
   - Its kinds: Health forms, Forms, Consents (paper and link), Files, Patch tests.
   - Only the kinds she has show.
   - The filter shows only when Kept has more than 5 documents.
3. **Each row has its kind's icon,** all in the Forms color (D158):

   | Kind | Icon |
   |---|---|
   | Health form | clipboard |
   | Form | sheet |
   | Consent | pen |
   | File | paperclip |
   | Patch test | drop |
4. "Add document" keeps its three choices. The first becomes "Send form or consent".
5. **Photos:** the client's photos sit in the visit's card, marked "From the client". There is no new filter.
6. **History:** "Answered", "Sent photos and files" and "Signed" become lines with a date, under the Answers filter
   that already exists.
7. **About** does not change.

### H2. The Add sheet in Documents and the screens it opens (canvas `documentos-adicionar-2026-12`)

1. **The sheet has two parts:**
   - "The client does it on her phone": Send form, and Ask for a signature (new, only if Q2 says yes).
   - "You keep it here": Signed paper (a consent or a paper health form; the health form used to be hidden inside
     "Add consent"), File (new), Patch test.
2. **Send form:**
   - Her recently used forms come first, the rest under "See all".
   - When the client has a booking, the link goes to that visit, so the client's photos land in it. She can change the
     visit.
   - "Create a new form" opens the three doors.
   - The main button opens the client's WhatsApp (D179).
3. **Ask for a signature:** the same sheet, listing her consents. When she has none, one button: bring the consent she
   already uses (photo, PDF or Word; the text is copied as it is, no AI).
4. **Signed paper:**
   - The paper comes first, as three tiles: Scan, Photo, File.
   - After a scan, the name is read from the sheet's title, on the iPhone with no AI.
   - Signed and today's date come already set.
   - The note moves under "More".
5. **File (new):**
   - An exam, a report or a prescription the client brought, or sent on WhatsApp.
   - The "What is it" chips change with the profession (`fileSuggestions`).
   - It goes to Kept → Files.
6. **Patch test:**
   - Product and place are one tap each: her products, and the places of her profession.
   - She can save with "See later". The test then waits in "Waiting", and the app reminds her when the watch time ends.
     The push text is generic, with no name.
   - "Waiting for reply" becomes "Waiting".
7. **One word:** "consent" everywhere in buttons and titles. "Termo de …" is only the name she gives her document.

### I. Done already

The squarer segmented control in the whole app (D187, commit 6b442f75). Its tests are running.

## 3. Questions for the owner (with the default used meanwhile)

| # | Question | Default meanwhile |
|---|---|---|
| Q1 | Approve the two canvases, or say which items stay out | Build nothing from them |
| Q2 | Change D55, so the app collects the consent signature by link (consequence: the Terms say the text and its validity are hers) | Paper only, as today |
| Q3 | Apple Intelligence now, or in the AI wave after launch (D69) | Text reading now (every iPhone), questions by the simple rule; the AI layer waits |
| Q4 | Add a fourth photo purpose, **Reference** (the style she wants: hair, braids, nails, makeup, tattoo, barber, brows)? The owner first said "the options that already exist" | Only Before, Progress, After; a reference photo goes in as Before |
| Q5 | Consents by link: Pro (like her forms, D121) or free (like the health form)? | Pro, like her forms |

## 4. Every profession (13, D181)

What each profession gets from the new parts. The words go through the copywriter and the translator (14
localizations). The data lives in `Resources/` (templates, the profession catalog), never in code.

- **Templates:** `formtemplates.json` plus words in 14 languages; `scripts/check-form-templates.sh` keeps them in step.
- **"What to photograph" suggestions** and **file suggestions:** new keys `photoPresets` and `fileSuggestions` in
  `professions-<loc>.json`. They are chips she can tap in the request editor, and she can also type her own.

| Profession | Templates (new in bold) | What to photograph | Files to ask for | Consent by link | Notes |
|---|---|---|---|---|---|
| Esthetician | Skin follow-up; Facial assessment (+ face photos, Before); Home care | Face: front and both profiles | Medical clearance (after surgery, for drainage) | yes (intake) | |
| Hair stylist | Hair history (+ hair today, Before) | Hair: front, back, sides | none | rarely | The patch test is the allergy test, not a strand test (section 10, item 1) |
| Lash and brow artist | Lash follow-up; **Brow design** (shape she wants, earlier micro or henna, brows today) | Eyes open, eyes closed, brows from the front | none | yes | Brows joined lashes (D181), but brows had no template |
| Nail artist | Nail habits (+ hands today) | Hands, nails | none | rarely | |
| Makeup artist | Event details (+ look and outfit photos) | Face front, bare skin | none | rarely | |
| Tattoo and PMU | Healing check (Progress); **Before your session** (placement, design, area photo) | The area, from close and from far | none | yes (intake) | Allergy test for pigment: yes |
| Barber | Your style (+ hair today) | Head: front, sides, back | none | no | Children: the guardian answers (D17) |
| Massage therapist | Session preferences | none | Medical clearance (after surgery) | yes (intake) | |
| **Waxing specialist** | **Before your first waxing** (areas, sensitive skin, sun or peeling in the last days, ingrown hairs; phototype for laser) | **none** | none | yes (intake) | Never suggest photos: the areas are intimate. The photo tile shows no preset for this profession |
| **Braider** | **Your braids** (style, size, length, hair used, hair today as Before) | Hair today: front, back | none | no | Children: the guardian answers |
| **Aesthetic injector** | **Before your procedure** (what she wants, earlier procedures with dates, events coming up; face photos as Before); **Review after 2 weeks** (how it looks; photos as Progress) | Face: front, both profiles, smiling | Recent exams (optional) | yes, the most important (intake) | Regulated: the app only organizes (section 7a of the services plan). The onboarding suggests the term "patient" (`ClientTerm.patient`); she can change it |
| **Foot care specialist** | **Your feet** (footwear, where it hurts, home visit or not; feet as Before) | Feet from above and soles | Recent exams or a medical report (optional) | yes (intake) | Suggest "patient", as for injectors |
| Other | Visit feedback; After the visit (every profession) | none | none | as she likes | |

Also for every profession:

- **The import (F)** is the same everywhere. It matters most for esthetician, lash and brow, tattoo and PMU,
  injectables, foot care and waxing, which keep paper anamnesis and consent forms.
- **"Paper" consents** (D55, today) stay for every profession.
- **Intake (onboarding):** a profession whose intake has `consentForm` gets "Send a consent by link" right after
  the health form, if Q2 says yes.

## 5. Data and contracts

**App (vault, iPhone):**
- `CustomFormQuestion` gets two kinds besides the five: `photoRequest` (purpose, count, required, tips) and
  `fileRequest` (count, required, accepted types).
- The answer carries each item's state and the authorization proof (text version, date and time).
- A new vault kind, `clientFile` (encrypted like a photo, `ConsentDocument` limits), for files she did not create.
- `ConsentRecord` gets `source` (paper or link), `signedName`, `guardian`, `textVersion` and `textHash`. Older
  records read as paper.
- A consent by link is a form of kind `consent` in her library (one list, one link system, one send button).

**Server (`firebase/functions`):**
- The form-link contract grows: request items, and a `consent` content kind with its text and version.
- New mailbox kinds: `formPhoto`, `formFile` (one envelope per item, in Cloud Storage as a large sealed payload,
  D3) and `consentSignature`.
- Link limits: SEC-09 (how many sends a link accepts).
- TTL is 30 days, and deleting a client cascades.

**Web (`web/`):**
- the photo and file steps (resize, remove location, seal one by one, retry each);
- the authorization box;
- the consent page;
- the appointment line;
- Back to the chat.

All of it in 14 localizations, right-to-left for Arabic.

## 6. Privacy, legal, copy

- **Privacy:**
  - Nothing clinical leaves the iPhone or the sealed mailbox (docs/06).
  - The AI runs only on the iPhone.
  - Files and photos count toward her iCloud space, and the "iCloud full" state already exists.
- **Legal:**
  - The privacy policy gets a paragraph on photos and files sent by the client.
  - The Terms of use get one on consents by link, if Q2 says yes.
  - Both are new versions, never rewrites.
  - Claude writes every market's text (D40).
- **Copy:** every new string goes English first through `bellohub-copywriter`, then `bellohub-translator`.
  - One word for "consent": the app says "Consentimento" and the canvas said "Termo". The copywriter picks one.
    Decided: LANG-51 (docs/07 section 4.20), en *Consent*, pt-BR *Consentimento* (D188).
  - The import button's name: in pt-BR, "ficha" already means the client record in the app.
    Decided: LANG-51, en *From your own form*; pt-BR never *ficha*, the translator picks the words.

## 7. Work packages (after the services packages; at most 4 agents, opus at high)

Builds queue on the Mac-wide lock, so two packages that build all day finish later together than one after the other.
The order keeps at most 3 building at once.

| # | Package | Needs | Size |
|---|---|---|---|
| F1 | Contracts: form items, consent kind, mailbox kinds, server functions, web types, emulator tests | Q1 | 1 day |
| F2 | App, Forms screen and builder (A, B, E), the send picker | Q1 | 1 day |
| F3 | Web: request steps, authorization box, consent page, appointment line, back to the chat (C, D, G) | F1 | 1 day |
| F4 | App, record: Documents list and filter, icons, client files, photos with the mark, History lines, the Add sheet and its screens (C5, H, H2) | F1 | 1 day |
| F5 | Import: scan, photo, PDF, Word; rule; Apple Intelligence layer if Q3; health-form match and "Add my own question" (F) | F2 | 1 day |
| F6 | Consents by link: versions, signing, guardian, booking intake, Terms version (G) | F1, Q2 | 1 day |
| F7 | Profession content: 6 new templates, photo and file suggestions, 14 localizations, copywriter and translator (section 4) | Q1 | ½ day (writers in parallel) |

**After the packages:**
1. Merge everything into `flow/services`.
2. One capture pass against both canvases, then one list of defects and one fix batch ([[batch-fix-cycles]]).
3. Then: full, audit, test-web full, test-firebase all, check-warnings.
4. Then the deploy (web and server) and the installs on every iPhone.

**Time:** about 3 to 4 days of agent work after the answers, counting one fix cycle. The services packages finish
first. I will report the real number as each package lands.

## 8. Tests (written with each package)

- **Unit:**
  - the request rules (counts, types, sizes);
  - the import rule (line to question) with examples in 5 languages;
  - the health-form match;
  - consent versions and hashes;
  - the Kept filter (which kinds show, and when the filter shows);
  - Pro access;
  - the AI availability branches with a fake (available, not eligible, turned off, not ready, language not supported).
- **Snapshots:** the Kept rows and filter, the request cards, the AI button (still with Reduce Motion), and the
  consent rows, in every localization, theme, text size and width.
- **UI, one file per flow:**
  - forms creation (blank with Next question, from a template, test);
  - send from the record;
  - answer with photos and files landing in Photos and Documents;
  - import (with `-uiNoAI` and with the fake model);
  - consent signed by link;
  - the Kept filter.
- **Web:** the request steps, the box, the consent page, Arabic, a slow network, and retry of one item.
- **Server:** the contracts, the new mailbox kinds, sizes, TTL, link limits, and deletion.

## 9. Open points riding in the same PR

| Point | How it ties in |
|---|---|
| "Add my own question" (health form) | Needed by F (an imported anamnesis): built in F5 |
| Patch test wording | Section 10, item 1 |
| SegmentedChoice `.menu` helper | D187 left only grid and menu; the helper is simpler now (done) |
| Client rows: "Suggested return by", Send form | The row's Send uses the same send picker (A4) |
| SEC-07…SEC-36 | SEC-09 (link limits) is needed by C and G; the rest as planned |
| Product categories per profession, Arabic AX5 Message button, SPD-2 | Unrelated; they stay in the batch as listed |

## 10. Review: what was missing, and the fix

1. **The patch test was named wrong in the canvas.** It said "teste de mecha", but the app says "teste de alergia".
   A strand test is about the color result, not allergy. Fixed in the canvas; the filter says "Patch tests".
2. **The four new professions and brows had no form template.** Six templates added in section 4.
3. **An imported anamnesis would make a second health form.** "What is it?" gets a third choice, "Health form", which
   fills her real health form (F2). This closes the open "Add my own question" point.
4. **Waxing would suggest photos of intimate areas.** It now has no photo preset, and none of its templates asks for
   photos.
5. **Children (braids, barber):** the consent page and the forms use the guardian rule of the intake page (D17).
6. **Notices:**
   - A signature makes no "To see" and no Alert, only a History line and the "Signed" status.
   - A new answer or file stays "To see", as today.
   - Push texts stay generic.
7. **Before you start (`PreVisitChecklist`):** the consent line reads the link status by itself ("Waiting for
   signature" or "Signed"). There is no second rule: the consent record is the one owner.
8. **Export and delete:**
   - The record export includes signed consents (as a PDF) and client files and photos.
   - Deleting a client removes them, on the iPhone and on the server.
9. **iCloud space:** client files can be up to 10 MB, and the "iCloud full" state counts them.
10. **Pro:**
    - Creating forms and importing into a form need Pro (D121).
    - Importing into the health form is free, like the health form.
    - Consents by link: Q5.
11. **One send:** forms and consents go through `ClientSendButton` (D179) and open the client's chat with the text
    ready.
12. **Words:** "Consentimento" or "Termo", and "ficha", go to the copywriter (section 6).
13. **App Store:** a store screenshot only shows what every supported iPhone can do (docs/12), so it never shows the AI
    part.
14. **Client term:** the onboarding suggests "patient" for injectors and foot care. The setting already exists
    (`ClientTerm`); only the suggestion is new.
