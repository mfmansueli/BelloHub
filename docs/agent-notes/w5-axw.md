# w5-axw: accessibility W, the web page and e-mails beyond AA (wave 5, R2)

Branch `flow/w5-axw` from `flow-completeness` (8d6efa86). Plan: docs/plans/wave-5.md row AX-W;
docs/plans/accessibility-excellence.md §2.3 (Reduce Transparency), §2.5 (time pressure, help, readability), §2.6
(2.4.11, 2.4.13), §2.7 (forced colours, Guidepup), §2.8 (e-mails), §4 Web/E-mail, §5 slice W; w3-webcal.md:82,
w4-web.md:87 (WebKit CSP flake).

## Items

| # | Item | Status | Commit | Tests |
|---|---|---|---|---|
| 1 | E-mails: wrapper roles, preheader, dark mode, descriptive links, 14 px, axe on every template in 14 languages | done | (see git log: "AX-W e-mails") | firebase static, unit 1091 (new emailAccessibility.test.ts: 16 templates x 14 locales x 2 variants through axe-core in jsdom) |
| 2 | Web CSS: forced colours, Reduce Transparency scrim, scroll padding under the sticky bar | left | | |
| 3 | Focus ring contrast (3:1 on page, card, well; light, dark, increased) | left | | |
| 4 | One help slot (Message the professional at the end of main) | left | | |
| 5 | Hold line on the time step + the 11-minute test | left | | |
| 6 | Guidepup virtual screen reader on the booking flow | left | | |
| 7 | Readability report (en, en-GB FK grade; pt-BR Flesch) | left | | |
| 8 | WebKit `style-src-elem` CSP timeout on the code step | left | | |

## Decisions

- E-mail preheader: no new copy. The hidden preheader is the message's own first paragraph without the address (what a
  mail app previews anyway), followed by invisible spacers so the preview stops there instead of running into "Where"
  and the button. `EmailText.preheader` is optional, so the copywriter can write a dedicated line per template later
  without code changes.
- E-mail links: in the HTML part an address is never link text. A line holding the personal link becomes the "Change or
  cancel" button; a line holding the booking page (declined, canceled, expired, client canceled) becomes a "Choose a
  time" button (new label `chooseTime`); an address inside a sentence (none in the templates today) gets the label or,
  without one, the host name. The plain-text part keeps every address as it was.
- E-mail dark mode uses the web dark tokens (page = --bg dark #0E0E0E, not a dark ivory): every pair measured at 4.5:1 in
  messaging.test.ts. Light stays inline, so a client that strips the `<style>` block shows the light e-mail, which passes.
- axe on e-mails runs WCAG 2.0-2.2 A/AA plus best-practice with three page-level rules off (region, landmark-one-main,
  page-has-heading-one): the message is one article inside the mail app's own page. Colour contrast is not measurable in
  jsdom; the palettes are measured directly instead.

## Files outside AX-W's set (one line each)

## Keys for the copywriter

- E-mail label `chooseTime` (firebase/functions/src/messaging/emailTemplates.ts, EMAIL_LABELS), new, 12 written +
  en-GB by britishSpelling: en "Choose a time"; pt-BR/pt-PT "Escolher um horário"; es-MX "Elegir un horario"; es "Elegir
  una hora"; it "Scegli un orario"; fr "Choisir un créneau"; de "Termin wählen"; tr "Saat seç"; id "Pilih waktu"; hi
  "समय चुनें"; ar "اختيار موعد" (verbal noun, no gendered command). The button to the booking page in the HTML part.
- E-mail preheaders: optional `preheader` per template, none written (the first paragraph is used). Copywriter's call
  whether any template deserves its own line.
