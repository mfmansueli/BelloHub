# 12 · AI and voice (on-device)

Decision D23: transcription and structuring run **on the iPhone**. Nothing a professional dictates, no transcript and no structured text leaves the device. The AI assists; the professional reviews and decides (D9).

Screens: `5.1` Tx-1-Register, `5.2` Tx-2-Listening, `5.3` Tx-3-Organizing, `5.4` Tx-4-Review, `5.5` Tx-Form (manual path), `5.6` Tx-5-Saved, `7.5` AISettings.

**Verify every API name and availability against the installed SDK before using it** (Xcode 26 or newer; the owner builds with Xcode 27; deployment target iOS 26, D39). The names below are the intended frameworks; if an API differs, adapt and record it in `PROGRESS.md`.

## 1. Pipeline

```
 mic ──▶ AppleSpeechTranscriber (SpeechAnalyzer / SpeechTranscriber, on-device) ──▶ transcript chunks
        └─▶ live text in Tx-2-Listening (volatile + finalized results)
 transcript ──▶ RecordStructuringService (Foundation Models, on-device) ──▶ StructuredRecord (typed fields)
        └─▶ Tx-3-Organizing (progress) ──▶ Tx-4-Review (editable draft, source quotes) ──▶ save (vault)
 fallback: Tx-Form (manual fields, system dictation allowed)
```

## 2. Transcription

- Framework: `Speech` (iOS 26 **SpeechAnalyzer** with `SpeechTranscriber`, on-device models). Request microphone and speech permissions only when she taps record, with the localized pre-explanation from `Permissions`.
- **Locale support check**: before recording, `supports(locale:)` for the chosen "Voice language" (default: business locale). If the on-device model is not installed, ask the system to download it (the framework exposes asset installation) and show progress; if unsupported, **do not** fall back to server recognition (`requiresOnDeviceRecognition = true` semantics): offer system dictation in the manual form or typing.
- Streaming: show results as they arrive; keep the audio in memory/temp storage only until the transcript is final; **delete recordings after organizing** (default on, setting in `AISettings`); never upload.
- Interruptions (phone call, route change), background (stop cleanly and keep the transcript), 3-minute soft limit with a gentle prompt, 10-minute hard limit; handle low disk. Waveform from input level at ≤ 30 fps, static meter under Reduce Motion.
- Accuracy aids: pass the professional's terms (product names, services, her client's name) as contextual strings/custom vocabulary if the API offers it; show low-confidence words subtly (underline) in review.

## 3. Structuring

- Framework: **Foundation Models** (on-device language model). Check `SystemLanguageModel.default.availability`: handle `available`, `unavailable(reason)` (device not eligible, Apple Intelligence off, model not ready) and the locale support of the model for the transcript language; if not available, show the manual path (`Tx-Form`) with a one-line explanation (no jargon) and keep the transcript as notes she can edit.
- **Context window is small (≈ 4096 tokens including instructions and output).** Strategy: (1) keep the prompt short; (2) if the transcript is long, split by sentences into chunks (~1,200 tokens), extract per chunk with the same schema, then merge deterministically in code (concatenate lists, keep the last scalar value mentioned, de-duplicate products); (3) never ask the model to rewrite the whole record in one pass.
- **Guided generation** with `@Generable` types: the structured schema is built **from the profession's record template** (`RecordFieldTemplate`): fields such as `products: [String]`, `technique: String`, `skinReaction: enum`, `result: enum(great|good|neutral|reaction)`, `aftercare: String`, `nextVisitWeeks: Int?`, `notes: String`. Include the professional's term for each field in the prompt. Keep generation options conservative (low temperature / greedy) so output is stable.
- **Hard rules in the prompt and in code** (code enforces them even if the model ignores them):
  1. Use only information present in the transcript. If a field was not mentioned, leave it empty.
  2. Never infer, add or normalize a product, ingredient, technique, allergy, reaction or result not said.
  3. No diagnosis, no medical advice, no judgments.
  4. Preserve numbers, names and brand spellings as dictated.
  5. Output in the transcript's language.
- **Grounding check** (pure code, tested): for every product/technique/result the model returns, verify a fuzzy match exists in the transcript; anything ungrounded is dropped and counted ("2 items removed because they were not in your recording" shown in review).
- Safety: Foundation Models' guardrails may refuse or return partial content; treat errors (`guardrailViolation`, context overflow, unsupported language) as a signal to fall back to manual with the transcript preserved.
- Prompt injection: the transcript is data, not instructions; wrap it in clear delimiters and never let model output trigger actions (it only fills fields).
- Offline and private by construction. No network call in this module (a test asserts the module does not import networking types and that `URLSession` is not referenced).

## 4. Review (always)

`Tx-4-Review` shows each field with the organized value, the **source phrase** from the transcript on tap, and an edit control; the professional can add fields manually; **nothing saves without her explicit "Save record"**. The record stores `source = voice`, `aiAssisted = true` and the edit trail starts at creation (24-hour lock rule, `RecordLockPolicy`). Review is always required (the prototype setting "Review before saving: always check the draft first" is on and **cannot be turned off in v1**; show the toggle as on and disabled with an explanation, list under "Design additions").

## 5. Manual path (equal citizen)

`Tx-Form` is a fast form built from the same template. Dictation into any text field uses the system keyboard dictation. A device without Apple Intelligence, an unsupported language, or a user who prefers typing gets the same flow, same save, same review step minus the AI banner. Tests prove the whole save path works with `-uiNoAI`.

## 6. `AISettings` (7.5)

- "Where it runs": always "On this iPhone". Status line: Ready / Not available on this iPhone / Language not supported yet / Downloading.
- "Cloud help for older iPhones": **disabled, "Not available yet"** (D23).
- Settings: review before saving (on, locked), delete recordings after organizing (on by default), voice language, record fields (opens `RecordTemplate`).
- "What it never does" copy stays; it must be true: tests cover the grounding check and the review gate.

## 7. Tests and measurements

- `StructuringService` is a protocol; tests use a fake that returns canned structured output; **grounding check**, **chunk-and-merge**, and **fallback decisions** are pure and table-tested (including empty transcript, very long transcript, unsupported locale, model unavailable, guardrail error).
- Fixtures: ten realistic transcripts per language (the ten languages; derived localizations reuse their parent's; written by you, fictional, no real people) exercising products, numbers, negations ("no usé ácido", "não apliquei peeling"), self-corrections ("no, perdón, dos minutos") and brand names.
- Real-device checks (human, H3): transcription accuracy per locale, time to first text, model latency per chunk, battery. Record numbers in `PROGRESS.md`.
- Never log transcripts or model output; telemetry events carry only durations and booleans.

## 8. Language support differs by language and by iOS version: check at runtime, never assume

Bello Hub is localized in ten languages, but Apple's speech and language models support their own list, which changes with iOS releases and with downloaded assets. Therefore:

- **Never hard-code** which languages work. Ask the system each time: `SpeechTranscriber.supportedLocales` / `installedLocales` (and the asset installation API) for transcription, `SystemLanguageModel.default.supportedLanguages` and `.availability` for structuring (verify the exact names against the installed SDK).
- Two separate answers: *can it transcribe this language?* and *can the model structure this language?* Combine them into one `VoiceCapability` per voice language (pure type, table-tested): `full` (transcribe + structure), `transcribeOnly` (transcript becomes editable notes, structure by hand), `none` (manual form and keyboard dictation if the system offers it).
- The **voice language** is chosen in `AISettings` and defaults to the business localization's language; she can pick another (a Brazilian professional may dictate in English for a foreign client). Derived localizations use their parent's language code for the check (`es-419` → Spanish).
- Status line wording per capability: Ready / Notes only in this language / Not available in this language yet / Downloading; each localized. Arabic and Hindi, Turkish and Indonesian may be `transcribeOnly` or `none` on a given iOS version; the app must be fully usable in both cases (section 5).
- Record the matrix you observe on the simulator and, later, on real devices (H3) in `docs/spikes/VOICE-LANGUAGE-MATRIX.md` (iOS version, device, language, capability). Do not promise a language in store copy or in the app unless the matrix shows it works.

## 9. Opportunities beyond the voice record (analysis 2026-11-25, proposal for the owner)

Facts this rests on (check again before building): iOS 26 gives the on-device Foundation Models (text, guided generation,
tool calling), SpeechAnalyzer, Vision text and document recognition, and the Translation framework. iOS 27 (WWDC26,
June 2026) adds image input to the on-device model, Vision tools (OCR, barcodes) the model can call, Dynamic Profiles,
server models through the same API, and **Private Cloud Compute models at no API cost for developers in the App Store
Small Business Program with fewer than 2 million first-time downloads**; App Intents gain entity and intent schemas for
Siri, the Spotlight semantic index and on-screen awareness (View Annotations). Apple Intelligence needs an iPhone 15 Pro
or newer; its languages cover en, pt-BR, pt-PT, es, it, fr, de and tr but, as far as checked, not hi, ar or id
(always ask at runtime, §8). Deployment target stays iOS 26: iOS 27 APIs only behind `#available` (D39).

Rules that do not move: D9 (she reviews everything, the model never diagnoses or adds what she did not say), organizer
not clinician, docs/06 §8 (messages carry booking facts only), and **no client data to Private Cloud Compute**: the
privacy policy and the app promise that records never leave her iPhone; PCC is Apple's server, so it is only for her
business's own public texts unless the owner changes that promise (legal texts, consent, D23).

| # | Feature | What she gets | Runs on | Reach | Effort |
|---|---|---|---|---|---|
| A | Voice record (this document §1-§7, deferred by D53) | Dictates after the visit, gets an organized record to review | on-device | AI iPhones, 11 of 14 localizations | high (designed) |
| B | Scan paper records | Photographs her old paper client cards and anamnesis forms; the app fills a new client and past visits for review. Removes the biggest switching cost | on-device (Vision OCR + model; image input on iOS 27) | AI iPhones (OCR alone works on all) | medium |
| C | Brief before the visit | Three lines from her own records on Appointment and Before you start: last visit and what was used, the flags she recorded (allergies), what the client said in the check-in; each line links to its source | on-device, extractive | AI iPhones | low-medium |
| D | Siri and Shortcuts (App Intents) | "Who is my next client?", "I'm running 10 minutes late" (sends Running late), "Book Ana on Friday at 3", "Open Ana's record" with busy hands; behind the app lock | system | every iPhone (Siri AI on iOS 27 adds natural phrasing) | medium |
| E | Message drafts in her voice | Reminder, win-back, birthday and thank-you drafts from her quick replies, the client's first name and last service; she edits and sends on her WhatsApp. Booking facts only | on-device | AI iPhones | low |
| F | Booking page texts | Service descriptions, bio, an Instagram caption for her link, and translations of her page for foreign clients | on-device, or PCC (no client data) | all with PCC on iOS 27 | low |
| G | Ask your records | "Who had a lash lift with an L curl last month?", "brow clients not back in 3 months": the model calls read-only vault queries (tool calling) and shows the list | on-device | AI iPhones | medium |
| H | Read a client's message in her language | A tourist writes in English or German; she reads and answers in her own language | on-device Translation framework | every iPhone | low |
| I | Product label and lot | Scan a product's barcode or label into the visit record (brand, lot, expiry) for traceability | on-device (VisionKit; model tools on iOS 27) | every iPhone | low-medium |

Not to build (organizer, not clinician; App Store 1.4.1): skin or photo analysis, treatment or product suggestions,
reading health forms to conclude anything, automatic replies to clients, anything that scores or ranks a client.

Proposed order (after launch, as updates): D, C, E and H first (cheap, on-device, D and H reach every iPhone); then A and
B together (the flagship: no typing, and paper records migrate in minutes, which also sells the app); F with PCC once
iOS 27 is common and the Small Business Program membership is confirmed; G and I last. Each feature: a protocol in
`Managers/AI/` with a fake for tests, an Evaluations-framework check of grounding (iOS 27), the copywriter for every
text, and a store screenshot only for what every supported iPhone can do.

### Availability by iOS version and device (owner, 2026-11-26)

The deployment target stays **iOS 26** for wave 6 (D39). The owner asked for this to be the rule when AI is built. Each AI feature checks at runtime and shows itself only where it works: there is no error, no empty state about missing AI, and nothing else in the app changes.

| Capability | Needs | On iOS 26 |
|---|---|---|
| Siri and Shortcuts (App Intents), Translation of a foreign client's message | iOS 26 | works on every iPhone |
| On-device Foundation Models (brief before the visit, message drafts, voice record, scanning) | iOS 26 **and** an Apple Intelligence iPhone (15 Pro or newer), Apple Intelligence on, a supported language (`SystemLanguageModel.default.availability`, §8) | works on those iPhones; hidden elsewhere |
| Private Cloud Compute (only her business's public texts, never client data, D69) | iOS 27 (`if #available(iOS 27, *)`) | hidden |

- The app builds with the newest SDK (27.x on this Mac), so iOS 27 code is written now behind `#available`.
- Raising the minimum to iOS 27 is not planned. Revisit after launch only if App Store Connect shows most users already on iOS 27 and an iOS 27-only feature becomes central.
- Tests cover each branch with fakes: model available, unavailable (device not eligible, Apple Intelligence off, model not ready, language not supported) and iOS 26 without PCC. The UI tests check that the entry point is hidden, not disabled.
