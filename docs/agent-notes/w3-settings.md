# w3-settings (wave 3): settings and setup, no dead ends

Branch `flow/w3-settings`. Worktree `.claude/worktrees/w3-settings`. Nothing pushed or deployed.

## Done (one commit per item)

| Item | Commit | Tests |
|---|---|---|
| ar `bookingSettings.requirements.workplaceOptional` neutral (يمكن + verbal noun) | 5490355 | check-strings |
| D65 waves in regions.json (English 1, BR 2, rest 3, SA/AE 4); unknown region falls back to English and keeps its own currency and zone; docs/16 table follows | e0fce68 | RegionCatalogTests (waves, picker order, fallback), OnboardingViewModelTests |
| Account hides "Sign-in phone" for an Apple account with no phone | 6d35eef | AccountRulesTests.signInPhone, AccountUITests (Apple delete) |
| Setup asks "WhatsApp for clients" (optional, same field and checks; prefilled with a phone sign-in) | 9068580 | OnboardingWhatsAppTests, AppleSignInUITests.testSetupAsksWhatsAppForClients |
| SET-05 warning before the address of a published page changes (365-day redirect) | 853620b | AddressChangeRuleTests, PublishUITests.testChangingTheAddressWhileOnlineWarnsFirst |
| SET-18 the two policy screens go back to each other | ebd9554 | PolicyNavigationTests, BookingSetupUITests.testPolicyScreensDoNotStackInALoop |
| SET-25 Import contacts row in More; SET-19 Instagram row opens Share your link | 2ef59be | MoreUITests.testImportRowAndInstagramLink |
| SET-21 swiping a day off asks first | d1c4235 | BookingSetupUITests.testSwipingADayOffAsksFirst |
| SET-12 time zone shown and changed; SET-22 discard check on Language and region | 747c004 | LanguageRegionTimeZoneTests, LanguageRegionRulesTests, AccountUITests.testLanguageAndRegionShowsTheTimeZoneAndAsksBeforeDroppingChanges |
| Lint: dialogs and the time-zone section in their own files | 7630471, e25b7f1 | fast |
| ENTRY-03 delete sheet with a plan: billed by Apple + Manage subscription (5.1.1(v)) | 831fdfa | AccountRulesTests.subscriptionNotice, AccountUITests.testDeletingWithAPlanPointsToTheSubscription |
| ENTRY-07 Back on About asks "Use another Apple ID?" / "Use another phone number?"; Ready has a Back | 178b8f0 | OnboardingUITests.testBackOnAboutAsksAndReadyGoesBack |
| ENTRY-01 Ready says going online is next (More, Booking page) and WhatsApp when none | 450fa13 | OnboardingWhatsAppTests.readyNextSteps, AppleSignInUITests |
| SET-17 Record fields from AI settings gets her services | b0aa7d4 | AccountUITests.testMoreOpensTheAIAssistant |
| SET-15 a page lists at most 60 services and Booking page says so | b564028 | PublishPayloadsTests.servicesLimit |
| SET-20 Write to support with no mail app: alert with Copy address | 6fcc3d2 | AccountUITests.testWriteToSupportWithoutMailOffersTheAddress |
| Lint and UI-test fixes (page limits in PublishPayloads+Limits, dialog buttons by first match) | later commits | fast 2766 passed, no warnings; only runs green |
| SET-24 checked: no money formatting in those screens | docs only | |
| Docs: business-settings.md, entry-and-account.md, backlog.md rows, DESIGN.md | 7e9f6aa | |

Test runs: `scripts/test.sh fast` 2766 passed, 0 failed, no warnings. `scripts/test.sh only` AccountUITests (all),
AppleSignInUITests (all), OnboardingUITests (Back tests and resume), PublishUITests, BookingSetupUITests and
MoreUITests (the new tests): all green after taking dialog buttons by first match.

## Decisions and assumptions

- Unknown region (NL, JP, ...): the preset is chosen with the device language, so an English fallback is en-GB
  outside the Americas and en-US in CA/the Americas; the region's own currency and the iPhone's zone are kept
  (docs/16 "NL → en-GB + EUR").
- Setup WhatsApp: nil (untouched or equal to the sign-in phone) keeps "her sign-in phone stands in"; an empty field
  with a sign-in phone stores "" (no number); stored best effort after the workspace save through RootView's
  BookingSetupService (a failure leaves the Booking page row to set it).
- SET-05: the warning shows for a page that exists on the server (live, paused, blocked or taken offline); a never
  published page changes freely. `AddressChangeRule.redirectDays` (365) must match MOVED_SLUG_DAYS (D66).
- SET-12: a new region keeps a zone it uses, else the iPhone's if the region uses it, else its first; saving a new
  zone moves her stored hours (`BookingSetupService.alignAvailability`, also used by the time-zone notice).
- SET-21 second half (buffer set in two places) left as is: both write the same setting.
- ENTRY-07: a tap outside the dialog keeps her in the setup; Ready's Back has no place in the progress bar.
- SET-15: services are cut to the first 60 in her order (the server refuses more); before, every publish failed.

## Keys for the copywriter (all in Config/Locale/strings/w3-settings.json, 14 localizations)

onb.about.whatsAppHint · shareLink.change.title · shareLink.change.confirm · shareLink.change.message (plural) ·
availability.dayOff.deleteConfirm.title · availability.dayOff.deleteConfirm.message · languageRegion.section.timeZone ·
languageRegion.section.timeZone.subtitle · languageRegion.timeZone · account.delete.subscription.title ·
account.delete.subscription.message · onb.leave.apple.title · onb.leave.phone.title · onb.leave.message ·
onb.ready.next.goOnline · onb.ready.next.whatsApp · bookingSettings.servicesLimit · help.noMail.title ·
help.noMail.message · help.noMail.copy. Changed in flow-booking.json: ar bookingSettings.requirements.workplaceOptional.
Reused: clientWhatsApp.title, integrations.import.*, clientForm.discard.*, plan.manage, more.signOut, common.*.

## Left

- ENTRY-04: the deletion offer has no count of upcoming online visits from the server yet (w3-server); the sheet
  shows it once the field exists.
- SET-14: discard checks on the catalog editors; the future-visit count when a service is deleted.
- SET-15 rest: add-ons (30) and credentials (20) are still cut without a word on their screens.
- SET-20 rest: Help answers that name a screen do not link to it.
- SET-23: the Record fields empty state (no profession, unreachable after setup) has no action; catalog quick answers
  cannot be removed; a form question of her own is a feature (owner).
- Server notification filter (w3-server's).
