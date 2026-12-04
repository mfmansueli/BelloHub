# One icon color per area (D158)

Approved by the owner on 2026-12-03. Canvas: design/prototype/cores-2026-12/index.html.

| Area | Light icon / wash | Dark icon / wash | Holds |
|---|---|---|---|
| agenda | #1F4FA3 / #E1EBFB | #A9C7FF / #1B2C4F | bookings, requests, reschedule, waitlist, hours, no-shows, booking page and its link, QR |
| clients | #6A35A0 / #EFE6FA | #D2BBFF / #33245A | record, health and consents, visits, photos, tags, saved options, record fields, import, merge, export of a client |
| forms | #A1246B / #FBE4F0 | #FFB0D6 / #4A1A36 | forms, answers, health form, documents |
| messages | #0B5D62 / #D8F0F0 | #86D9D6 / #113C3F | WhatsApp, reminders, check-in, quick replies, message rows |
| rest | #4A4A48 / #ECECEA | #D0D0CD / #2A2A2A | services, products, credentials, plan, account, preferences, privacy, help |

Built (one change in the whole app and the booking site where it has icon tiles): an `IconTile.Area` in place of the free tint, so a screen says the area and never a color; every call site (about 110) mapped in a table; the round icons of Alerts too; a row that is missing something shows it in its label, not in the icon's color; tests for contrast (with and without Increase Contrast) and for the rule (check-ui-patterns: no raw tint in Screens); DESIGN.md; the pictures of the prototype are taken after it.
Not touched: buttons, status chips, client tags, avatars, notices.
State: built and merged (cae18fe8); its unit tests passed on 2026-12-03. The result of the screen tests of that day is not written here. The booking site has no area colors (the client sees one area only).

## Initials (D159) and lists of people (D160)

Gradient from top leading to bottom trailing, start / end / initials. A thin light rim at the top, a soft shade at the bottom; measured on the worst point.

| Pair | Dark | Light |
|---|---|---|
| 1 | #4B2E83 / #1F4E8C / #F1EAFF | #DCCBFF / #BFDCFF / #2E1A66 |
| 2 | #8A2F2A / #7A2460 / #FFE9EE | #FFC9C2 / #FFC3E3 / #6E1438 |
| 3 | #0E5A5C / #1E4A86 / #E3F6FF | #B8ECE9 / #BFDCFF / #0A3F55 |
| 4 | #7A4A0C / #8A2F2A / #FFF0DF | #FFDFA8 / #FFC9C2 / #6A2A0A |
| 5 | #7E2465 / #4B2E83 / #FFE9F7 | #FFC3E3 / #DCCBFF / #551552 |
| 6 | #1F5E38 / #0E5A5C / #E4FBEF | #C2EED0 / #B8ECE9 / #0C4535 |
| 7 | #39435E / #1F4E8C / #EAF0FF | #D3DAEC / #BFDCFF / #1F3160 |
| 8 | #5C2A5E / #7A4A0C / #FFEFE8 | #EFC9EE / #FFDFA8 / #56204A |

## Call sites (built 2026-12-03)

Every icon tile under `BelloHub/Screens`: file:line, the icon and what it is (its string key, or the case), the area. The line numbers are of the commit that built it.

| Where | What | Area |
|---|---|---|
| Account/AccountContentView.swift:132 | .globe account.row.languageRegion | rest |
| Account/AccountContentView.swift:147 | .logout more.signOut | rest |
| Account/AccountContentView.swift:166 | .trash account.delete | rest |
| Alerts/AlertsContentView.swift:197 | .repeatArrows alerts.reschedule.title | agenda |
| Alerts/AlertsContentView.swift:211 | .clock  | agenda |
| Alerts/AlertsContentView.swift:235 | .clock alerts.upcoming.title | agenda |
| Alerts/AlertsContentView.swift:254 | .repeatArrows home.reachOut.title | messages |
| Alerts/Cards/BookingActivityCards.swift:44 |  | agenda |
| Alerts/Cards/BookingAttemptCards.swift:28 | .alert  | agenda |
| Alerts/Cards/BookingAttentionCards.swift:26 | .calendar alerts.overlap.title | agenda |
| Alerts/Cards/BookingAttentionCards.swift:45 | .alert alerts.moveRefused.title | agenda |
| Alerts/Cards/BookingRequestAlertCard.swift:23 | .calendar  | agenda |
| Alerts/Cards/MailboxAlertCards.swift:42 | .alert alerts.mailbox.unopened.title | rest |
| Alerts/Cards/MailboxCheckinCard.swift:24 | .chat  | messages |
| Alerts/Cards/MailboxImportedCard.swift:18 | .document  | forms |
| Alerts/Cards/MailboxRequestCard.swift:36 | .shield  | clients |
| Alerts/Cards/MailboxUnmatchedCard.swift:21 | .document alerts.mailbox.unmatched.title | forms or messages |
| Alerts/Cards/RecordPendingAlertCards.swift:30 |  | clients |
| Alerts/Cards/SuggestionAlertCard.swift:21 | .clock  | agenda |
| Alerts/Cards/UnprovenBookingCards.swift:31 | .shield  | agenda |
| Appointments/AppointmentContentView.swift:242 | .clock  | agenda |
| Appointments/Components/AppointmentHealthRow.swift:16 | .shield health.title | clients |
| Appointments/Components/PreVisitChecksCard.swift:121 | .shield  | clients |
| Appointments/Support/AppointmentAction+Display.swift:21 | .registerVisit, .continueRecord, .openRecord | clients |
| Appointments/Support/AppointmentAction+Display.swift:22 | .message, .runningLate | messages |
| BookingSettings/BookingSettingsContentView.swift:99 | .qr bookingSettings.link.more | agenda |
| BookingSettings/CancelPolicy/CancelPolicyView.swift:233 | .shield bookingSettings.rules.noShow | agenda |
| BookingSettings/Cards/BookingRulesSection.swift:72 | .clock bookingSettings.rules.availability | agenda |
| BookingSettings/Cards/BookingRulesSection.swift:145 | .repeatArrows bookingSettings.rules.cancel | agenda |
| BookingSettings/Cards/BookingRulesSection.swift:162 | .shield bookingSettings.rules.noShow | agenda |
| BookingSettings/Cards/ClientWhatsAppSection.swift:25 | .chat clientWhatsApp.title | messages |
| BookingSettings/Cards/WorkplaceRowSection.swift:24 | .mapPin workplace.where.title | agenda |
| BookingSettings/NoShowPolicy/NoShowPolicyView.swift:206 | .chat noShowPolicy.messages.title | messages |
| BookingSettings/ShareLink/ShareLinkView.swift:240 | .globe shareLink.instagram.title | agenda |
| BookingSettings/ShareLink/ShareLinkView.swift:245 | .chat shareLink.whatsapp.title | messages |
| Calendar/Day/CalendarDayOffView.swift:53 | .moon  | agenda |
| Calendar/Day/CalendarLinkCard.swift:35 | .link  | agenda |
| Calendar/WeekGlance/WeekGlanceContent.swift:120 | .clock  | agenda |
| Calendar/WeekGlance/WeekGlanceContent.swift:129 | .calendar  | agenda |
| Calendar/WeekGlance/WeekGlanceContent.swift:137 | .bell  | agenda |
| Calendar/WeekGlance/WeekGlanceContent.swift:144 | .clients  | clients |
| Clients/Cards/ActionRow.swift:67 | .download clients.import | clients |
| Clients/Form/ClientDeleteDataRow.swift:32 | .trash clientEdit.deleteData.title | clients |
| Clients/Form/ClientEditView.swift:178 | .box  | clients |
| Clients/Form/ClientEditView.swift:184 | .box  | clients |
| Clients/Form/ClientEditView.swift:197 | .clients clientEdit.merge.title | clients |
| Clients/Form/ClientEditView.swift:202 | .share clientEdit.exportData.title | clients |
| Clients/Form/NewClientView.swift:51 | .download clientForm.import.title | clients |
| Clients/Import/Steps/ImportSourcesView.swift:41 | .clients import.source.contacts.title | clients |
| Clients/Import/Steps/ImportSourcesView.swift:46 | .document import.source.spreadsheet.title | clients |
| Clients/Profile/History/RecordEventRow.swift:59 | .chat yesterday · Check-in | messages |
| Clients/Profile/History/RecordEventRow.swift:65 | .shield 3 Mar 2025 · Health form | forms |
| Clients/Profile/History/RecordTimelineRow.swift:64 | .calendar 2 de dez. · Atendimento | clients |
| Clients/Profile/History/RecordTimelineRow.swift:72 | .close 12 de nov. · Falta | agenda |
| Clients/Profile/Info/AboutClientCard.swift:65 | .user  | clients |
| Credentials/CredentialsContentView.swift:133 | .globe credentials.showToggle | rest |
| Credentials/Rows/CredentialRow.swift:17 | .star  | rest |
| FollowUps/FollowUpsContentView.swift:129 | .calendar home.today.requests | agenda |
| Forms/Builder/FormBuilderPointsSection.swift:50 | .list  | forms |
| Forms/FormsLibraryContentView.swift:137 | .shield forms.health.title | forms |
| Forms/Page/ArchivedFormsContentView.swift:63 | .archive  | forms |
| Forms/Page/FormPageContentView.swift:153 |  | forms |
| Forms/Review/FormResponseReviewContentView.swift:151 | .user  | clients |
| Forms/Rows/FormDraftRow.swift:15 | .pencil  | forms |
| Forms/Rows/FormLibraryRow.swift:19 | .document  | forms |
| Forms/Rows/FormTemplateRow.swift:18 | .document  | forms |
| Forms/Sheets/NewFormSheet.swift:23 | .plus formsNew.blank | forms |
| Forms/Sheets/NewFormSheet.swift:36 | .document  | forms |
| Help/HelpView.swift:108 | .mail help.contact | rest |
| Help/HelpView.swift:115 | .chat help.feedback | rest |
| Help/HelpView.swift:134 | .share help.diagnostics | rest |
| Help/Rows/AccessibilityFeedbackRow.swift:46 | .accessibility help.accessibility | rest |
| Home/Cards/HomeHeldClientsCard.swift:24 | .userPlus  | clients |
| Home/Cards/HomePageOfflineCard.swift:19 | .globe  | agenda |
| Home/Cards/HomeReachOutCard.swift:26 | .repeatArrows home.reachOut.open | messages |
| Home/Cards/HomeRecordsCard.swift:36 | .bell home.records.seeAll | clients |
| Home/Cards/HomeRecordsCard.swift:51 |  | clients |
| Home/Cards/HomeRegistrationCard.swift:21 | .userPlus  | rest |
| Home/Cards/HomeTodayCard.swift:28 | .bell home.seeAll | rest |
| Home/HomeContentView.swift:275 | .calendar home.seeAll | agenda |
| Home/HomeContentView.swift:297 | .calendar weekGlance.title | agenda |
| Home/QuickAccess/QuickAccessSheet.swift:164 | .lock more.lockNow | rest |
| Home/QuickAccess/QuickAccessSheet.swift:169 | .sliders quickAccess.allSettings | rest |
| Home/QuickAccess/QuickAccessSheet.swift:193 | .bookingPage, .availability | agenda |
| Home/QuickAccess/QuickAccessSheet.swift:194 | .recordFields | clients |
| Home/QuickAccess/QuickAccessSheet.swift:195 | .services, .products, .plan, .notifications, .languageRegion | rest |
| Home/Rows/HomeCountRow.swift:37 | .chat Reminders ready to send | messages |
| Home/Rows/HomeCountRow.swift:38 | .calendar Week at a glance | agenda |
| Home/Rows/HomePendingRow.swift:22 | .calendar home.today.requests | agenda |
| Home/Rows/HomePendingRow.swift:31 | .clock home.today.waitlist | agenda |
| Home/Rows/HomePendingRow.swift:40 | .chat home.today.reminders | messages |
| Home/Rows/HomePendingRow.swift:48 | .document home.today.unfinished | clients |
| Integrations/IntegrationsContentView.swift:64 | .calendar integrations.apple | agenda |
| Integrations/IntegrationsContentView.swift:76 | .calendar integrations.appleSwitch | agenda |
| Integrations/IntegrationsContentView.swift:87 | .chat integrations.whatsapp | messages |
| Integrations/IntegrationsContentView.swift:95 | .link integrations.instagram | agenda |
| Integrations/IntegrationsContentView.swift:110 | .userPlus integrations.import | clients |
| More/MoreView.swift:110 | .star more.row.plan | rest |
| More/MoreView.swift:115 | .bell more.row.notifications | rest |
| More/MoreView.swift:118 | .link more.row.integrations | rest |
| More/MoreView.swift:121 | .shield more.row.privacy | rest |
| More/MoreView.swift:124 | .help more.row.help | rest |
| More/MoreView.swift:137 | .scissors more.row.services | rest |
| More/MoreView.swift:140 | .box more.row.products | rest |
| More/MoreView.swift:144 | .globe more.row.bookingPage | agenda |
| More/MoreView.swift:150 | .clock more.row.availability | agenda |
| More/MoreView.swift:155 | .star more.row.credentials | rest |
| More/MoreView.swift:168 | .chat more.row.quickReplies | messages |
| More/MoreView.swift:186 | .document more.row.forms | forms |
| More/MoreView.swift:192 | .sliders more.row.recordFields | clients |
| More/MoreView.swift:198 | .list more.row.personalization | clients |
| More/MoreView.swift:204 | .tag more.row.tags | clients |
| More/MoreView.swift:210 | .download more.row.import | clients |
| More/MoreView.swift:226 | .user more.row.account | rest |
| More/MoreView.swift:231 | .lock more.lockNow | rest |
| Onboarding/SetupPreviewRow.swift:18 | .sparkle Preview setup | rest |
| Personalization/SavedAnswersContentView.swift:40 | .box personalization.products | rest |
| Personalization/SavedAnswersContentView.swift:77 |  | clients |
| Privacy/Advanced/PrivacyAdvancedSection.swift:31 | .key privacy.recoveryKey | rest |
| Privacy/Advanced/PrivacyAdvancedSection.swift:54 | .repeatArrows privacy.inboxKey.replace | rest |
| Privacy/PrivacyContentView.swift:85 | .phone privacy.where.phone | rest |
| Privacy/PrivacyContentView.swift:87 | .cloud privacy.where.icloud | rest |
| Privacy/PrivacyContentView.swift:90 | .globe privacy.where.servers | rest |
| Privacy/PrivacyContentView.swift:92 | .shield privacy.where.analytics | rest |
| Privacy/PrivacyContentView.swift:95 | .lock privacy.inboxKey.title | rest |
| Privacy/PrivacyContentView.swift:145 | .camera privacy.photos | clients |
| Privacy/PrivacyContentView.swift:162 | .download privacy.exportAll | rest |
| Privacy/PrivacyContentView.swift:168 | .user privacy.perClient | clients |
| Privacy/PrivacyContentView.swift:173 | .clock privacy.retention | rest |
| Privacy/PrivacyContentView.swift:197 | .document  | rest |
| Products/Rows/ProductRow.swift:19 | .box  | rest |
| QuickReplies/Rows/QuickReplyRow.swift:18 | .chat  | messages |
| RecoveryKey/RecoveryKeyContentView.swift:114 | .download recoveryKey.saveToFiles | rest |
| RecoveryKey/RecoveryKeyContentView.swift:121 | .print recoveryKey.print | rest |
| Services/AddOns/Rows/AddOnRow.swift:32 | .sparkle  | rest |
| Services/ServicesContentView.swift:188 |  | rest |
| Shared/Agenda/ToClose/VisitsToCloseContent.swift:68 | .clock  | agenda |
| Shared/FormLink/FormSendFormList.swift:74 | .document  | forms |
| Shared/Readiness/ReadinessChecklist.swift:69 | .link readiness.link | agenda |
| Shared/Readiness/ReadinessChecklist.swift:77 | readiness.place | agenda |
| Shared/Readiness/ReadinessChecklist.swift:84 | .scissors readiness.services | rest |
| Shared/Readiness/ReadinessChecklist.swift:91 | .clock readiness.hours | agenda |
| Shared/Readiness/ReadinessChecklist.swift:98 | .chat clientWhatsApp.title | messages |
| Shared/Workplace/AddressSearchSheet.swift:29 | .mapPin  | agenda |
| Shared/Workplace/WorkplaceAddressRow.swift:59 | .mapPin  | agenda |
| Team/TeamView.swift:21 | .clients book | agenda |
| Team/TeamView.swift:23 | .document history | clients |
| Team/TeamView.swift:25 | .image photos | clients |
| Team/TeamView.swift:27 | .sliders services | rest |
| Treatment/Rows/SavedStepRow.swift:57 | .calendar Agendar retorno | agenda |
| Treatment/Rows/SavedStepRow.swift:59 | .bell Lembrar amanhã de falar com Marina | messages |
| Treatment/Rows/VisitChangeRow.swift:68 | .scissors Limpeza de pele profunda | rest |
| Treatment/Rows/VisitChangeRow.swift:70 | .layers Limpeza mensal | clients |
| Treatment/Steps/SavedStepView.swift:137 | .photoStack visitForm.next.createPost | clients |
| Treatment/Steps/SavedStepView.swift:147 | .chat visitForm.next.aftercare | messages |
| Treatment/Steps/SavedStepView.swift:153 | .calendar visitForm.saved.book | agenda |
| Treatment/Steps/SavedStepView.swift:161 | .check appointment.action.complete | agenda |
| Treatment/Steps/SavedStepView.swift:167 | .alert alerts.mailbox.checkin.logReaction | clients |
| Treatment/Steps/SavedStepView.swift:172 | .bell  | messages |
| Treatment/Steps/VisitFormStepView.swift:127 | .scissors  | rest |
| Treatment/Steps/VisitFormStepView.swift:133 | .layers  | clients |
| Welcome/Support/WelcomeFeature.swift:32 | .memory, .visits | clients |
| Welcome/Support/WelcomeFeature.swift:33 | .day, .link | agenda |
| Clients/Profile/History/RecordTimelineLine.swift:175 | .visit | clients |
| Clients/Profile/History/RecordTimelineLine.swift:176 | .pendingRecord | clients |
| Clients/Profile/History/RecordTimelineLine.swift:177 | .notHeld | agenda |
| Clients/Profile/History/RecordTimelineLine.swift:178 | .incident | clients |
| Clients/Profile/History/RecordTimelineLine.swift:179 | .checkin, .waitingCheckin | messages |
| Clients/Profile/History/RecordTimelineLine.swift:180 | .healthForm | forms |
| Clients/Profile/History/RecordTimelineLine.swift:181 | .formAnswer | forms |
| Clients/Profile/History/RecordTimelineLine.swift:182 | .formLink | forms |
| Clients/Profile/History/RecordTimelineLine.swift:183 | .change | clients |
| Appointments/Support/AppointmentAction+Display.swift:23 |  | agenda |

Kept as they are: choice cards and empty-state drawings (`IconTile(icon:isChosen:)`), `LabelBadge`, `StatusChip`, tags, avatars, notices, `BeforeVisitPart`'s small icons (no tile), `FormLinkStepMark` and `RecordTrailRow` (states), `RememberChip`, the green plan strips (`SessionPlanCard`, `VisitPlanRow`, `AppointmentChips`) and message previews, and the seals of whole screens (`LockedView`, `OrganizingStepView`, `ListeningStepView`). Coral for a row that deletes: `account.delete`, `clientEdit.deleteData`.
Booking site (`web/`): not changed here.
