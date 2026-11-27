---
document: privacy-policy
localization: en-GB
region: United Kingdom, Ireland, Australia, New Zealand, South Africa
version: 2026-12
status: draft
framework: UK GDPR + DPA 2018; GDPR (IE); Privacy Act 1988 (AU); Privacy Act 2020 (NZ); POPIA (ZA)
structure: gdpr-core + annex UK (with IE, AU, NZ, ZA notes)
review: LEGAL-REVIEW
---
# Privacy policy

Effective {{EFFECTIVE_DATE}}. This policy covers the Bello Hub app and the booking pages at {{WEB_BASE_URL}}. Part A is the common part, the same in every European language. Part B is the national annex for the United Kingdom, with notes for Ireland, Australia, New Zealand and South Africa.

# Part A. Common part

## A1. Who we are
Bello Hub is operated by {{OPERATOR_NAME}}, {{OPERATOR_ADDRESS}}. Write to {{OPERATOR_EMAIL}} for help and for anything about your information. We have two roles. For a professional's own account we are the controller. For the bookings and client information a professional keeps with Bello Hub, **the professional is the controller and we are the processor**, acting on the professional's instructions under the data processing agreement in our terms.

## A2. What stays on the professional's iPhone
Everything a professional keeps about a client lives on the professional's iPhone: health answers, health forms and consent records (including photos or files of the paper versions), notes, allergies and treatment photos. The app encrypts the sensitive parts with a key kept in the professional's iCloud Keychain, never with us. While the professional uses iCloud on the iPhone, the records also sync to the professional's private iCloud (Apple's CloudKit), with the sensitive parts still encrypted by the app, so a new iPhone signed in to the same Apple Account gets them back. The encrypted records are also part of the professional's own iPhone backup (in iCloud, with iCloud Backup, or on a computer). Bello Hub keeps no copy of them, and our servers never hold them in readable form.

## A3. What our servers hold
- **The professional:** the Sign in with Apple identifier and the email Apple shares (it may be a private relay address); the booking page address, country, language and time zone; the public profile the professional chooses to publish (name, business name, photo, bio, city, credentials, services and prices, rules, the WhatsApp number for clients and, if chosen, the address); working hours and busy times (times only, no client details); push notification tokens; account settings. The subscription is checked on the iPhone with Apple; we receive no payment details.
- **A client who books online:** name, phone number, email address (verified with a code), the service, add-ons and number of guests, the time, an optional short note, the status of the booking, waiting-list entries, requests to move or cancel, a "running late" notice, and the language. When the professional adds a visit by hand while the booking page is online, the same booking details (the email is optional) are hosted so the client gets a personal link.
- **To recognise a returning client:** for each professional, a keyed fingerprint of the client's phone number (not the number itself), the number of bookings, any missed visits or late cancellations the professional recorded, whether online booking is stopped for that person, whether the client counts towards the professional's free registrations, and the date of the last health form, so the client is not asked again within 12 months.
- **What a client sends sealed:** a health form, a check-in after the visit (how it feels, an optional note and photo) and requests about their information. A client can fill in the professional's health form after booking, from the confirmation or the personal link, or from a link the professional sends for a booked visit. Everything is encrypted in the client's browser with the professional's key, and we cannot read it. We see only that something was sent, when, and its approximate size.
- **Security records:** what happened and when (for example a key change or an account deletion), with a pseudonymous reference and no content.
- **Nothing else.** No advertising identifiers, no analytics, no tracking cookies, no crash reporter that reads text.

## A4. In the client's browser
The booking page stores in the browser the chosen language; after a booking confirmed with a code, a token that lets this browser skip the code next time on that page (90 days, removed with "Forget this device"), with the email address it was issued for; and, while a booking is in progress, the choices made so far (service, time, name, phone) in the tab's session storage, which the browser clears when the tab is closed. Health answers, codes and personal links are never stored in the browser. No cookies are used.

## A5. Emails and WhatsApp
- Booking emails come from agenda@mail.bellohub.app: the verification code; the confirmation or "request received"; a request accepted or declined; a visit moved or cancelled; a change that was declined; a reminder the day before the visit; and, when the professional does not answer a request within 48 hours or before the visit, a note that it was not confirmed in time, with a link to choose another time. They carry booking facts only (what, when, where, the personal link, the rules), never health information.
- Replies to these emails reach our support address ({{OPERATOR_EMAIL}}), not the professional. To reach the professional, use the WhatsApp button or the contact details on the booking page.
- The booking page shows the professional's WhatsApp number. Tapping it opens WhatsApp with a prefilled message; that conversation is between the client and the professional, on WhatsApp and under WhatsApp's terms, and does not pass through Bello Hub. If the code does not arrive, a client can confirm with the professional on WhatsApp instead: the booking is kept as an unverified request with a short reference and released after 24 hours if the professional does not accept it.
- We send no text messages (SMS).

## A6. Why we use it, and on what basis
- To provide the app and the booking pages, verify email addresses and send the emails above: performance of a contract (Article 6(1)(b) GDPR).
- To keep the service secure, prevent abuse and fix problems: our legitimate interests (Article 6(1)(f)).
- To meet legal obligations: Article 6(1)(c).
- For bookings and client information we act as processor: the lawful basis is the professional's. Health information is special category data (Article 9); where it is processed, it is on the basis the professional relies on, normally the client's explicit consent, which the professional collects in person. Bello Hub provides no consent text and asks for no signature.
We do not sell personal information and do not share it for advertising.

## A7. Who processes data for us (sub-processors)
- Google (Firebase and Google Cloud: database, functions, authentication, hosting, push messaging, file storage), with our servers in the European Union; and Google's email service, which hosts our support inbox.
- Resend, which delivers our emails, set to its European region.
- Apple, for Sign in with Apple, the delivery of push notifications and App Store billing. The professional's iCloud (where the records sync), iCloud Keychain and iPhone backups are the professional's own Apple services.
They process data only to provide their service and are bound by data processing terms. We tell professionals in the app before we add or replace one.

## A8. Transfers outside Europe
Our servers are in the European Union. When a provider may access data from another country, we rely on an adequacy decision or on standard contractual clauses and the additional measures they require. Health answers and client records never reach our servers in readable form.

## A9. How long we keep it
- Bookings, their requests and the personal link: until 7 days after the visit.
- A request the professional does not answer: released after 24 hours if it is unverified, otherwise after 48 hours, and in any case when the visit would start.
- Waiting-list entries: until 7 days after the last day requested.
- Sealed items: deleted as soon as the professional's iPhone receives them, and 30 days after they were sent at the latest.
- The browser token for returning clients: 90 days. Verification codes: 30 minutes.
- The returning-client fingerprint (A3): until the professional deletes that client or the account.
- Security records: about 13 months.
- Deleting a client removes that client's server data. Deleting the account removes everything within 30 days, and from our server backups within 7 days after that. Server logs contain no personal data.
- The professional decides how long to keep the records on the iPhone and in iCloud, subject to the rules of the profession.

## A10. Security
Sensitive fields are encrypted on the device, connections are encrypted, the database refuses direct access, and the page that seals health forms is served from our own domain with a strict content policy. No system is perfectly secure: if our server were compromised, the page that seals the form could in theory be altered. We reduce this risk with the controls described in our security notes, but we do not claim it is impossible. Notifications name the event only (a new booking, something new from a client), never a client or what they sent.

## A11. Artificial intelligence
Bello Hub sends nothing from the records to any artificial-intelligence service. The app gives no diagnosis and no advice about a procedure.

## A12. Your rights
You may ask for access, rectification, erasure, restriction, portability and to object, and you may withdraw a consent at any time without affecting what was done before. A client can use the "Your information" page of their booking or ask the professional, who is the controller of their information; we help the professional answer. Professionals can use the app or write to {{OPERATOR_EMAIL}}. We answer within one month. You may complain to the supervisory authority named in Part B. We never treat you worse for using your rights.

## A13. Children
The service is for professionals and for clients aged 18 or over. A parent or guardian may book for a minor and then fills in the health form for them, giving the young person's name; any consent for a minor's treatment is collected by the professional in person.

## A14. Changes
When we change this policy in a way that matters, we say so in the app and on this page before the change applies, and we keep earlier versions.

# Part B. National annex: United Kingdom (with notes for Ireland, Australia, New Zealand and South Africa)

## B1. United Kingdom
The UK GDPR and the Data Protection Act 2018 apply. The supervisory authority is the Information Commissioner's Office (ico.org.uk). The United Kingdom recognises the European Union as adequate, so data held in the EU needs no further safeguard; for other countries we use the International Data Transfer Addendum. Professionals who process client information may need to pay the data protection fee to the ICO. In the United Kingdom, a child can give their own consent to an online service from the age of 13 (Data Protection Act 2018, section 9). Bello Hub is not made for minors: a parent or guardian always books for them.

## B2. Ireland
The GDPR and the Data Protection Act 2018 (Ireland) apply. The supervisory authority is the Data Protection Commission (dataprotection.ie). In Ireland, a child can give their own consent to an online service from the age of 16 (Data Protection Act 2018, section 31).

## B3. Australia
The Privacy Act 1988 and the Australian Privacy Principles apply where relevant. Health information is sensitive information. You may complain to the Office of the Australian Information Commissioner (oaic.gov.au). Our servers are outside Australia, in the European Union. The Privacy Act sets no fixed age for consent: what counts is whether the young person understands what they are agreeing to.

## B4. New Zealand
The Privacy Act 2020 applies. You may complain to the Office of the Privacy Commissioner (privacy.org.nz). The Privacy Act sets no fixed age for consent: what counts is whether the young person understands what they are agreeing to.

## B5. South Africa
The Protection of Personal Information Act (POPIA) applies. You may complain to the Information Regulator (inforegulator.org.za). Under POPIA, anyone under 18 is a child, and their information needs the consent of a competent person, such as a parent or guardian.

## B6. Contact
{{OPERATOR_NAME}}, {{OPERATOR_ADDRESS}}, {{OPERATOR_EMAIL}}.
