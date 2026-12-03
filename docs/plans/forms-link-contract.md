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

≤ 50 questions, ≤ 20 options each; UUIDs in either case. yes/no carries the fixed option ids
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
