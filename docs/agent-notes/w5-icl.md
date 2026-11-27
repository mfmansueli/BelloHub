# w5-icl: texts for iCloud sync on at launch (D102)

Branch `flow/w5-icl` from `flow-completeness` fd8b334b. Texts only, outside the app's String Catalog; the sync itself
and the in-app strings (`privacy.where.icloud`, `help.topic.whereData`, Sync status) are slice w5-lp8. Nothing pushed,
deployed or published; the Appolium Labs site was only read (to build the /bello patch from its current texts).

## Status

| Item | State | Commit |
|---|---|---|
| Legal `2026-12` in 14 localizations, README facts item 2, STATUS, EUROPE, bundled copies | done | db2a3984 |
| 13 store files, app-privacy.md, PrivacyInfo comment, store README, MARKETING /bello patch, web help | done | c7183933 |
| check-legal-status, sync/check-legal-resources, check-privacy, check-strings --final, test-web.sh quick | green | |

No String Catalog key was added, changed or removed. No screen changed, so no UI test was run.

## The facts the texts rest on (checked in the code)

- The vault is one SwiftData table (`VaultSchemaV1.VaultItem`): `plain` (non-sensitive JSON: names, contacts, visit
  times) and `sealed` / `thumbnail` / `blob` (AES-GCM with the vault key from her iCloud Keychain). With CloudKit on,
  both go to her private database `iCloud.com.bellohub`: the sealed parts are out of Apple's reach, the plain part has
  Apple's standard iCloud protection (end-to-end only with Advanced Data Protection).
- Sync needs her iCloud: `SyncStatus.iCloudUnavailable` = "not signed in to iCloud, or iCloud Drive is off for the app".
  There is no in-app switch, so the texts say "while she uses iCloud on the iPhone", never "if she turns on sync".
- So the texts never say Apple cannot read the iCloud copy (docs/06 section 12: "say encrypted"); they say the
  sensitive parts stay encrypted by the app. The task's "Apple cannot read them / end-to-end" was not written as a claim.

## English master (legal), adapted natively in each localization

- Privacy policy 2/A2: "While the professional uses iCloud on the iPhone, the records also sync to the professional's
  private iCloud (Apple's CloudKit), with the sensitive parts still encrypted by the app, so a new iPhone signed in to
  the same Apple Account gets them back. The encrypted records are also part of the professional's own iPhone backup
  (...)." ("that is how they reach a new iPhone" dropped: the backup is no longer the only way.)
- Privacy 7/A7: "The professional's iCloud (where the records sync), iCloud Keychain and iPhone backups are the
  professional's own Apple services." Privacy 9/A9: "on the iPhone and in iCloud".
- Terms 2/A2: "...; while you use iCloud on your iPhone, they also sync to your private iCloud." / "A new iPhone with
  the same Apple Account and iCloud Keychain gets the records back from iCloud, or opens them restored from your
  backup." / "With neither iCloud sync nor a backup of your iPhone, or without both iCloud Keychain and the backup key,
  we cannot recover your records for you." Terms 5/A5: "It stays on your iPhone (and in your private iCloud, if you use
  it), encrypted." Terms 11/A11 (liability): "losing your iPhone with neither iCloud sync nor a backup".
- Data requests, "What this page is": "on {{PROFESSIONAL_NAME}}'s iPhone and iCloud".

Language notes: de and id keep *Sie* / *Anda* (LEGAL-REG); tr puts no suffix on a placeholder ("kendi iPhone'unda ve
iCloud'unda"); ar speaks neutrally in the terms ("وعند استخدام iCloud على الجهاز", no gendered verb); pt-PT writes
"em iCloud" without article, "no iCloud de" with a possessor; es-MX/es-419 *respaldo*, es *copia de seguridad*.

## Per file

- `legal/privacy-policy/*/2026-12.md` (14, edited in place: unpublished): sections 2, 7, 9.
- `legal/terms-dpa/*/2026-12.md`: edited in es, pt-PT, tr; **created** from `2026-11` in en, en-GB, pt-BR, es-MX,
  es-419, it, fr, de, id, hi, ar (only the version line and sections 2, 5, 11 differ).
- `legal/data-requests/*/2026-12.md`: edited in es-MX, id; created from `2026-11` in the other 12 (D100 rule: a new
  version only where the text changed). It does not say "no iCloud copy", but it tells the client where her data is,
  so it names the iCloud copy (w5-lg1 listed it).
- `legal/README.md` facts item 2 (sync on, the plain/sealed split, "never claim Apple cannot read it"), facts sheet
  version 2026-12; `legal/STATUS.md` (ICL paragraph, table regenerated); `legal/EUROPE.md` part A.
- `BelloHub/Resources/Legal/` synced (28 files: 14 privacy and 3 terms changed, 11 terms new).
- `docs/store/<13>.md`: the "Now/Then" sentences of w5-st1 §3 (description privacy bullet, TestFlight "good to know"),
  new TestFlight step 7 ("Have a second iPhone with the same Apple Account? Sign in to Bello Hub on it and check that
  your clients are there.", adapted), steps renumbered to 10, header state line, counts recomputed (description en 3082
  ... fr 3655, all under 4000; TestFlight under 2000). **pt-BR** opens with "Você não está mais sozinha. Bello Hub, com
  você em cada etapa." (D105a).
- `docs/store/app-privacy.md`: header, section 1 Health, section 2 Photos, section 5 rewritten as the record of the
  change (answers unchanged, the Apple-reach limit stated). `PrivacyInfo.xcprivacy` comment only.
- `docs/store/README.md`: copy rule, open item 3, TestFlight items 2 (schema to Production before the archive) and 6,
  Release readiness intro and section 1, App Review notes ("sync to the user's own private iCloud (CloudKit private
  database), with health details encrypted by the app. Bello Hub's servers never hold them.").
- `docs/MARKETING.md`: `f2_p` and `a4` in all 14 patch blocks (built from the site's current text, only the iCloud
  sentences changed; marked launch-day keys, D80), claims line, pt-BR store exception (D105a) in "Where to use them"
  and "In the store drafts".
- `web/src/i18n/*.json` `info.help.records.a` (Help page, "Where are my clients' records kept?"): en "On your iPhone
  and in your own iCloud, encrypted, and in your iPhone's own backup; health details are sealed so only you can read
  them. A new iPhone with the same Apple Account gets them back. Bello Hub keeps no copy, ..."; 12 written, es-419 and
  en-GB derived.

## Decisions (small, reversible)

- **ICL-1** "While she uses iCloud on the iPhone", not "if she turns on iCloud sync": there is no app switch; sync
  depends on her iCloud account and the app's iCloud setting.
- **ICL-2** No claim that Apple cannot read the iCloud copy; "the sensitive parts still encrypted by the app" in legal,
  "health details are sealed" on the web help.
- **ICL-3** Still version `2026-12` (unpublished), no `2026-12-2`. Terms and data requests got a `2026-12` in every
  localization, so the app's accepted terms version becomes `2026-12` everywhere.
- **ICL-4** The /bello `f2_p` / `a4` go with the launch-day keys, not with the language fixes applied now (D105b): the
  live page's "no copy in iCloud" stays true until the LP-08 build is on the App Store.
- **ICL-5** The web help answer changes now (deploy with the next dev hosting deploy): the app is not public yet, and
  the help page is for the build that ships.

## Open questions and flags (not decided here)

1. **For w5-lp8 / coordinator (privacy, important):** `AccountService.eraseWorkspaceOnThisIPhone` (D-B, another Apple
   ID's workspace left on this iPhone) calls `wipeEverything()` = `modelContext.delete(model: VaultItem.self)`. With
   CloudKit on, if the iPhone is signed in to that other person's iCloud, the deletion could sync and erase their
   records on their other devices. The reverse risk for account deletion: if a batch delete is not mirrored to CloudKit,
   her iCloud copy survives "Delete account". The web help `info.help.delete.a` ("Your clients and records leave your
   iPhone") and the privacy policy were left as they are until lp8 confirms what happens to the iCloud copy on each
   path; then the help line becomes "leave your iPhone and your iCloud" (or says what remains).
2. **Store claim scope (marketing writer / owner):** "Your records stay on your iPhone and in your iCloud, encrypted by
   the app" (w5-st1 sentences, kept) and the /bello "sealed by the app" cover the whole record, while only the sensitive
   parts are app-encrypted (names and visit times are in plain JSON under Apple's iCloud protection). The same scope was
   claimed for the iPhone before sync; with an iCloud copy it matters more. Safer wording, if wanted: "Your records stay
   on your iPhone and in your iCloud; health details are encrypted by the app".
3. **Lawyer:** whether Apple, as the professional's own iCloud provider holding her clients' records, must be named as
   a recipient in the client-facing texts beyond privacy 7/A7 and data requests (GDPR art. 13/14; KVKK; LGPD).
4. **Texts ahead of the code:** legal, store, web and App Review texts now say sync is on. They are true only with the
   LP-08 build; merge with or after w5-lp8, and paste the store texts only for that build (docs/store/README item 3).
5. Not in scope here: the operator's postal address (D105d) for `Config/Legal/operator.json` and the Impressum; still
   "Italia" in this branch.

## Keys for the copywriter

None in the String Catalog. Texts to review at round end: the legal sentences above (D41 drafts), the 13 store
TestFlight step 7 lines, the 14 /bello `f2_p` / `a4`, the 12 web `info.help.records.a`.
