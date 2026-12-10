# Forms link: the wire contract (FORMS-B, D132)

Owner: FORMS-B. Builds on docs/plans/forms-contract.md (FORMS-A, D131). This file is what the app, the functions and
the booking site agree on for **one individual link per client per form version**: her own forms (Pro) and the health
form (always free). Change it only together.

## 1. The link

- Address: `<web>/f/<token>` (new route; `f` cannot be a slug: slugs have 3+ characters). The token is derived on the
  server like the owner manage link (`HMAC(pepper, "formLink|" + linkId)`, the first 16 bytes as base64url: 22 characters like every token); only its SHA-256 hash is
  stored. The same `linkId` always gives the same URL, so "share again" asks the server again instead of storing the URL.
- The app makes the `linkId` (UUID v4, lowercase) and keeps, in its vault, which client and which form version it is for.
  **The server never knows the client**: a link doc holds her uid, the token hash, the published questions (or "health"),
  dates. Nothing about the client, ever.
- States (the app's): created (made, not shared) → copied, or shared (WhatsApp, share sheet) → answered (the sealed
  answer arrived and opened). Wave 8: ending (she turned it off and the server has not confirmed) → ended (the server
  deleted the doc; the page then says the link no longer works; the app keeps it in the list). An answer that arrived
  before the link ended is filed and shown. Expired: 30 days after it was made (D132; the mailbox TTL), the page says so; the server purges the
  doc 7 days after expiry.
- One answer per link: the first sealed answer sets `answeredAt`; a later different envelope is refused
  (`ALREADY_ANSWERED`); a retry of the same envelope (same item id and ciphertext hash) is a success.

## 2. Firestore (server only; rules deny every client read and write)

`formLinks/{linkId}`:

| field | type | note |
|---|---|---|
| ownerUid | string | |
| tokenHash | string | SHA-256 hex of the token; queried by equality |
| kind | 'custom' \| 'health' | |
| form | PublicFormWire | only for custom; validated strictly (no extra keys: no values, indicators, ranges, results) |
| formVersion | number | health: the published intake form version when made (the page serves the current one) |
| createdAt, expiresAt, purgeAt | Timestamp | expiresAt = createdAt + 30 d; purgeAt = expiresAt + 7 d |
| answeredAt | Timestamp? | set in the submitSealed transaction |
| openedAt | Timestamp? | P6 (D230): set by `getFormLinkContext` on the first opening of a link not answered; a time only; read by the owner with `getFormLinkOpens` |

`inbox/{uid}/items/{itemId}` (InboxItemDoc) gains `formLinkId?: string`; `bookingId` is absent for an item that came
through a form link. Account deletion deletes her form links.

## 3. Functions

Owner (`access: 'owner'`):

- `createFormLink` input `{ linkId: Uuid, form?: PublicFormWire }` (no `form` = the health form). Output
  `{ url, expiresAt }`. Needs her published page (inbox key) → else `NOT_PUBLISHED`; health needs her published intake
  form → else `NOT_FOUND`. A custom form needs an active plan on the server (`PRO_REQUIRED`); the health form never.
  Idempotent per linkId (same owner, same form → same url and expiry; another form under the same id → `CONFLICT`).
  Rate limited per owner. Logs ids only.
- `cancelFormLink` input `{ linkId: Uuid }` → `{ ok: true }`. Deletes her doc; idempotent (absent = ok).

Public (`access: 'token'`):

- `getFormLinkContext` input `{ token }` → `{ professional: { displayName, ... what the page needs for its language },
  inboxKey, expiresAt, answered: boolean, content: { kind: 'custom', form: PublicFormWire } | { kind: 'health',
  formVersion, template } }`. Unknown or cancelled → `NOT_FOUND`; expired → `LINK_EXPIRED`. Rate limited like
  getFormContext.
- `submitSealed` input gains `link?: 'booking' | 'form'` (default 'booking', so old pages keep working). With 'form' the
  token is a form-link token; the envelope kind must be 'form' for a custom link and 'intake' for a health link
  (`KIND_MISMATCH` otherwise). Envelope kind enum gains 'form' (plaintext cap `SIZE.formBytes` = 64 KiB). The item doc
  carries `formLinkId`; no booking, no contact write.
- Push for a new item (`handleInboxItemCreated`): mailboxKind 'form' gives the same generic alert family; the text names
  the event only ("You received an answer"), never the client or the form.

## 4. PublicFormWire (= Swift `PublicForm` JSON)

```json
{ "formID": "UUID", "version": 1, "title": "≤80", "details": "≤400",
  "questions": [ { "id": "UUID", "text": "≤240", "kind": "text|single|multiple|number|yesNo", "isRequired": true,
                   "options": [ { "id": "UUID", "text": "≤120" } ] } ] }
```

≤ 50 questions, ≤ 20 options each (raised by section 8); UUIDs in either case. yes/no carries the fixed option ids
`F0F00000-0000-4000-8000-000000000001` (yes) and `…0002` (no) with empty text: the page says Yes/No in the reader's
language. text and number questions have no options.

## 5. Sealed payloads

AAD and suite as docs/06 section 3 (`bellohub/v1|<kind>|<itemId>|<keyId>`). Padding unit 1 KiB.

- kind **'form'** (her own form):
  `{ schema: 1, linkId, formID, version, localeId, answers: [ { questionID, value } ], submittedAt }` where value is
  `{ "text": "…" }`, `{ "choices": ["optionID", …] }` (single and yes/no: one id) or `{ "number": 3.5 }`. A question
  left blank has no entry. The page never computes or shows points or results.
- kind **'intake'** through a form link: the IntakePayload schema 2 with `bookingId: ""` and `linkId`.

## 6. The app

- `MailboxKind.form`; `MailboxItem.formLinkId`. An item is filed through the link the app made (linkId → client and form
  version); an answer to a link it does not know, or to a version it does not have, waits as unmatched.
- Wave 8: the app keeps the link (`pendingSince`) before it calls `createFormLink`, and tries the same `linkId` again after
  a timeout, a failure or a relaunch, for 24 hours; after that the attempt is cancelled on the server. The server needs
  no change: it was already idempotent per `linkId`.
- `FormResponse` (Models/Forms): client, formID, version, answers (sealed), link id, item id, submittedAt, receivedAt,
  `reviewedAt?` (FORMS-C). `FormLink` (Models/Forms): id, client, form reference (custom formID+version | health), title,
  createdAt, sharedAt, sharedVia, answeredAt, expiresAt. Both in the vault.

## 7. D188 (F1, 2026-12-06): photo and file requests, consents by link

Plan: `docs/plans/forms-documents-2026-12.md` (C, D, G), build order `forms-documents-2026-12-implementation.md` step 1.
The app, the functions and the site hold these shapes; change them together.

### 7.1 Questions that ask for photos or files

`PublicFormWire` questions gain two kinds (raw values stored and published, never renamed):

```json
{ "id": "UUID", "text": "Your face today", "kind": "photo", "isRequired": true, "options": [],
  "photo": { "purpose": "before|progress|after", "count": 1, "showsTips": true, "details": "optional, <= 240 (D199)" } }
{ "id": "UUID", "text": "Recent exams", "kind": "file", "isRequired": false, "options": [], "file": { "count": 1 } }
```

- `photo` rides only on a `photo` question and `file` only on a `file` question; neither has options. Photos 1 to 4,
  files 1 to 3, **at most 10 photos and files per form** (Swift `FormRequestRules`, server `REQUEST`, page
  `REQUEST_LIMITS`). A photo is at most 2048 px and 3 MiB after the page shrinks it (JPEG, location removed); a file is
  a PDF, JPEG, PNG or HEIC of at most 10 MiB.
- An older page drops a kind it does not know; an older app reads an unknown kind as text.

### 7.2 A consent by link

`createFormLink` takes `consent` instead of `form` (never both; Pro like her forms, Q5):

```json
{ "consentID": "UUID", "version": 3, "title": "≤80", "text": "her words, ≤20000", "textHash": "64 hex", "asksSelfie": true }
```

- The words are hers, copied as they are. The app normalizes them once when she saves (line breaks as \n, NFC, edges
  trimmed); `textHash` is SHA-256 of the exact UTF-8 bytes of `text`, lowercase hex (`ConsentTextHash`). The server
  refuses a hash that is not the hash of the text it got, and never cleans the text. Changing the words or the selfie
  choice of a used consent makes a new version.
- The link doc gets `kind: 'consent'`; `getFormLinkContext` serves `content: { kind: 'consent', consent }`.
- Optional `visit: { startsAt, timeZone }` on `createFormLink` (any link): the page says which appointment it is for.
  A time and her zone only, never the client or the service. Served back as `visit`.

### 7.3 Sealed kinds and payloads

| Kind | One per | Plaintext cap (padded) | Padding | Push |
|---|---|---|---|---|
| `formPhoto` | photo | 4 MiB + 64 KiB | 16 KiB | wakes the app only |
| `formFile` | file | 14 MiB | 16 KiB | wakes the app only |
| `consentSignature` | link (one answer) | 640 KiB | 16 KiB | `push.mailbox.signed` ("A client signed a consent") |

Above 200 KiB an envelope is kept in Cloud Storage (`inbox/{uid}/{itemId}.{hash}.json`), like any large envelope;
it is deleted when the app acknowledges the item, when the item expires (30 days) and by the bucket's 31-day rule.

- `formPhoto` / `formFile`: `{ schema: 1, linkId, questionID, index, purpose? (photo), fileName? (file, ≤120),
  contentType ("image/jpeg" for a photo), data (base64), submittedAt }`. Swift `FormItemPayload`.
- `form` gains `items?: [{ itemId, questionID, kind: "photo"|"file" }]` (the item envelopes sent **before** it) and
  `authorization?: { textVersion, agreedAt }` (the box the client ticked, C3). Still schema 1: older apps ignore both.
- `consentSignature`: `{ schema: 1, linkId, consentID, version, textHash, localeId, signedName (≤120),
  guardian?: { name, relation: "mother"|"father"|"otherGuardian" }, signaturePng (base64, ≤64 KiB decoded),
  selfieJpeg? (base64, ≤400 KiB decoded, ≤1024 px), agreedAt, submittedAt }`. For a minor the signer is the guardian
  (`signedName` = `guardian.name`). Swift `ConsentSignaturePayload`; the app files it into a `ConsentRecord` with
  `source: link` (F6).

### 7.4 Link limits (SEC-09)

- A custom link stores `photoSlots` and `fileSlots` from its form's requests (absent when zero) and accepts at most
  that many `formPhoto` / `formFile` envelopes (`RATE_LIMITED` with `maxItems` past them). A kind the form does not
  ask for, and any item on a health or consent link, is `KIND_MISMATCH`.
- Items come before the answer. Once `answeredAt` is set a new item is `ALREADY_ANSWERED`.
- The link keeps `items: { itemId: { kind, ctHash } }`, written in the same transaction as the item: the same
  envelope again is a success, also after the app collected it; two items racing for the last slot cannot both win.
- One answer per link as before (`form`, `intake` or `consentSignature`). `sealedFormLink` is 30 calls an hour per
  link (a full form with retries).

### 7.5 Deleting a client

`deleteClientServerData` takes `formLinkIds` (≤200): the links her app made for the client (only the app knows
whose they are). Each of hers is deleted with every item that came through it and their Storage objects, answered or
not; ids that are not hers are ignored. The output counts `formLinks`. The app's wiring (send the ids when she deletes
a client) is F4's. An account deletion already removes every link and object.

### 7.6 A consent as her document, initials, image use (forms plan P3, D227 to D229)

`PublicConsent` (7.2) gains three optional fields; the app (`PublicConsent`, `FormConsentText`), the functions
(`contracts/forms.ts`, `config/limits.ts` `CONSENT`) and the page (`api/types.ts`, `api/parse.ts`) hold them:

```json
{ "consentID": "UUID", "version": 3, "title": "Chemical peel", "text": "", "textHash": "64 hex", "asksSelfie": false,
  "imageUse": "her own words, <= 500",
  "asksInitials": true,
  "document": { "fileName": "termo-peeling.pdf", "pages": [ { "sha256": "64 hex", "width": 1240, "height": 1600 } ] } }
```

- `text` may be empty only beside a `document`; `asksInitials` rides only on a document; 1 to 10 pages, each a JPEG
  of at most 1600 px and 600 KiB drawn once by the app (no metadata).
- `textHash` covers everything signed (`consentContentHash`, Swift `ConsentTextHash.signed`): with no `imageUse` and
  no `document` it is SHA-256 of `text` (7.2, unchanged); otherwise SHA-256 of `text`, then `"image-use"` and her
  words, then `"page"` and each page's SHA-256 in order, joined by U+001E.
- Pages: `putConsentPages` (owner, API.md 6.8) stores each page once under `consentPages/{uid}/{sha256}.jpg`;
  `createFormLink` refuses a document whose pages it does not have (`NOT_FOUND`); `getConsentPage` (token, API.md 5.21)
  serves one page of an open consent link by its place. A page is her template, not sealed (like her words); it goes
  with her account.
- `consentSignature` (7.3) gains, still schema 1: `initials?: [{ page: 0-9, at: ISO }]` (one per page of the document,
  when it asks for them) and `imageUse?: boolean` (present only when the consent has `imageUse`: true = she ticked it,
  false = she signed without it). An older app ignores both.
- Release order: **functions first, then the page, then the app.** An older page never receives a consent with these
  fields, because only the new app makes one; an older app never sends one.

## 8. Form import fidelity (2026-12-07): sections, inputs, details, photo labels, signature

Plan and criteria: `docs/plans/form-import-fidelity-2026-12.md`. The app (`PublicForm`, `CustomFormRules+Caps`), the
functions (`contracts/forms.ts`, `config/limits.ts`) and the page (`api/parse.ts`, `routes/form/customForm.ts`) hold
these shapes; change them together.

### 8.1 Caps (section 4 and 7.1 as of now)

| | Cap |
|---|---|
| Title / details | 120 / 1000 characters |
| Questions (sections not counted) | 150, each ≤ 500 characters; a `signature` question's words ≤ 4000 |
| Sections / signatures | 60 / 2 |
| Options | 30 per question, ≤ 200 characters |
| Photos per request / files / items per form | 1–6 / 1–3 / 20 |
| Photo label | one per photo, ≤ 60 characters |
| Whole published form | 512 KiB of UTF-8 JSON |
| Sealed `form` answer | 192 KiB (page `PAYLOAD_LIMITS.form`, server `formBytes`) |

The app checks the same caps before it asks for a link (`FormLinkError.needsChanges`, with what to change); a refusal
by the server is `refused` ("the server did not accept this form"), never "try again". A refused call logs the field
paths, never values.

### 8.2 New fields on a published question

```json
{ "id": "UUID", "text": "A. History of your acne", "kind": "section", "isRequired": false, "options": [],
  "section": { "level": 1 } }
{ "id": "UUID", "text": "Your phone", "kind": "text", "isRequired": false, "options": [], "input": "long|date|phone|email" }
{ "id": "UUID", "text": "Did your parents have acne?", "kind": "single", "isRequired": false,
  "options": [ … ], "asksDetails": true }
{ "id": "UUID", "text": "Photos today", "kind": "photo", "isRequired": true, "options": [],
  "photo": { "purpose": "before", "count": 3, "showsTips": true, "labels": ["From the front", "Left side", "Right side"] } }
{ "id": "UUID", "text": "I declare that …", "kind": "signature", "isRequired": true, "options": [] }
```

- `section` (level 1 or 2) is never answered, never required, never counted as a question; the page shows it above
  the questions under it.
- `input` rides only on `text`; absent is one line of text. The answer is text in every case.
- `asksDetails` rides only on a choice (`single`, `multiple`, `yesNo`); the page adds an optional "Details" box.
- `labels` say what each photo shows, at most one per photo.
- `signature`: its `text` is the words signed, verbatim from her document. Her own blocks ("For office use",
  `isForProfessional` in the app) are never published.
- An older page drops a kind it does not know; an older app reads an unknown kind as text.

### 8.3 Sealed `form` answer

```json
{ "questionID": "UUID", "value": { "choices": ["UUID"] }, "details": "≤ 300, optional" }
{ "questionID": "UUID", "value": { "signature": { "name": "≤ 120", "png": "base64 PNG ≤ 64 KiB", "textHash": "64 hex" } } }
```

- Details without a choice travel as `{ "choices": [] }` with `details`: her words reach the professional.
- `textHash` is SHA-256 of the question's text as published (UTF-8, lowercase hex, `ConsentTextHash`); the app shows
  a signature only for the exact words it signed.

## 9. Forms plan P9 (2026-12-10): the sealed prefill (W9, D253) and the time of the answer (W8b, D254)

The app, the functions and the page hold these shapes; change them together. Release order: **functions first, then
the page, then the app** (the strict `createFormLink` schema of an older server refuses `prefill`; an older page
ignores `prefill` and `answeredAt`; an older app never sends a prefill).

### 9.1 A health form link with the previous answers (W9)

A returning client's health form link opens with her last answers already in place, so she changes only what
changed. The answers are clinical (class S, docs/06 section 1): **the server never holds them in the clear and never
holds the key**.

- **Only** a health form link (no `form`, no `consent`), and only when the client has a health form on the iPhone.
- **The key.** 32 random bytes (`SymmetricKey(size: .bits256)`), one per link, never derived from the token or the
  link id. Made when the app keeps the link attempt (before the server hears of it), kept sealed in her vault on the
  link (`FormLink.prefillKey`, a sensitive field), never sent to any server.
- **The plaintext** (UTF-8 JSON): `{ "schema": 1, "linkId", "answers": { <questionKey>: true | false | "words" | ["optionKey", …] },
  "details"?: { <questionKey>: "words" }, "_pad": "…" }`, the answers in the intake payload's own types
  (section 5, docs/06 3.4). Nothing else: no name, no booking, no minor's name. Padded with `_pad` to a multiple of
  1 KiB; at most 32 KiB after padding (`PREFILL.plainBytes`). An app with more leaves the prefill out (the link still
  works, empty).
- **The cipher.** AES-256-GCM (CryptoKit `AES.GCM`, the browser's WebCrypto `AES-GCM`: no new dependency), a
  random 12-byte nonce, AAD = UTF-8 `bellohub/prefill/v1|<linkId>` (lowercase), 16-byte tag. Cross-implementation
  vectors: `web/test/vectors/prefill-v1.json` and `BelloHubTests/Vectors/prefill-v1.json`.
- **On the wire.** `createFormLink` input gains `prefill?: { v: 1, iv: <base64url 12 bytes>, ct: <base64url
  ciphertext || tag> }` (`ct` at most `PREFILL.plainBytes + 16` bytes). Refused (`INVALID_ARGUMENT`) beside a
  `form` or a `consent`. Stored on the link doc as `prefill`, opaque. `isSameFormLink` ignores it: the same link
  asked again keeps the prefill it was first made with (a retry sends another nonce; the key is the same).
- **Served.** `getFormLinkContext` adds `prefill` to a health link's context while the link has no answer.
- **Gone at the answer.** The `submitSealed` transaction that sets `answeredAt` deletes `prefill`; otherwise it goes
  with the link (expired after 30 days, purged 7 days later; an expired link serves nothing).
- **The key travels only in the address's fragment**: the app appends `#k=<base64url 32 bytes>` to the URL the server
  returns, in one place (`FormLinkService.publish`), so every address carries it (Send, share again, the reminder,
  Copy). Browsers never send a fragment to a server (not in the request, not in `Referer`).
- **The page** reads the fragment once when the form link route starts, removes it from the address bar
  (`history.replaceState`, so it never reaches history, bookmarks or a synced tab), keeps the key in memory only,
  and opens the prefill with WebCrypto after the context arrives. It fills the answers whose key the current form still
  asks (the server serves her current health form, which may be a later version) and the choices it still offers;
  anything else is dropped. A missing, wrong or failed key opens the form empty and says nothing. The key never goes to
  `fetch`, an error report, storage or the router; a reload starts empty (like answers typed in memory today).
- **What the server learns**: that a link carries a prefill and its size in 1 KiB steps. Never an answer, never the key.
- **Honest limit** (docs/06 section 10): the full address is a key to her last answers until the link is answered or
  expires. Over WhatsApp the message is end-to-end encrypted; over SMS or a share the carrier or the app that carries
  it could read the address. The prefill is deleted at the answer, lasts at most 30 days, and is never on the server
  in the clear.

### 9.2 The time of the answer (W8b)

- `getFormLinkContext` output gains `answeredAt?: Instant` beside `answered`: the time the one answer arrived
  (`formLinks/{id}.answeredAt`), a time only. The page says "{name} received it on 8 Dec at 9:30" in the reader's
  language and time zone; without it (an older server) the line stays as before.
