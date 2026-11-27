# w5-t7b (wave 5, T7 second half): copy pass over the TS-06 keys

Branch flow/w5-t7b, from flow-completeness (d5a26ff7). Batch: Config/Locale/strings/w5-ts6.json (10 keys) and a check of
weekGlance.title as the Calendar toolbar button (AX-F1). Same voice as T7a (docs/agent-notes/w5-t7a.md) and the
per-language toast table in docs/07 §4.5. `python3 scripts/merge-strings.py` and `scripts/check-strings.sh --final`
pass (3277 keys). iOS build and tests not run (no Swift logic changed; three defaultValues follow the English, and the
tests read the computed texts, not literals).

## English master changes (before -> after)

| Key | Where | Before | After | Why |
|---|---|---|---|---|
| toast.signIn.codeSentAgain | Sign in, code step, after Send the code again | Code sent again | New code sent | Firebase sends a new code (the old one stops working); "again" let her type the first one |
| toast.storage.stillClosed | Storage unavailable, Try again that fails | Couldn't open your records | Still couldn't open your records | The screen title already says it; the toast's news is that the retry ran and failed |
| toast.onboarding.servicesTakenOff | Setup, profession turned off (Undo) | Services removed with it | Its services removed too | Natural English; "its" points at the card she just turned off, "too" says the card went first |

Swift defaultValues changed with them (CP-01): SignInViewModel, StorageUnavailableView, OnboardingFeedback. Quotes in
DESIGN.md (Toasts on entry), docs/flows/entry-and-account.md and docs/plans/toasts.md (E04) follow.

Unchanged English: toast.session.signedInAgain "Signed in again", signOut.unsentChanges (one/other), serviceRemoved
"Service removed", putBack "Restored" (VoiceOver), serviceNotAdded "Couldn't add the service", finishFailed "Couldn't
finish the setup", bookingSetupNotSaved "Couldn't save your booking page details" (39).

## Localization-only changes (same English)

| Language | Key | Before | After | Why |
|---|---|---|---|---|
| pt-BR | toast.session.signedInAgain | Sessão iniciada de novo | Você entrou de novo | pt-BR app says Entrar / Sair (sessionExpired.title *Entre de novo*); *sessão iniciada* is pt-PT |
| it | toast.session.signedInAgain | Accesso eseguito di nuovo | Accesso effettuato di nuovo | iOS Italian *Accesso effettuato* |
| pt-BR | signOut.unsentChanges | Sair agora apaga essa alteração | Se você sair agora, ela será apagada | read as a translation; spoken order |
| pt-PT | signOut.unsentChanges | Terminar sessão agora elimina-a | Se terminar sessão agora, é eliminada | same |
| es-MX, es | signOut.unsentChanges | se borra / se borran | se borrará / se borrarán | a consequence, future |
| it | signOut.unsentChanges | viene eliminata | verrà eliminata | same |
| fr | signOut.unsentChanges | Vous déconnecter maintenant la supprime | Si vous vous déconnectez maintenant, elle sera supprimée | the infinitive subject is not French |
| tr | signOut.unsentChanges | oturumu kapatırsanız | çıkış yaparsanız | the button is *Çıkış yap* (more.signOut) |
| hi | signOut.unsentChanges | हट जाएगा | मिट जाएगा | deleted, not removed (storage.unavailable.message *मिटाया*) |
| ar | signOut.unsentChanges | six agreement forms | {"*": count form} *عدد التغييرات التي لم تُرسَل بعد: %lld.* | T7a's ar plural rule (toast.waitlist.offeredAll); the dual *%lld تغييران* read wrong with a digit |
| pt-PT, fr | toast.onboarding.putBack | Reposto / Rétabli | Restaurado / Restauré | same English, same words (toast.clients.restored) |
| pt-BR, pt-PT, it, de, hi | toast.onboarding.bookingSetupNotSaved | (no possessive) | sua / a sua / tua / deiner / आपके | "your booking page" keeps the possessive (T7a) |
| all | the three changed English keys | | new texts per the table in docs/07 §4.5 | Done: *Novo código enviado, Neuer Code gesendet, تم إرسال رمز جديد*; problem with *ainda / aún / ancora / toujours / immer noch / hâlâ / masih / अब भी / لا يزال يتعذّر* |

## weekGlance.title as the Calendar button

Reads right as a button in all 14: it is the screen's own name, a noun phrase as iOS uses for a link that opens a
screen, and Voice Control users say what they see (*Esta semana, Questa settimana, Diese Woche, Bu hafta, Minggu ini,
इस सप्ताह, هذا الأسبوع*). Longest is it *Questa settimana* (16 characters) next to two icon buttons. hi *इस सप्ताह* is
the oblique form, the usual heading form in Hindi and the one weekGlance.backToThisWeek already pairs with. No change.

## Open questions

1. **Calendar "This week" next to the Day / Week picker** (product/UX, not words): a button that says "This week" beside
   a "Week" segment can read as "jump to the current week" rather than "open the week overview". If it confuses on the
   device, a different title for the screen (for example "Week at a glance") would change both; not done here because it
   is the screen's name in every language and DESIGN.md chose it.
2. **hi** onb.profession.title *आप क्या काम करते हैं?* is masculine plural-respectful; fine as polite आप, but the translator
   may want to confirm (outside this batch).
3. **es-MX** signOut.unsentChanges keeps *aún no se ha enviado* (present perfect); Mexican Spanish often says *aún no se
   envió*. Both read native; kept parallel with es.
4. **de** *Zugehörige Leistungen ebenfalls entfernt* (40) for "Its services removed too": *Ihre Leistungen* would read as
   the formal "your". Translator may prefer *Leistungen dazu ebenfalls entfernt*.

## Flags (product decisions): none

No text promises delivery ("New code sent" says it was sent, not received), none names a client, none judges health.
