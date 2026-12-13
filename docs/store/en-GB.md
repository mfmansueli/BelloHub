# App Store metadata: English (U.K.) (`en-GB`)

App Store Connect localization: **English (U.K.)**. Markets: United Kingdom, Ireland, Australia, New Zealand, South Africa (wave 1, D65).
Rewritten for 1.0 on 2026-12-11 by bellohub-marketing-writer (branch copy/track-masters) for the build that closes the master build plan (docs/plans/master-build-plan-2026-12.md, W8). Adapted from the English master (`en.md`): same idea, claims and order, in this market's words.
State: `needs_review` (D41). **Paste it only when the W8 release candidate is the build under review:** several claims rest on tracks not built yet (claim table in `en.md`). Terms follow `docs/strings/glossary.csv` and docs/07 §4; screen names are the app's own (`Localizable.xcstrings`). Counts are Unicode characters, computed by script; recount if you edit.

| Field | Text | Length |
|---|---|---|
| Name | Bello Hub: Bookings & Clients | 29 / 30 |
| Subtitle | Diary, records & consents | 25 / 30 |
| Keywords | beauty therapist,salon,nail,lash,brow,barber,tattoo,PMU,facial,massage,appointment,consultation,form | 100 / 100 |
| Promotional text | “Have you got anything tomorrow?” Now you just send your link. Clients book in any browser and fill in their health form; every record stays private on your iPhone. | 164 / 170 |

## Description (3517 / 4000)

```text
You're not alone any more. Bello Hub, with you every step of the way.

“Have you got anything tomorrow?” comes in while your hands are full. A regular mentions an allergy you'll need to remember in six weeks. Bello Hub answers the first with your booking link and puts the second in front of you at the next appointment.

For independent beauty and aesthetics professionals: beauty therapists, hairdressers, nail techs, lash and brow artists, make-up artists, barbers, tattoo and PMU artists, massage therapists. In a salon, a room of your own or mobile.

YOUR DAY AT A GLANCE
• Today's appointments, requests to answer and reminders to send, on Home
• Day and week views with your open slots; hours, breaks and days off set once
• To send: reminders, aftercare, a “how did it go?” and birthdays, each when it's due. A tap opens that client's chat with the text written, and you send it
• Your appointments in Apple Calendar too, names hidden if you like

A BOOKING LINK THAT WORKS WHILE YOU DO
• Clients book from your link in any browser: no app, no password
• Your services by category, with options and packages; for home visits, the address comes with the booking
• Instant booking or your approval, with your own cancellation rules
• Confirmation by email, and a reminder the day before
• A waiting list for freed times, and no-show protection with a limit you set
• See your whole page before it goes live, then share the link or its QR code

A RECORD THAT REMEMBERS EVERY CLIENT
• Before you start: what you noted, like an allergy, and the last appointment, on one screen
• Appointment history, notes, habits and treatment plans
• Before and after photos kept with the appointment, not in your camera roll
• Turn a before and after into a post (side by side, carousel, progress or story) with your name and handle, then save or share it
• Follow-ups by treatment interval, and the clients who haven't come back
• Import from your contacts or a spreadsheet; export a record as a PDF, or all your data

FORMS AND CONSENTS
• Health forms filled in before the appointment, arriving sealed on your iPhone
• With Bello Hub Pro, your own forms and consents: from scratch, from a template or from your paper form, which your iPhone reads for you to check
• With Pro, clients sign your consents by link or right on your iPhone; you keep the signed PDF to share or print

PRIVATE BY DESIGN
• Your records stay on your iPhone and in your iCloud, encrypted by the app, and open on a new iPhone with the same Apple Account
• Health forms are sealed in your client's browser: Bello Hub can't read them
• Face ID lock; the lock screen never shows a client's name
• No ads, no tracking, no analytics
• Bello Hub organises what you record. It never gives medical advice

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
Welcome to Bello Hub. This first version brings your diary, a booking link your clients use in any browser, reminders ready to send, a private record of every client with before and after photos, forms and consents your clients fill in and sign, and Bello Hub Pro once your 10 free client registrations are used up.
```

## TestFlight: what to test (1700 / 4000)

> Kept from ST-01 (2026-11-27), not part of the listing. Step 6 still says More › Integrations, which track E removes (W5): refresh this block on the release candidate with the release checklist (W8, R2-07).

```text
Thank you for testing Bello Hub. Please try these in order, and tell us where you hesitated or what you expected instead:

1. Sign in with Apple and finish the set-up: what you do, your region, services and hours.
2. In More > Booking page, choose your address and go online. Open your link (bellohub.app/your-name) in Safari or on another phone and book as a client: an email code comes first, then the confirmation.
3. In Alerts, approve or decline a booking request. Try a reschedule request and the waiting list.
4. Add a client by hand or from your contacts. From their profile, send the health form, fill it in as the client and watch it arrive in Alerts.
5. Open the appointment: check Before you start, take before and after photos and save the record. Mark it completed, then tap Undo.
6. Turn on the Face ID lock in More > Privacy and security, and Apple Calendar in More > Integrations.
7. Got a second iPhone with the same Apple Account? Sign in to Bello Hub on it and check that your clients are there.
8. After your 10th client, subscribe to Bello Hub Pro with your Sandbox account (TestFlight purchases are not charged).
9. If you use VoiceOver, Voice Control or large text, run a normal day with it and tell us what got in your way.
10. When you've finished, More > Account > Delete account removes your account and its server data.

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
| 1 | booking-page | “Have you got anything tomorrow?” Send your link. | 49 |
| 2 | booking-request | Bookings come in at any hour. You decide. | 41 |
| 3 | home | Your day at a glance | 20 |
| 4 | before-you-start | What you noted, before you start | 32 |
| 5 | client-profile | Remember every client | 21 |
| 6 | send-queue | Reminders written. You just tap send. | 37 |
| 7 | consent-sign | Consents signed by link or right here | 37 |
| 8 | post-editor | Before and after, ready to post | 31 |
| 9 | calendar | Every appointment, every open slot | 34 |
| 10 | privacy | Your records stay on your iPhone | 32 |
