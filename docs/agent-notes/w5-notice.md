# w5-notice (NOTICE-1), 2026-11-30

Branch flow/w5-notice, worktree .claude/worktrees/w5-notice. Notice levels (D125, D125a) on the booking site (step 1)
and in the app outside the client areas being rebuilt (step 2).

## Done
- Kit: StatusLine title, NoticeLevel/NoticeCandidate/NoticePriority (one pure ordering rule), InlineNotice and
  ErrorNotice as the small level-3 card; OfflineBanner, SyncNoticeBanner and TimeZoneNoticeCard removed
  (SyncNoticeLine; the time-zone row everywhere).
- One notice place per screen, each with a pure Support type and a Swift Testing suite: Home, Calendar, booking
  page, share link, availability, credentials, add-ons, booking and reschedule requests, scheduling warnings,
  block-time result. Delete account keeps the billing fact visible (App Store 5.1.1(v)).
- The next-step card (Home "Your booking page is not online yet", Calendar "Fill this day") is not a notice
  (coordinator, 2026-11-30; DESIGN.md).
- Copy: syncNotice.pageOutOfDate; account.delete.upcoming.title is a full sentence (copywriter + translator).
- UI tests moved to the new ids, plus HealthUITests/HealthAuditUITests/HealthMinorUITests on the SEG-1/2 segmented
  and menu choices (consent kind, patch hours, patch result).
- NoticeLevelsReviewUITests: review shots (skipped without TEST_RUNNER_SCREENSHOT_DIR).

## Left
- Unused keys to drop at integration: timeZoneNotice.headline, timeZoneNotice.follows,
  bookingSettings.requirements.pendingTitle, account.saved, languageRegion.saved.
- Client areas (Profile, Treatment, Records, Health, Appointments, Forms, ...) get their levels with their rebuild.
