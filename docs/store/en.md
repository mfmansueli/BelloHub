# App Store metadata: English (U.S.) (`en`)

App Store Connect localization: **English (U.S.)**. Markets: United States (wave 1, D65); fallback for every storefront without its own localization. This is the master of every other file.
Rewritten for 1.0 on 2026-12-11 by bellohub-marketing-writer (branch copy/track-masters) for the build that closes the master build plan (docs/plans/master-build-plan-2026-12.md, W8).
State: `needs_review` (D41). **Paste it only when the W8 release candidate is the build under review:** several claims rest on tracks not built yet (claim table at the end of this file). Terms follow `docs/strings/glossary.csv` and docs/07 §4; screen names are the app's own (`Localizable.xcstrings`). Counts are Unicode characters, computed by script; recount if you edit.

| Field | Text | Length |
|---|---|---|
| Name | Bello Hub: Bookings & Clients | 29 / 30 |
| Subtitle | Calendar, records & consents | 28 / 30 |
| Keywords | esthetician,salon,nail,lash,brow,barber,tattoo,PMU,facial,massage,appointment,intake,form,waitlist | 98 / 100 |
| Promotional text | “Any openings tomorrow?” Now you just send your link. Clients book in any browser and fill in their health form; every record stays private on your iPhone. | 155 / 170 |

## Description (3398 / 4000)

```text
You're not alone anymore. Bello Hub, with you every step of the way.

“Any openings tomorrow?” comes in while your hands are busy. A regular mentions an allergy you'll need to remember in six weeks. Bello Hub answers the first with your booking link and puts the second in front of you at the next visit.

For independent beauty and aesthetics pros: estheticians, hair stylists, nail, lash and brow artists, makeup artists, barbers, tattoo and PMU artists, massage therapists.

YOUR DAY AT A GLANCE
• Today's visits, requests to answer and reminders to send, on Home
• Day and week views with your open slots; hours, breaks and days off set once
• To send: reminders, aftercare, a “how did it go?” and birthdays, each when it's due. A tap opens that client's chat with the text written, and you send it
• Your visits in Apple Calendar too, names hidden if you like

A BOOKING LINK THAT WORKS WHILE YOU DO
• Clients book from your link in any browser: no app, no password
• Your services by category, with options and packages; for home visits, the address comes with the booking
• Instant booking or your approval, with your own cancellation rules
• Confirmation by email, and a reminder the day before
• A waitlist for freed times, and no-show protection with a limit you set
• See your whole page before it goes online, then share the link or its QR code

A RECORD THAT REMEMBERS EVERY CLIENT
• Before you start: what you noted, like an allergy, and the last visit, on one screen
• Visit history, notes, habits and treatment plans
• Before and after photos kept with the visit, not in your camera roll
• Turn a before and after into a post (side by side, carousel, progress or story) with your name and handle, then save or share it
• Follow-ups by service interval, and the clients who haven't returned
• Import from your contacts or a spreadsheet; export a record as a PDF, or all your data

FORMS AND CONSENTS
• Health forms filled in before the visit, arriving sealed on your iPhone
• With Bello Hub Pro, your own forms and consents: from scratch, from a template or from your paper form, which your iPhone reads for you to check
• With Pro, clients sign your consents by link or right on your iPhone; you keep the signed PDF to share or print

PRIVATE BY DESIGN
• Your records stay on your iPhone and in your iCloud, encrypted by the app, and open on a new iPhone with the same Apple Account
• Health forms are sealed in your client's browser: Bello Hub can't read them
• Face ID lock; the lock screen never shows a client's name
• No ads, no tracking, no analytics
• Bello Hub organizes what you record. It never gives medical advice

BELLO HUB PRO
Pro gives you unlimited clients, online booking for new clients day and night, and your own forms and consents. The health form is always free.
Your first 10 client registrations are free; deleted clients still count. After that, Bello Hub Pro, monthly or yearly, removes the limit, and nothing you already have is ever locked. Payment is charged to your Apple Account when you confirm the purchase. The subscription renews automatically unless you turn it off at least 24 hours before the end of the current period. Manage or cancel it in your App Store account settings.

Help: https://bellohub.app/help
Accessibility: https://bellohub.app/accessibility
Terms of Use: https://bellohub.app/terms
Privacy Policy: https://bellohub.app/privacy
```

## What's new in 1.0 (315 / 4000)

App Store Connect does not ask for release notes on a first version; keep this for the first update's notes or the launch e-mail.

```text
Welcome to Bello Hub. This first version brings your calendar, a booking link your clients use in any browser, reminders ready to send, a private record of every client with before and after photos, forms and consents your clients fill in and sign, and Bello Hub Pro once your 10 free client registrations are used.
```

## TestFlight: what to test (1686 / 4000)

> Kept from ST-01 (2026-11-27), not part of the listing. Step 6 still says More › Integrations, which track E removes (W5): refresh this block on the release candidate with the release checklist (W8, R2-07).

```text
Thank you for testing Bello Hub. Please try these in order, and tell us where you hesitated or what you expected instead:

1. Sign in with Apple and finish the setup: what you do, your region, services and hours.
2. In More > Booking page, choose your address and go online. Open your link (bellohub.app/your-name) in Safari or on another phone and book as a client: an email code comes first, then the confirmation.
3. In Alerts, approve or decline a booking request. Try a reschedule request and the waitlist.
4. Add a client by hand or from your contacts. From their profile, send the health form, fill it in as the client and watch it arrive in Alerts.
5. Open the visit: check Before you start, take before and after photos and save the record. Mark it completed, then tap Undo.
6. Turn on the Face ID lock in More > Privacy and security, and Apple Calendar in More > Integrations.
7. Have a second iPhone with the same Apple Account? Sign in to Bello Hub on it and check that your clients are there.
8. After your 10th client, subscribe to Bello Hub Pro with your Sandbox account (TestFlight purchases are not charged).
9. If you use VoiceOver, Voice Control or large text, run a normal day with it and tell us what got in your way.
10. When you're done, More > Account > Delete account removes your account and its server data.

Good to know about this build:
• Sign-in is with Apple only.
• Your records stay on this iPhone and in your iCloud, encrypted by the app.
• Messages open WhatsApp or Messages with the text ready; you send them yourself.
• Voice notes and AI are not in this version.
• Booking emails come from agenda@mail.bellohub.app. If one doesn't arrive, tell us.
```

## Bello Hub Pro (subscription localization)

No free trial and no introductory offer (D33, D42): the first 10 client registrations are free, then the plan.

| Field | Text | Length |
|---|---|---|
| Group display name | Bello Hub Pro | 13 / 30 |
| Monthly: display name | Monthly | 7 / 30 |
| Yearly: display name | Yearly | 6 / 30 |
| Description (both plans) | Unlimited client registrations | 30 / 45 |

> Live in App Store Connect since 2026-11-25. Pro now also opens her own forms and consents (D121, D178); a new description waits for the owner (README, "1.0 listing").

## Screenshot captions (1.0)

One line over each screenshot, in this order. What each screen shows, and the captures still to add, are in `README.md` "Screenshots for 1.0".

| # | Screen | Caption | Length |
|---|---|---|---|
| 1 | booking-page | “Any openings tomorrow?” Send your link. | 40 |
| 2 | booking-request | Bookings come in at any hour. You decide. | 41 |
| 3 | home | Your day at a glance | 20 |
| 4 | before-you-start | What you noted, before you start | 32 |
| 5 | client-profile | Remember every client | 21 |
| 6 | send-queue | Reminders written. You just tap send. | 37 |
| 7 | consent-sign | Consents signed by link or right here | 37 |
| 8 | post-editor | Before and after, ready to post | 31 |
| 9 | calendar | Every appointment, every open slot | 34 |
| 10 | privacy | Your records stay on your iPhone | 32 |

## Claims and where they rest (1.0)

Every claim of the listing, with the decision or track it rests on. "Built" means in main on 2026-12-11; the rest is in the master build plan and must be in the W8 release candidate before the listing is pasted (R2-07 ticks this table).

| Claim | Rests on | State on 2026-12-11 |
|---|---|---|
| Clients book from her link in any browser, no app or password; e-mail confirmation and a reminder the day before | D31, D46, D62 (4) | Built |
| Instant booking or her approval; cancellation and no-show rules; waitlist | D42 (8), booking settings | Built; the two policies become one screen in track A (W3) |
| Services by category, with options and packages | D182, D183, D184 | Services build (W0) |
| Home visits: the address comes with the booking | D236 | Built (forms release) |
| See the whole page before it goes online; link and QR code | Booking page proposal B, BB11 | Track A + its preview server/web (W3): not built |
| Home: today's visits, requests, what's left to send; day and week views; hours set once | Home, Calendar | Built; Home card refined in C2 (W4) |
| To send: reminders, aftercare, "how did it go?" next day, birthdays; a tap opens that client's chat with the text ready | D176, D179 | Built. This is the message, not the client check-in page (CV-LK1, track F), which the listing does not claim |
| Visits in Apple Calendar, names hidden if she likes | Integrations | Built; moves to its own row in track E (W5) |
| Before you start: what she noted (an allergy), the last visit | D247 | Built; one card in C2 (W4) |
| History, notes, treatment plans, follow-ups; photos kept with the visit, not in the camera roll | Records, D143m | Built |
| A post from a before and after (side by side, carousel, progress, story), her name and @, save to Photos or share | D143j, D143k, D143n, D143o, D143p | Built; free (no plan rule in Shared/PhotoPost) |
| Import from contacts or a spreadsheet; export a record as PDF, or all her data | Import, export | Built |
| Health form filled in before the visit, sealed; free | D21, D121 | Built |
| Her own forms and consents with Pro: from scratch, a template or her paper form read on the iPhone, every question checked by her | D121, D188, D189, D197, D225 | Built (forms release); "read on the iPhone" is the claim, never "AI" |
| Clients fill in and sign by link or on her iPhone; the signed PDF shared or printed (Pro: D242) | D191, D240, D241, D242, D249 | Built; fix batch W1 (#3, the signed PDF in dark mode) |
| Records on her iPhone and in her iCloud, encrypted by the app; a new iPhone with the same Apple Account opens them | D63, D102, docs/06 §12 | Built; W6 adds approving a device, not claimed |
| Health forms sealed in the client's browser: Bello Hub can't read them | D21, docs/06 §12 | Built |
| Face ID lock; the lock screen never shows a client's name | D67 and the generic push text rule (docs/06), AppLockService | Built |
| No ads, no tracking, no analytics | PrivacyInfo.xcprivacy, app-privacy.md | Built |
| First 10 client registrations free, deleted clients count, nothing locked; Pro: unlimited clients, online booking for new clients, her own forms and consents; the health form always free | D42, D61, D121, D178 | Built |

Not claimed, on purpose: voice notes, dictation, AI (D53, D69); a health-form link with earlier answers (D253, not decided); the client check-in and "my data" pages (track F); approving a new device (W6); prices, dates, any health effect.
