# W7b strings (2026-12-12)

For the copy pass. English from the coordinator / the copywriter's W7 notes (md-step6-copy-notes.md "W7 copy pass");
the other localizations are W7b drafts (spare-key words from docs/07 §4.32). es-419 and en-GB are derived.

| Key | Status | English | pt-BR |
|---|---|---|---|
| `publish.status.pausedUntil` | new | Paused until %@. Clients can still message you from this link. | Em pausa até %@. Os clientes ainda podem escrever para você por este link. |
| `publish.status.paused` | reworded | Paused. Clients can still message you from this link. | Em pausa. Os clientes ainda podem escrever para você por este link. |
| `recoveryKey.credentialUser` | reworded | %@ · Bello Hub spare key | %@ · chave de recuperação do Bello Hub |
| `deviceAccess.rateLimited` | reworded | Too many requests for now. Try again in %@. | Muitos pedidos por enquanto. Tente de novo em %@. |

All twelve authored localizations are in `Config/Locale/strings/s8-publish.json` and `md-keys.json`.
`more.row.bookingPage.pausedUntil` ("Paused until %@") is unchanged and now only the More row and the Accepting
bookings row use it.

check-strings.py gained two rules: the spare-key keys (`recoveryKey.*`, `deviceAccess.approve.useRecoveryKey`,
`account.delete.done.*Key`) never use Apple's Recovery Key word of their language, and `deviceApproval.expired` quotes
`deviceAccess.expired.newNumber` letter for letter.

## Removed keys
163 keys that nothing names any more (app, both test targets, scripts, web, firebase; literal and dynamic prefixes)
left the batches and the catalog (`merge-strings.py --prune`): the old Products, Personalization / saved answers,
Record history, intake, Knowledge and C1/C2 leftovers, plus `privacy.inboxKey.title` after W6 merged.
