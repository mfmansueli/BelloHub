# W7b strings (2026-12-12)

For the copy pass. W7b added no key.

## Reused key, wider context
| Key | English | pt-BR | New context |
|---|---|---|---|
| `more.row.bookingPage.pausedUntil` | Paused until %@ | Em pausa até %@ | Also the status line of the booking link card on Booking page and Quick access (MR-BB14), besides the More row and the Accepting bookings row. The translator comment says so now. The words already match MR-BB14 in copy-more-2026-12.md. |

## Removed keys
154 keys that nothing names any more (app, both test targets, scripts, web, firebase; literal and dynamic prefixes)
left the batches and the catalog (`merge-strings.py --prune`). Most are the old Products, Personalization / saved
answers, Record history, intake, Knowledge and C1/C2 leftovers. See commits "W7b A2" for the list. One key waits for
W6: `privacy.inboxKey.title`.
