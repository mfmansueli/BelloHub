# More, Plan, onboarding and empty states: where everything goes (D166)

Part 3, second half, of `new-look-everywhere.md`. There is no new canvas for these screens: where an approved
picture exists, it is the base (Plan, More, booking link, the chips). The rule is to stay close to
today, take out noise, and use the pieces the app already has. "Same" means the same words, rule, identifier and
destination. No word changes. VoiceOver order, rotors, large text, right to left, Reduce Motion and Increase Contrast
come with the shared pieces, and stay as they are.

## More (`Screens/More/MoreView`)

| Today | Identifier | New place | Why |
|---|---|---|---|
| Dark card: photo, name, profession and country, "Open account", arrow | `more.profileCard` | Same card, on the mist of the page, "Open account" written | The approved picture (cores-2026-12, mais1-depois) is the base |
| Photo, its menu | `more.profileCard.photo` and its items | Same | |
| iCloud is full | `more.profileCard.iCloudFull` | Same line, under the name | |
| Five lists (Business, Clients, Messages, Preferences, Account) and every row | `more.<row>Row`, `more.lockNowButton` | Same lists, on the mist | A settings list stays a native list; icons already have their area color |

## Quick access (from Home)

| Today | Identifier | New place | Why |
|---|---|---|---|
| Profile card | `home.quickAccess.profile`, `.photo`, `.iCloudFull` | The parts of More's card (`ProfileHeader`) with no card; "Open account" is what VoiceOver says the row does | One set of parts draws her profile |
| Link card | `bookingSettings.*` | See Booking page | |
| The rest | | Same | |

## Booking page (`Screens/BookingSettings`, `BookingLinkCard`)

| Today | Identifier | New place | Why |
|---|---|---|---|
| Dark card: link, line, status | `bookingSettings.linkText`, `.onlineStatus`, `.notOnline` | Same card | The approved board (V2-App-Pagina, 2026-11-28) and picture (MA-04) have the dark card |
| Choose your link, Go online, Add a service | `.chooseAddressButton`, `.goOnlineButton`, `.addServiceButton` | Same, as the one orange button of the card, as the board draws Go online | One clear next step |
| View my page (once online) | `.viewPageButton` | Same, glass | |
| Copy, Share | `.copyButton`, `.shareButton` | Same, glass, side by side | |
| QR row, Take offline, lists, switches, notices | | Same | Already a list |

## What the page needs (`ChecklistRow`: Booking page and the last step of the setup)

| Today | New place | Why |
|---|---|---|
| "Required" (red) and "Check" (amber) chips, the check | Same | They ask for something |
| "Optional" gray chip | The same word as plain gray text | A chip must not say the normal |

## Services

| Today | Identifier | New place | Why |
|---|---|---|---|
| Name, price, category and time | `services.row.<id>` | Same | |
| Gray chips: follow-up, photos, aftercare, patch test | inside the row | Same words in the gray second line, with dots between | The same chips repeated in almost every row (D160) |
| Amber chip "off", red chip with contraindications | inside the row | Same chips | They warn |
| Add, Edit, swipes, long press, the three links | `services.*` | Same | |
| Empty list | `services.empty` | Same, on the mist | Empty states |

## Record and visit (`Screens/RecordTemplate`)

| Today | Identifier | New place | Why |
|---|---|---|---|
| Row of capsules, one per profession (only with two or more) | `recordTemplate.profession.<id>` | One row "Profession" with a native menu: `recordTemplate.profession`; the choices keep their identifiers | No rows of capsules |

## Tag sheet

| Today | Identifier | New place | Why |
|---|---|---|---|
| Capsules with the colors | `tagEditor.color.<token>` | List with a check, the dot before the word; same identifiers and "selected" | Options are a list with a check |
| Name, save, More options, delete, ask before leaving | `tagEditor.*` | Same | |

## Plan and paywall (one page, approved 2026-11-29)

| Today | Identifier | New place | Why |
|---|---|---|---|
| Dark card: plan, status, line, ring | `plan.status` | Same card and ring, on the mist of the page | The approved picture (MA-57, board P2-A) is the base |
| Paywall: title, message, "nothing is lost" | `paywall.title`, `.message`, `.reassurance` | Same, on the mist | |
| What is included, two periods, buy, not now, billing text, Restore, Terms, Privacy, notices | `plan.*` | Same. Links take the darker orange that reads on the mist | Approved page |

## Welcome and sign-in

| Today | Identifier | New place | Why |
|---|---|---|---|
| Welcome: sample record, name of the app, four lines | `welcome.*` | Same, on the mist | One mist for the whole app |
| Welcome: Apple and phone buttons on a plain bar | `signIn.appleButton`, `welcome.phoneButton` | Same buttons in the floating bar (`FloatingDock`), same size and place | A plain bar cuts the mist |
| Sign-in: the orange corner glow (`GlowBackdrop`) | none | The mist. `GlowBackdrop` leaves the app | One background |
| Sign-in: title, phone, code, Apple, errors, resend | `signIn.*` | Same | |
| Sign-in: Send, Enter, other number, "Already have an account?" | `signIn.*` | Same, in the floating bar | Text behind the buttons was hard to read |

## Setup (four steps and Ready)

| Today | Identifier | New place | Why |
|---|---|---|---|
| Back, progress, the question before leaving | `onboarding.backButton`, `.leaveConfirmButton` | Same, on one mist that stays still between steps | |
| Every field, card, tile and service (approved D115 and the services screens) | `onboarding.*` | Same | Approved |
| "2 chosen" and Continue on a plain bar | `onboarding.<step>.status`, `.continueButton` | Same, in the floating bar, same size and place | |
| Sheets (own service, link, address) and pushed lists | | Same | They are forms and native lists |

## Empty states

| Where | New place | Why |
|---|---|---|
| A whole screen that is empty, missing or failed (`.centeredOnScreen()`) | The same block on the mist, with darker links. If the screen already has a mist there is only one | "Brand art, drifting, over the mist" |
| Camera without permission | Same, no mist | That screen is black and stays black |
| An empty part inside a longer screen | Same | It has that screen's background |
| Calendar, Alerts, Follow-ups, Waiting list | Not here | The other builder has them; they do not use `.centeredOnScreen()` for the main states |

## Left as they are, and why

| Screen | Why |
|---|---|
| Account, Language and region, Notifications, Privacy, Integrations, Help, Credentials, Export, Delete account | Native lists with section titles, one switch or row per thing, area colors (D158), no chips |
| Products, Tags list, Add-ons, Categories, Quick replies, Saved answers, Availability | Add already in the header (D167); only their empty states change |
| Forms | On the mist since D163 |
| Share your link, Where you see clients, Cancellation, No-show, WhatsApp | Forms with one orange button |
| Backup key, Locked, another account, data did not open | A safety moment: quiet, still, plain (D165 keeps the privacy cover still) |
| AI settings, Team | Hidden until they exist |
| Words she can insert in a quick reply, suggested links | Capsules that add a word, not options or filters |
