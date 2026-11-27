# App Store metadata: English (U.S.) (`en`)

App Store Connect localization: **English (U.S.)**. Markets: United States (wave 1, D65); fallback for every storefront without its own localization. This is the master of every other file.
Written by bellohub-marketing-writer in wave 5 ST-01 (2026-11-27), the English master every other localization is adapted from.
State: `needs_review` (D41: no native reader yet). True to the launch build with iCloud sync on (D102, LP-08): records stay on
the iPhone and in her own iCloud, encrypted, and in its backup; the backup key is not a feature (D63). Terms follow `docs/strings/glossary.csv` and
docs/07 §4. Every count below was computed by script (characters as App Store Connect counts them); recount if you edit.

| Field | Text | Length |
|---|---|---|
| Name | Bello Hub: Bookings & Clients | 29 / 30 |
| Subtitle | Calendar and client records | 27 / 30 |
| Keywords | esthetician,salon,nails,lash,brow,barber,tattoo,PMU,massage,facial,appointment,intake,form,waitlist | 99 / 100 |
| Promotional text | “Any openings tomorrow?” Now you just send your link. Clients book in any browser, and every visit, photo and note stays in a private record on your iPhone. | 156 / 170 |

## Description (3082 / 4000)

```text
You're not alone anymore. Bello Hub, with you every step of the way.

“Any openings tomorrow?” comes in while your hands are busy. A regular mentions an allergy you'll need to remember in six weeks. Bello Hub answers the first with your booking link and puts the second in front of you at the next visit.

For independent beauty and aesthetics pros: estheticians, hair stylists, nail, lash and brow artists, makeup artists, barbers, tattoo and PMU artists, massage therapists.

YOUR DAY AT A GLANCE
• Today's visits, requests to answer and reminders to send, on Home
• Day and week views with your open slots; hours, breaks and days off set once
• Reminders ready the evening before: each opens WhatsApp or Messages with the text written, and you tap send
• Your visits in Apple Calendar too, names hidden if you like
• Marked a visit done by mistake? Tap Undo

A BOOKING LINK THAT WORKS WHILE YOU DO
• Clients book from your link in any browser: no app, no password
• Instant booking or your approval, with your own cancellation rules
• Confirmation by email, and a reminder the day before
• A waitlist for freed times, and no-show protection with a limit you set
• Share the link or its QR code wherever clients find you

A RECORD THAT REMEMBERS EVERY CLIENT
• Before you start: what you noted, like an allergy, and the last visit, on one screen
• Visit history, notes, habits and treatment plans
• Before and after photos kept with the visit, never in your camera roll
• Health forms filled in before the visit, arriving sealed on your iPhone
• Records can be edited for 24 hours; after that, changes are added as dated corrections
• Follow-ups by service interval, and the clients who haven't returned
• Import from your contacts or a spreadsheet; export a record as a PDF, or all your data

PRIVATE BY DESIGN
• Your records stay on your iPhone and in your iCloud, encrypted by the app, and open on a new iPhone with the same Apple Account
• Health forms are sealed in your client's browser: Bello Hub can't read them
• Face ID lock; the lock screen never shows a client's name
• No ads, no tracking, no analytics
• Bello Hub organizes what you record. It never gives medical advice

FOR EVERY WAY YOU USE YOUR IPHONE
VoiceOver with rotors, Voice Control, the largest text sizes, Bold Text, Increase Contrast, Show Borders, Reduce Motion and Dark Mode.

NO MONEY IN THE MIDDLE
Bello Hub takes no payments and keeps no invoices. Prices on your services are optional.

BELLO HUB PRO
Your first 10 client registrations are free; deleted clients still count. After that, Bello Hub Pro, monthly or yearly, removes the limit, and nothing you already have is ever locked. Payment is charged to your Apple Account when you confirm the purchase. The subscription renews automatically unless you turn it off at least 24 hours before the end of the current period. Manage or cancel it in your App Store account settings.

Help: https://bellohub.app/help
Accessibility: https://bellohub.app/accessibility
Terms of Use: https://bellohub.app/terms
Privacy Policy: https://bellohub.app/privacy
```

## What's new in 1.0 (281 / 4000)

App Store Connect does not ask for release notes on a first version; keep this for the first update's notes or the launch e-mail.

```text
Welcome to Bello Hub. This first version brings your calendar, a booking link your clients use in any browser, a private record of every client with before and after photos, health forms filled in before the visit, and Bello Hub Pro once your 10 free client registrations are used.
```

## TestFlight: what to test (1686 / 4000)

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

## Screenshot captions

One line over each screenshot, in this order. The raw screens come from `LocalizationScreenshotUITests`
(`<localization>-<screen>.png`); number 7 needs a Before you start capture the test does not take yet (ST-02).

| # | Screen | Caption | Length |
|---|---|---|---|
| 1 | booking-page | “Any openings tomorrow?” Send your link. | 40 |
| 2 | booking-request | Bookings come in at any hour. You decide. | 41 |
| 3 | home | Your day at a glance | 20 |
| 4 | calendar (week) | Every appointment, every open slot | 34 |
| 5 | client | Remember every client | 21 |
| 6 | privacy | Your records stay on your iPhone | 32 |
| 7 | before you start (new capture) | What you noted, before you start | 32 |
