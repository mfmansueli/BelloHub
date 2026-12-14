# Owner's final session (after W8): everything that needs his hands or his yes

Kept by the coordinator. One session, booked with the owner first ([[feedback-owner-test-sessions]]). Check `brctl quota` on his iPhone first (iCloud nearly full, 2026-12-09).

## Deploy and merge
**Done 2026-12-13/14:** PR #32 merged and deployed (deploy/prod/20261213-163303); PR #33 (final canvas pass, app only) merged 2026-12-14. B3 answered by D360 (the D59 functions stay until after v1).

- The one PR of W2–W8 (stacked branch from feat/w2-foundation) and the one deploy: `scripts/deploy-firebase.sh prod all --yes` from a clean worktree at origin/main. Ships: MD server (W1, D340–D348 + the security-review fixes), page preview (D280), F web (D281, D282), cancelled-link page (#33), everything after.
- B3 (W7): remove the D59 functions after v1? If yes, the deploy deletes them (a function deletion needs his explicit yes).

## Hands-on tests
- Two-iPhone approval (W6): new iPhone asks, the other shows the same 6 digits, Face ID approves; "It's not me"; remove a device (local drop only, nothing erased elsewhere); an expired request says "Ask again".
- Spare key (the recovery key, renamed so it never reads as Apple's own Recovery Key) saved through AutoFill: the offer appears once after setup; in Passwords, search for "bellohub" (works only after the DNS record below).
- Sign out on Locked and back in: Face ID is asked first (D349f, SEC-15).
- Booking page preview (BB11) on his real page.

## Accounts and DNS
**Postponed to just before the January launch (owner, 2026-12-13):** the AutoFill host below, and with it the spare-key AutoFill test above.

- A DNS record for the AutoFill-only host `keys.bellohub.app` (D349a): it serves only apple-app-site-association (web/autofill-host/, deployed with the Firebase deploy as its own hosting site; security review 2026-12-11: no pages on that host, so no password field can be offered the key). Steps, in this order: (1) his yes to create the Hosting site `bellohub-keys` on bello-hub (`firebase hosting:sites:create bellohub-keys`, or the console); (2) the coordinator adds web/autofill-host/hosting.json to firebase.json and deploys that site; (3) in the console, Hosting › bellohub-keys › Add custom domain `keys.bellohub.app`: it shows the DNS records he adds at the domain registrar; (4) once verified, the coordinator checks https://keys.bellohub.app/.well-known/apple-app-site-association. Until it resolves, saving the spare key to Passwords fails quietly (the offer says so).

## Legal (his yes)
- A new version of the Terms and of the accessibility statement: both still describe the 12-word backup key D203 removed. The new version describes the spare key (Passwords) and the device approval. The fr text must not reuse "clé de secours" (now Apple's own word). Published versions stay as they are; this is a new version.

## Publishing (January 2027, owner decision 2026-12-12: nothing before then)
- Paste the 1.0 listing (docs/store/*.md) only when the W8 release candidate is the build under review.
- Pro subscription description in App Store Connect still says "Unlimited client registrations" (13 locales); proposed: "Unlimited clients and your own forms".
- Declare the Accessibility Nutrition Labels at 1.0.
- Submit for review.

## Cleanup answers (W7), with the recommended answer
**Decided by the coordinator 2026-12-14 (D360), by these recommended answers.**
- B2 portal: keep. B4 AI code: keep. B5 handoff files: archive.

## Informational (decided by the coordinator)
- Re-sealing the vault under a new key after a leak is left for after launch (no users; containment = remove unknown devices + revoke sessions).
