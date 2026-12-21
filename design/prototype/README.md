# Canvases and prototypes

Every canvas shown to the owner is kept here, so that one complete prototype, faithful to the app, can be built later
**when the owner orders it** (owner, 2026-12-02). Add a folder `<name>-<yyyy-mm>` and a row with each new canvas.

| Folder | What it shows | Published | Date | State |
|---|---|---|---|---|
| `screens/` + `canvas.json` | The first prototype: every screen of v1 | https://claude.ai/artifact/6AxVJPBEi3zjADm4WGEbHq | 2026-10 | Base of v1 |
| `choices-2026-11/` | Every choice control of the app, one component each | https://claude.ai/artifact/JF1eRPzMqw8EjkSmX4rYSV | 2026-11-28 | Approved, built |
| `welcome-agenda-plan-2026-11/` | Welcome and sign-up, Agenda, empty Clients, Your plan (`project/canvas.json` lists the boards and pages) | https://claude.ai/artifact/Bx7297aE73oAoYDZuTQx4i | 2026-11-28/29 | Approved, built (WELCOME-1, ONB-1, CAL-1, EMPTY-1, PLAN-1) |
| `clientes-2026-11/` | Clients, record, visit, forms | https://claude.ai/artifact/DA3Pcuk6yLE8tmpbXB4oWA | 2026-11-29 | Approved, built |
| `camera-2026-12/` | Camera, before/after photos, posts | https://claude.ai/artifact/6VWPKPKCJcHREze5cKhipr | 2026-12-01 | Approved; built in docs/plans/camera-photos-posts-2026-12.md |
| `forms-2026-12/` | Records and forms, first canvas: the names, a map of 13 paths, 123 screens with a code each, every item of the brief and where it is | https://claude.ai/artifact/US96HuHajRDpxE7EVpLSsZ | 2026-12-02 | Replaced by the proposals of `app/proposals/forms-2026-12/` (Antes / Depois / Quase nunca, 186 drawn screens), built in wave 8 (2026-12) |
| `app/` | **The standard prototype, clickable** (ordered by the owner, 2026-12-02): one phone that answers to taps, with every screen of the app and of the client's web pages (644 screens in the catalog, 466 of them with a real picture until the final capture below; every tap area opens a screen or says what it does; the older codes of a lower part open the same screen at that part). A screen that scrolls in the app scrolls here, to its end (91 so far; the other 112 wait for the final capture below), the app's motion (docs/09-MOTION.md), the iPhone's own screens (SY-01 to SY-22) and the proposals that wait for the owner in the place of the screen they change (switch "App de hoje / Com propostas", hidden when none waits, as now). One command captures and rebuilds it: `scripts/prototype.sh`; `scripts/prototype.sh test` taps everything, scrolls every screen to its end | https://claude.ai/artifact/2Jdm6pvEaSGNKZFTRDGZ57 | 2026-12-02 | Living page; improvements of the app start from it. The canvases above stay as history |
| `app/proposals/onboarding-2026-12/` | **Onboarding: your services** (path 15, codes 15A to 15N, 15BR1 to 15BR9, 15US1 to 15US9), a working flow inside `app/`: where, what she does, her services (six suggestions for each profession), ready; Portuguese · Brazil and English · United States. Texts and lists are in its `data.json`; `flow.py`, `flow.js` and `flow.css` draw it and `check.cjs` walks it | With `app/` until wave 8 | 2026-12-02 | Built in wave 8 (2026-12); the real screens are EN-08 to EN-14 and EN-49 to EN-73 |
| `cores-2026-12/` | Icon colors by area | https://claude.ai/artifact/MEKHPuyQ4PUVCYQXF9Ra3i | 2026-12-03 | Approved, built (D158) |
| `ideias-2026-12/` | Improvement ideas | https://claude.ai/artifact/K7bab1vC1LWcPmT1RJhsj1 | 2026-12-03 | Approved, built (D159, D160) |
| `ficha-2026-12/` | Client record: cover, four tabs, every situation | https://claude.ai/artifact/5XHipG5fNvT9bDvHUBWCPi | 2026-12-03 | Approved, being built (D161) |
| `formularios-2026-12/` | Register, forms and answers, round 1 | https://claude.ai/artifact/QfXbFSipc5gXfS8pSLEuE7 | 2026-12-03 | Replaced by round 2 |
| `inicio-2026-12/` | Home: option C in every situation | https://claude.ai/artifact/AnBqvBT8UrJCEcdZ3U7KyJ | 2026-12-03 | Approved, being built (D162) |
| `formularios-r2-2026-12/` | Register, saved, visit, answers, forms, mist | https://claude.ai/artifact/3xRa64so5vZZo9m8RfeTvk | 2026-12-03 | Approved, planned (D163, D164) |
| `boas-vindas-2026-12/` | Welcome that shows the app in use: the owner's 12 s loop (booking, record, before and after, WhatsApp follow-up; 15 s with the consent), two options (1 stories, 2 the record that builds itself), dark and light, pause, Reduce Motion still | https://claude.ai/artifact/JNMV9pmDcocf4vPm34ed9s | 2026-12-06 | Superseded by `boas-vindas-v2-2026-12/` (option 2 chosen) |
| `boas-vindas-v2-2026-12/` | Welcome loop, option 2 ("the record that builds itself") refined: one continuous 15 s shot in six beats (she books, the form fills the record, consent signed by finger, before/after of an illustrated cheek (freckles and light sun spots, then even skin), follow-up on WhatsApp, the complete record), shared-element morphs, last frame = first; plays at 0.7x by default (0.5x / 0.7x / 1x), caption right under the action and above the mark and headline; controls for play/pause, scrubber, speed, Reduce Motion, Increase Contrast, light/dark, right to left, PT/EN; contrast measured on the worst point; 6 shots in `shots/` | https://claude.ai/artifact/D2TvvyCyUdKHsNigCNxtx2 | 2026-12-06 | Approved 2026-12-07 (D194), built |
| `registrar-compacto-2026-12/` | Register screen, lighter (name and allergy in the bar, saved time as a pill) | in the folder | 2026-12-04 | Approved, built (D172) |
| `saude-resposta-2026-12/` | A health form opens its own answer page | in the folder | 2026-12-04 | Approved, built (D173) |
| `fundo-2026-12/` | Appearance: Mist or Plain, light or dark | in the folder | 2026-12-04 | Approved, built (D174) |
| `ficha-abas-2026-12/` | The record's tabs keep one place | in the folder | 2026-12-04 | Approved, built (D175) |
| `fila-envio-2026-12/` | Send queue at the top of Alerts (artifact EYDXuHBeMnU9gP9bc4ZuGL) | in the folder | 2026-12-04 | Approved, built (D176) |
| `foto-cliente-2026-12/` | The client's own photo after booking | in the folder | 2026-12-04 | Approved, built (D177) |
| `plano-pro-2026-12/` | The Pro screen, v4: one screen, three doors | in the folder | 2026-12-04 | Approved, built (D178) |
| `servicos-2026-12/` | Services by category, options per area or length, and packages, in the app and on the booking page (https://claude.ai/artifact/CdkmyXcCFXv9Qa9TZZ8fy9) | in the folder | 2026-12-05 | Approved, built (D182 to D185) |
| `formularios-refino-2026-12/`, `formularios-fotos-2026-12/`, `documentos-adicionar-2026-12/` | Easier forms; photos and files in forms; the Documents Add sheet | in the folder | 2026-12-05 | Approved, built (D188) |
| `cartao-claro-2026-12/` | The hero card in light mode ("Anoitecer") | in the folder | 2026-12-05 | Approved, built (D192) |
| `formularios-fluxos-2026-12/` | Forms, consents and the client's documents: every screen and path, the flow map and the link lifecycle (80 artboards; docs/plans/forms-flows-build-2026-12.md) | in the folder | 2026-12-08 | Approved, built in the forms phases (D218 onward) |
| `servicos-editor-2026-12/` | Services and the service editor in the new design language | in the folder | 2026-12-10 | Approved, built (D256) |
| `cliente-atendimento-2026-12/` | Client and visit in the new design language (docs/plans/client-visit-canvas-2026-12.md) | in the folder | 2026-12-10 | Approved, built in W3 to W5 |
| `mais-2026-12/` | More in the new design language, with the record setup (docs/plans/more-canvas-2026-12.md) | in the folder | 2026-12-10 | Approved (items 19 to 26 later), built in W3 to W5 (D277, D322 to D326) |
| `aparelhos-chaves-2026-12/` | Multi-device step 6: her keys on a new iPhone, approval from the iPhone she uses, the optional recovery key, Settings › Devices (K1 to K23; docs/plans/multi-device-keys-canvas-2026-12.md) | in the folder | 2026-12-10 | Approved (D340 to D344), built in W6 (D349) |
| `../brand/icon-animation/` | The animated icon and name | https://claude.ai/artifact/EQf1bpcGia1hM9uEcsQGwq | 2026-12-03 | Approved, square letters, same size (D165) |

## The final capture of `app/`

Run it once, when the new app is ready. It holds the Mac-wide xcodebuild lock all the time.

```
scripts/prototype.sh all     # web pages (about 1 min), then every area of the app, then the page
scripts/prototype.sh test    # about 3 min: every tap, every scroll
```

One area at a time: `scripts/prototype.sh app testHome`. Only the screens of that run are replaced. The whole run takes
about 4 h.

| Test | Screens | Minutes |
|---|---|---|
| `testAboutClient` | FC (about the client, remembered lines) | 14, guess |
| `testAccount` | EN (account) | 4, measured |
| `testAlerts` | AL | 8, measured |
| `testAppointments` | AD | 16, measured |
| `testBeforeTheVisit` | IN, AG, AD (what to remember before a visit) | 8, guess |
| `testCalendar` | AG | 9, measured |
| `testCameraAndPosts` | FT | 10, guess |
| `testClientRecord` | FC | 25, guess |
| `testClients` | CL | 12, guess |
| `testEntry` | EN (entry) | 6, guess |
| `testFormAnswers` | FO (answers, remembering), CL | 14, guess |
| `testFormPages` | FO (drafts, page, links, points, test) | 18, guess |
| `testFormSending` | FO (sending, without the plan) | 8, guess |
| `testForms` | FO (library, builder, send) | 6, guess |
| `testHome` | IN | 8, guess |
| `testMoreBookingPage` | MA (booking page) | 10, guess |
| `testMoreBusiness` | MA (business) | 20, guess |
| `testMoreClients` | MA (clients, fields) | 13, guess |
| `testMoreSettings` | MA (settings) | 16, guess |
| `testOtherClients` | CL, FC (other clients) | 3, guess |
| `testSetupServices` | EN (services, the nine lists of two countries) | 14, guess |
| `testVisitForm` | RA | 24, guess |

A guess is the time before the scrolling, times 2 to 3 (what the four measured ones took).

After it: read the warnings of the import and look at every `captures/*.long.jpg` (a warning about pixels on a list with
a hard top bar is not a fault by itself). A screen whose app has more below and that does not scroll here makes the test
fail: capture it again, or write why in `app/still.json` (`{"CODE": "reason"}`). A part that answers nothing is an error
of `build.py`: give it a target under `links` in `app/catalog.json`.

A proposal that was built has the state `no app` in `app/catalog.json` and a `became.json` in its folder: the real screen
of each drawing, or why it has none. Its drawings stay in the repository; the page shows only the iPhone's own screens
(SY-01 to SY-22, 12F) and, while a screen has no picture, its drawing ("desenho, falta a foto").
