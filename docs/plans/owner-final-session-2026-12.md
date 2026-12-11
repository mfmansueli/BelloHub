# Owner's final session (after W8): everything that needs his hands or his yes

Kept by the coordinator. One session, booked with the owner first ([[feedback-owner-test-sessions]]). Check `brctl quota` on his iPhone first (iCloud nearly full, 2026-12-09).

## Deploy and merge
- The one PR of W2–W8 (stacked branch from feat/w2-foundation) and the one deploy: `scripts/deploy-firebase.sh prod all --yes` from a clean worktree at origin/main. Ships: MD server (W1, D340–D348 + the security-review fixes), page preview (D280), F web (D281, D282), cancelled-link page (#33), everything after.
- B3 (W7): remove the D59 functions after v1? If yes, the deploy deletes them (a function deletion needs his explicit yes).

## Hands-on tests
- Two-iPhone approval (W6): new iPhone asks, the other shows the same 6 digits, Face ID approves; "It's not me"; remove a device (local drop only, nothing erased elsewhere).
- Recovery key saved through AutoFill (Passwords app).
- Booking page preview (BB11) on his real page.

## Accounts and DNS
- A DNS record for the AutoFill-only host that serves apple-app-site-association (security review 2026-12-11: no pages on that host, so no password field can be offered the key).

## Publishing (App Store, only with his yes)
- Paste the 1.0 listing (docs/store/*.md) only when the W8 release candidate is the build under review.
- Pro subscription description in App Store Connect still says "Unlimited client registrations" (13 locales); proposed: "Unlimited clients and your own forms".
- Declare the Accessibility Nutrition Labels at 1.0.
- Submit for review.

## Cleanup answers (W7), with the recommended answer
- B2 portal: keep. B4 AI code: keep. B5 handoff files: archive.

## Informational (decided by the coordinator)
- Re-sealing the vault under a new key after a leak is left for after launch (no users; containment = remove unknown devices + revoke sessions).
