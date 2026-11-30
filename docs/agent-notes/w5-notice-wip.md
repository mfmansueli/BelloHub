# w5-notice (NOTICE-1) WIP, 2026-11-30

Paused by the coordinator (max 4 agents). Branch flow/w5-notice, worktree .claude/worktrees/w5-notice.

## Done (committed)
- Step 1 (booking site levels) merged earlier.
- Step 2 code: every "now" row of docs/plans/notice-levels.md applied (see its Status paragraph and D125a):
  StatusLine title, NoticePriority/NoticeCandidate/NoticeLevel, InlineNotice/ErrorNotice small L3, OfflineBanner,
  SyncNoticeBanner and TimeZoneNoticeCard removed (SyncNoticeLine, time-zone row on Home), one notice place per
  screen with pure Support types + Swift Testing suites (Home, Calendar, booking page, share link, availability,
  credentials, add-ons, booking/reschedule requests, scheduling warnings, block-time done).
- UI tests updated for moved identifiers (TimeZoneNotice, Account, Publish, Inbox, Onboarding, BookingPageReview...).
- SwiftLint clean on the whole project; check-ui-patterns and check-project-settings green.
- DESIGN.md, docs/08, docs/04, D125a, plan status updated. layout-tweaks merged (KIT-1 + APPT-1), no conflicts.

## Not yet verified (next steps, in order)
1. git merge layout-tweaks again.
2. scripts/test.sh fast (never ran: the Mac-wide lock was busy for ~85 min). Fix compile errors / failures in one pass
   (the two sub-agents' edits were never compiled).
3. scripts/test.sh only BelloHubUITests/TimeZoneNoticeUITests BelloHubUITests/InboxUITests BelloHubUITests/AccountUITests
   (+ PublishUITests if time).
4. Snapshots: scripts/test.sh snapshots InlineNoticeSnapshotTests ClientKitSnapshotTests.
5. Shots (pt-BR, en, de, ar; default/AX3; light/dark; SE/Pro Max) of Home, Calendar, Booking page, Delete account,
   Booking request, New appointment warnings; review, fix once, reshoot; copy to the scratchpad w5-notice-shots/.
6. Optional cleanup: unused keys timeZoneNotice.headline/.follows, bookingSettings.requirements.pendingTitle,
   account.saved, languageRegion.saved; copy review of syncNotice.pageOutOfDate ("See Booking page in More" now
   repeats the line's "View") by bellohub-copywriter + translator.
7. Final report (<= 12 lines, pt-BR).
