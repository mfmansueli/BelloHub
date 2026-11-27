# w5-copy7: copy pass on the iCloud sync keys (w5-lp8.json) and the Impressum row (w5-imp.json)

Branch `flow/w5-copy7` from `flow-completeness` a6f370df. English first, then the twelve written localizations (es-419
and en-GB derived). Facts from docs/06 §4.5 and docs/agent-notes/w5-lp8.md: every vault column is a CloudKit encrypted
value (end to end, keys in her iCloud Keychain), the sensitive part is also sealed by the app, the iPhone backup's
operational part has Apple's backup protection only. Wording kept inside docs/06 §12 and in line with w5-icl (legal
"sensitive parts encrypted by the app", web help "encrypted ... health details are sealed so only you can read them").

## Changed (English master, then every localization)

| Key | Where | Before (en) | After (en) | Why |
|---|---|---|---|---|
| privacy.icloud.status.signedOut | Privacy, In your iCloud row | Not syncing. Sign in to iCloud in Settings to keep a copy there | Not syncing. In Settings, sign in to iCloud and turn it on for Bello Hub | The state also covers iCloud off for the app; she was told to sign in while already signed in |
| privacy.icloud.status.full | same row | ... until there's space | ... until you free up space | Says what she can do |
| privacy.icloud.status.error | same row | It tries again on its own | Bello Hub tries again on its own | "It" had no subject; same voice as syncNotice.waiting |
| privacy.where.icloud.note | Privacy footnote | ... sealed by the app. The key that opens them ... | ... , encrypted. The keys that open them ... | Names and visit times are CloudKit encrypted values, not sealed by the app: "encrypted" is true of all of it; two key sets, both in iCloud Keychain |
| help.topic.whereData.answer | Help | sealed so only you can read them (everything) | encrypted, and in your iPhone backup; health details are sealed so only you can read them | The backup's operational part is not end to end without ADP; matches the web help (w5-icl) |
| onb.welcomeBack.message / messageWithLink | About you, welcome back (no iCloud) | They come back from iCloud once this iPhone uses the Apple Account you had before ... | Sign in to iCloud with the Apple Account you used before and they come back on their own, or restore a backup ... | Shown when the iPhone has no iCloud: the next step first. Swift defaultValue updated |
| onb.welcomeBack.iCloud.message | About you, waiting | ... when this iPhone uses the same Apple Account. On Wi-Fi it takes a few minutes | If this iPhone is signed in to iCloud with the Apple Account you used before ... It can take a few minutes | No time promise (photos can take longer); "same" as what was unclear |
| onb.welcomeBack.iCloud.foundMessage | About you, found | carry on where you left off | pick up where you left off | American English |
| otherWorkspace.erase.confirmMessage | Other workspace, erase dialog | ... from the iCloud it syncs with, for good. Signed in with this Apple Account, you cannot export them. | ... for good from this iPhone and from the iCloud it's signed in to. You can't export them while signed in with this Apple Account. | Plainer; locales used "data / registros / dati / données / Daten / catatan" for records: now the glossary's client-record word |

pt-BR for the same keys: "Sem sincronizar. Em Ajustes, entre no iCloud e deixe o Bello Hub ativado"; "... até você liberar
espaço"; "O Bello Hub tenta de novo sozinho"; "Fichas e fotos são sincronizadas com o seu iCloud privado, criptografadas. O
que as abre fica nas suas Chaves do iCloud." (avoids "as chaves ... nas Chaves do iCloud"); "Entre no iCloud com a Conta
Apple que você usava e elas voltam sozinhas, ou restaure um backup ..."; "Se este iPhone estiver conectado ao iCloud com a
Conta Apple que você usava ..."; "... são apagados para sempre deste iPhone e do iCloud conectado a ele".

## Locale-only fixes (English unchanged)

- privacy.icloud.status.offline: pt-BR "são sincronizadas" (not the intransitive "sincronizam"); tr "bağlantı geri geldiğinde".
- privacy.icloud.status.off: tr verb added ("duruyor"); id "dan di cadangannya".
- syncNotice.iCloudFull and status.full: fr *saturé*, as iOS says of iCloud storage.
- help.topic.whereData.answer de: "Bello-Hub-Server speichern nur Buchungen" (was "halten").

## Reviewed, kept as they are

privacy.icloud.status.synced, .syncing, .offline (en), .off, privacy.where.icloud, syncNotice.iCloudFull (en),
onb.welcomeBack.iCloud.looking, .foundTitle, .open, consent.subtitle, health.forms.footnote, consent.document.hint,
clientEdit.deleteData.dialogMessage, help.topic.deleteClient.answer, account.delete.offer.message,
account.delete.done.deviceOnly, account.delete.done.server, toast.clients.deleted (35 characters),
onb.signIn.create.subtitle (shown only with a phone provider), and privacy.legal.impressum in w5-imp.json (de
*Impressum*, fr *Mentions légales*, it *Note legali*, es/pt *Aviso legal*, tr *Künye*: correct in every market).

iOS names used per localization: iCloud Keychain = Chaves do iCloud / Porta-chaves em iCloud / Llavero de iCloud /
Portachiavi iCloud / trousseau iCloud / iCloud-Schlüsselbund / iCloud Anahtar Zinciri / Rantai Kunci iCloud / iCloud कीचेन /
سلسلة مفاتيح iCloud; Settings = Ajustes (pt-BR, es), Definições, Configuración (es-MX), Impostazioni, Réglages,
Einstellungen, Ayarlar, Pengaturan, सेटिंग्ज़, الإعدادات; Apple Account per LANG-04.

## Other files

- BelloHub/Screens/Onboarding/Steps/WelcomeBackNotice.swift: defaultValue of onb.welcomeBack.messageWithLink.
- BelloHubUITests/ICloudSyncUITests.swift: the signed-out row now contains "sign in to iCloud" (lowercase).
- DESIGN.md: the Privacy sync states and the footnote description.

## Flags (not decided here)

1. Web `info.help.delete.a` ("Your clients and records leave your iPhone") is now incomplete: lp8 confirms account
   deletion also removes the iCloud copy. It could say "leave your iPhone and your iCloud" in 12 web localizations
   (w5-icl open question 1); left for the web pass.
2. `privacy.icloud.status.off` and the help answer say "in its backup" / "in your iPhone backup": true only when her
   iPhone backup is on (docs/06 §12 allows the phrase). Kept.

## Checks

python3 scripts/merge-strings.py; scripts/check-strings.sh --final: passed. No web strings changed.
