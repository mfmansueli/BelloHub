# Agent notes: flow/booking (flow-completeness, 2026-11-25)

Worktree .claude/worktrees/flow-booking, branch flow/booking. Strings for this slice: Config/Locale/strings/flow-booking.json
(merge with scripts/merge-strings.py; the coordinator re-runs `scripts/merge-strings.py --prune` after merging slices).

## Item 1: BUSINESS-SETUP-01, 02, 16 (done)
- PublishPayloads.blocker(_:pageExists:) gates only the first publish. A live page with no active service is published
  as not taking bookings (PublishPayloads.profile(previousServices:), closedReason, offlineProfile in
  PublishPayloads+Offline.swift), listing the services it showed this session or, after a relaunch, the whole catalog
  (the web shows them disabled).
- PublishState gains .stopped (after "Take page offline", remembered per user in DefaultsKey.publishingStoppedUserID,
  cleared on go online / sign-out / account deletion) and .blocked(PublishFailure) (live, takes no bookings).
- PublishStatusText: More row "Offline" / "Needs attention" (blocked, or a non-retryable failure on a live page);
  link card texts for both; PublishBlockedNotice (Booking settings + Share link) with a Services door (MoreRoute.services).
- Tests: PublishingServiceLiveTests (new), PublishPayloadsTests, PublishStatusTextTests, stop test updated.
- SERVER: contracts/profile.ts requires services.min(1). The client never sends 0 unless her catalog is empty (every
  service deleted). Coordinator: relax to allow 0 services when booking.acceptingBookings is false, so "Take page
  offline" works even then. Done in wave 5 (w5-jserver 9624cc3b): 0 services allowed when acceptingBookings is false.

## Item 2: D-D workplace optional (done)
- PublishPayloads.firstPublishBlocker(slug:services:) is the one rule (publisher + checklist VM). PublishFailure.needsWorkplace
  and its string removed. Checklist row says "Optional. Add it if clients come to you."; pending message rewritten.
- Server: location is already optional in contracts/profile.ts (PublicProfileInputSchema location optional). No change.

## Item 3: D-E + CALENDAR-APPOINTMENTS-03 / CROSS-SYSTEM-03 (done)
- ManualBookingRegistrationRule.applies(pageIsLive:clientPhone:) is the one rule; ClientLinkService.registersManualBooking
  reads it with isBookingPageLive (wired in AppDependencies.connected() to PublishingService.state.isLive).
- NewAppointmentViewModel skips registration silently; the queued retry (InboxServices.retryManualBooking) drops the
  action and clears the issue; InboxServices.clearSkippedManualBookings() (RootView, stage .app, after publishing.start)
  clears stuck warnings on visits from a year back to two years ahead (AppointmentService.clearManualBookingIssues).
- Tests: ManualBookingRegistrationRuleTests, ManualBookingSkipTests.
- Not done (out of D-E scope): registering earlier unlinked manual visits when she goes online later.

## Item 4: CALENDAR-APPOINTMENTS-07 / CROSS-SYSTEM-04 (done, unit tests only)
- Appointment.moveRefusal (LinkMoveRefusal: attemptedStart, reason timeTaken/refused, refusedAt), cleared by a new move
  (AppointmentTransitions.rescheduled) or "Keep this time".
- BookingSyncService.didFinish routes (.moveBookingByOwner, .failed) to +RefusedMoves.didRefuseMove: marks the visit
  (AppointmentService.markMoveRefused), refreshes refusedMoves, syncs (the importer restores the server time).
- MoveRefusedNotice on the visit detail; Alerts "Needs your attention" (BookingAttentionAlerts + BookingAttentionCards),
  refreshed on appear; the section counts in the Alerts empty state.
- Tests: BookingSyncRefusedMoveTests. No UI test (needs a fake-server scenario that refuses a move): left for later.
- ASSUMPTION-3: "an alert is raised" = an Alerts tab card (and, in item 6, the tab badge), not a local notification.

## Item 5: T6 (CLIENTS-HEALTH-02, CALENDAR-APPOINTMENTS-06, BUSINESS-SETUP-15) (done)
- OutboundAction.Kind.setOnlineBookingStopped(phone:stopped:) (aggregate contact:<phone>, idempotent) sent by
  OutboundQueue through InboxRepository.setOnlineBookingStopped (moved from BookingRepository, which had no caller).
- BookingSyncService+OnlineBooking (OnlineBookingSwitching): setOnlineBookingStopped, allowOnlineBookingAgain
  (resetNoShowCount then stop=false), onlineBookingState(phone:) = sent / waiting (in queue) / failed / noPhone.
- ClientRegistrationService.register sends OnlineBookingSwitch.changes(from:to:) after a save (wired in
  AppDependencies.connected()); NoShowHistoryViewModel.resetCountAsync sends allowOnlineBookingAgain.
- UI: OnlineBookingStatusNote in ClientEditBookingSection and NoShowHistoryContentView.
- Tests: OnlineBookingSwitchTests, BookingSyncOnlineBookingTests, ClientRegistrationServiceTests (new case),
  NoShowHistoryViewModelTests (new case), RemoteInboxRepositoryTests (schema).
- Server: owner/setOnlineBookingStopped.ts and markNoShow reset exist; no change needed.

## Item 6: T7 visibility (CROSS-SYSTEM-13, HOME-INBOX-15, CALENDAR-APPOINTMENTS-08, HOME-INBOX-07, 10, 17) (done)
- SyncNotice (pure) + SyncNoticeBanner (OfflineBanner gained an `icon` parameter) on Home and Calendar. Built from
  OutboundQueue.waitingOn/pending and PublishingService.state. SyncStatusService was not reused: it tracks the vault's
  iCloud sync, which is off (D-C).
- Alerts: BookingActivity (pure, from InboxSnapshot.unseenChanges, 7-day window, 8 items) + BookingActivityCards;
  BookingAttentionAlerts.adding(conflicts:snapshot:) for overlaps (BookingSyncService.conflicts); AlertsBadge (pure)
  on the Alerts tab in MainView (one `.badge` and one optional environment read).
- BookingSyncService: `visitIDs` (booking id -> visit) from the last import; after her own outbound change is
  taken, a sync then markSeen so it never shows as activity.
- No routing/push work.
- Tests: SyncNoticeTests, BookingActivityTests (kinds, window, limit, seen, badge, overlaps), AlertBlockIDsTests,
  BookingSyncServiceTests.ownChangeIsSeen.

## UI tests (coordinator request)
- BookingStatusUITests.testAMoveTheBookingSiteRefusesIsShownOnTheVisit (new `-uiInbox refusesMove` scenario in
  UITestInboxRepository: Bianca's booking, every move refused as conflict).
- InboxUITests.testBookingActivityIsShownAndCanBeMarkedSeen.
- ClientsUITests.testStoppingOnlineBookingWithoutAPhoneSaysItIsOnlyInTheApp.
- PublishUITests.testGoOnlineFromShareLinkThenStop now expects "Offline" after Stop (BUSINESS-SETUP-16).
- Fix found by them: notices given an identifier from outside are now `.accessibilityElement(children: .contain)`, so
  their buttons keep their own identifiers (moveRefused, publishBlocked, onlineBookingStatus).
- Passed: PublishUITests, BookingStatusUITests, InboxUITests, ClientsUITests, MailboxAlertsUITests. UISmoke unchanged.

## Assumptions
- ASSUMPTION-1: German strings use "du" like the rest of the app catalog; scripts/check-strings.py --final enforces
  du for app texts (the task text said "Sie", which would fail the check).
- ASSUMPTION-2: a live page with no active service lists its previously shown (or all catalog) services, disabled on the
  web, rather than holding the publish back.
