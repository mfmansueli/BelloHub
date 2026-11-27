---
document: privacy-policy
localization: en
region: United States
version: 2026-12
status: draft
framework: State privacy laws (CCPA/CPRA, Washington My Health My Data Act and others)
review: LEGAL-REVIEW
---
# Privacy policy

Effective {{EFFECTIVE_DATE}}. This policy covers the Bello Hub app and the booking pages at {{WEB_BASE_URL}}.

## 1. Who we are
Bello Hub is operated by {{OPERATOR_NAME}}, {{OPERATOR_ADDRESS}}. Write to {{OPERATOR_EMAIL}} for help and for anything about your information. We have two roles. For a professional's own account, we decide how the information is used. For the bookings and client information a professional keeps with Bello Hub, **the professional decides, and we process it on the professional's behalf**.

## 2. What stays on the professional's iPhone
Everything a professional keeps about a client lives on the professional's iPhone: health answers, health forms and consent records (including photos or files of the paper versions), notes, allergies and treatment photos. The app encrypts the sensitive parts with a key kept in the professional's iCloud Keychain, never with us. While the professional uses iCloud on the iPhone, the records also sync to the professional's private iCloud (Apple's CloudKit), with the sensitive parts still encrypted by the app, so a new iPhone signed in to the same Apple Account gets them back. The encrypted records are also part of the professional's own iPhone backup (in iCloud, with iCloud Backup, or on a computer). Bello Hub keeps no copy of them, and our servers never hold them in readable form.

## 3. What our servers hold
- **The professional:** the Sign in with Apple identifier and the email Apple shares (it may be a private relay address); the booking page address, country, language and time zone; the public profile the professional chooses to publish (name, business name, photo, bio, city, credentials, services and prices, rules, the WhatsApp number for clients and, if chosen, the address); working hours and busy times (times only, no client details); push notification tokens; account settings. The subscription is checked on the iPhone with Apple; we receive no payment details.
- **A client who books online:** name, phone number, email address (verified with a code), the service, add-ons and number of guests, the time, an optional short note, the status of the booking, waiting-list entries, requests to move or cancel, a "running late" notice, and the language. When the professional adds a visit by hand while the booking page is online, the same booking details (the email is optional) are hosted so the client gets a personal link.
- **To recognize a returning client:** for each professional, a keyed fingerprint of the client's phone number (not the number itself), the number of bookings, any missed visits or late cancellations the professional recorded, whether online booking is stopped for that person, whether the client counts toward the professional's free registrations, and the date of the last health form, so the client is not asked again within 12 months.
- **What a client sends sealed:** a health form, a check-in after the visit (how it feels, an optional note and photo) and requests about their information. A client can fill in the professional's health form after booking, from the confirmation or the personal link, or from a link the professional sends for a booked visit. Everything is encrypted in the client's browser with the professional's key, and we cannot read it. We see only that something was sent, when, and its approximate size.
- **Security records:** what happened and when (for example a key change or an account deletion), with a pseudonymous reference and no content.
- **Nothing else.** No advertising identifiers, no analytics, no tracking cookies, no crash reporter that reads text.

## 4. In the client's browser
The booking page stores in the browser the chosen language; after a booking confirmed with a code, a token that lets this browser skip the code next time on that page (90 days, removed with "Forget this device"), with the email address it was issued for; and, while a booking is in progress, the choices made so far (service, time, name, phone) in the tab's session storage, which the browser clears when the tab is closed. Health answers, codes and personal links are never stored in the browser. No cookies are used.

## 5. Emails and WhatsApp
- Booking emails come from agenda@mail.bellohub.app: the verification code; the confirmation or "request received"; a request accepted or declined; a visit moved or canceled; a change that was declined; a reminder the day before the visit; and, when the professional does not answer a request within 48 hours or before the visit, a note that it was not confirmed in time, with a link to choose another time. They carry booking facts only (what, when, where, the personal link, the rules), never health information.
- Replies to these emails reach our support address ({{OPERATOR_EMAIL}}), not the professional. To reach the professional, use the WhatsApp button or the contact details on the booking page.
- The booking page shows the professional's WhatsApp number. Tapping it opens WhatsApp with a prefilled message; that conversation is between the client and the professional, on WhatsApp and under WhatsApp's terms, and does not pass through Bello Hub. If the code does not arrive, a client can confirm with the professional on WhatsApp instead: the booking is kept as an unverified request with a short reference and released after 24 hours if the professional does not accept it.
- We send no text messages (SMS).

## 6. Why we use it
To run the app and the booking pages; to verify email addresses and send the emails above; to keep the service secure and prevent abuse; and to meet legal duties. We do not sell personal information and do not share it for advertising.

## 7. Who processes data for us
- Google (Firebase and Google Cloud: database, functions, authentication, hosting, push messaging, file storage), with our servers in the European Union; and Google's email service, which hosts our support inbox.
- Resend, which delivers our emails, set to its European region.
- Apple, for Sign in with Apple, the delivery of push notifications and App Store billing. The professional's iCloud (where the records sync), iCloud Keychain and iPhone backups are the professional's own Apple services.
They process data only to provide their service.

## 8. International transfers
Our servers are in the European Union. If you use Bello Hub from elsewhere, your booking information is transferred there to run the service. Where a provider may access data from another country, we rely on the safeguards the law recognizes, such as standard contractual clauses.

## 9. How long we keep it
- Bookings, their requests and the personal link: until 7 days after the visit.
- A request the professional does not answer: released after 24 hours if it is unverified, otherwise after 48 hours, and in any case when the visit would start.
- Waiting-list entries: until 7 days after the last day requested.
- Sealed items: deleted as soon as the professional's iPhone receives them, and 30 days after they were sent at the latest.
- The browser token for returning clients: 90 days. Verification codes: 30 minutes.
- The returning-client fingerprint (section 3): until the professional deletes that client or the account.
- Security records: about 13 months.
- Deleting a client removes that client's server data. Deleting the account removes everything within 30 days, and from our server backups within 7 days after that. Server logs contain no personal data.
- The professional decides how long to keep the records on the iPhone and in iCloud, subject to the professional's own legal duties.

## 10. Security
Sensitive fields are encrypted on the device, connections are encrypted, the database refuses direct access, and the page that seals health forms is served from our own domain with a strict content policy. No system is perfectly secure: if our server were compromised, the page that seals the form could in theory be altered. We reduce this risk with the controls described in our security notes, but we cannot promise it is impossible. Notifications name the event only (a new booking, something new from a client), never a client or what they sent.

## 11. Artificial intelligence
Bello Hub sends nothing from the records to any artificial-intelligence service. The app gives no diagnosis and no advice about a procedure.

## 12. Your rights
You can ask to access, correct or delete your information, to restrict or object to its use, to receive a copy, and to withdraw a consent. Clients can use the "Your information" page of their booking or contact the professional, who is responsible for their information; we help the professional answer. Professionals can use the app or write to {{OPERATOR_EMAIL}}. You can complain to your data protection authority. We do not treat you worse for using your rights.

## 13. Children
The service is for professionals and for clients who are 18 or older. A parent or guardian may book for a minor; any consent for a minor's treatment is collected by the professional in person. We do not knowingly collect information directly from anyone under 13.

## 14. United States
This section is our notice at collection under the California Consumer Privacy Act and similar state laws. For a client's booking, the professional is the business responsible for the information, and we are the professional's service provider.
- **What we collect and why.** Identifiers and contact details (name, phone number, email, the Sign in with Apple identifier), booking details (service, time, status, a note written on the page, language) and the professional's public profile. We use them to run the app and the booking pages, send the booking emails and keep the service secure (sections 3 to 6). Sensitive information, such as a client's health answers, is sealed in the client's browser for the professional: we cannot read it, we only deliver it.
- **How long we keep it.** Section 9 has every period. Bookings: until 7 days after the visit. The professional's account: until it is deleted; then everything is removed within 30 days, and from our server backups within 7 days after that.
- **Do not sell or share.** We do not sell personal information, and we do not share it for cross-context behavioral advertising, so there is nothing to opt out of. We use sensitive information only to provide the service.
- **Your rights.** Depending on your state (California, Colorado, Connecticut, Virginia, Washington and others), you may ask to know, access, delete and correct your information, to opt out, and to appeal a decision. Write to {{OPERATOR_EMAIL}}. For booking information, the professional answers and we help.

Consumer health information sent through a booking page is sealed for the professional, who is responsible for collecting it with the consent that the Washington My Health My Data Act and similar laws require.

## 15. Changes
When we change this policy in a way that matters, we tell you in the app and on this page before it applies, and we keep earlier versions.

## 16. Contact
{{OPERATOR_NAME}}, {{OPERATOR_ADDRESS}}, {{OPERATOR_EMAIL}}.
