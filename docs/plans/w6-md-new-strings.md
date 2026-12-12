# W6 multi-device app: strings beyond the LANG-64 draft

The W6 app build (D349) needed five strings the copy draft did not have. They are drafted in every authored
localization and merged (Config/Locale/strings/md-keys.json, `needs_review`); es-419 and en-GB are derived. For the
copywriter and translator to settle in their next pass.

### `deviceApproval.showNumber`

W6 (D349c). K7, on her device that already has the key, when the request sheet opened by itself (the app came to the front) rather than from the push. The button asks for the 6-digit number; only then does this device join the request, so a device she merely opened never joins. Glossary number (deviceApproval.compare).

| Language | Text |
|---|---|
| en | Show the number |
| pt-BR | Mostrar o número |
| pt-PT | Mostrar o número |
| es-MX | Mostrar el número |
| es | Mostrar el número |
| it | Mostra il numero |
| fr | Afficher le numéro |
| de | Nummer anzeigen |
| tr | Numarayı göster |
| id | Tampilkan nomornya |
| hi | नंबर दिखाएँ |
| ar | إظهار الرقم |

### `deviceApproval.cannotApprove`

W6 (D349d). K7, in place of the Approve button, when this iPhone has no passcode, so it cannot confirm it is her (Face ID needs a passcode). Settings is the iOS app name in each language.

| Language | Text |
|---|---|
| en | To approve a new device, set a passcode on this iPhone in Settings. |
| pt-BR | Para aprovar um novo aparelho, crie um código neste iPhone em Ajustes. |
| pt-PT | Para aprovar um novo dispositivo, defina um código neste iPhone em Definições. |
| es-MX | Para aprobar un dispositivo nuevo, configura un código en este iPhone en Configuración. |
| es | Para aprobar un dispositivo nuevo, configura un código en este iPhone en Ajustes. |
| it | Per approvare un nuovo dispositivo, imposta un codice su questo iPhone in Impostazioni. |
| fr | Pour approuver un nouvel appareil, définissez un code sur cet iPhone dans Réglages. |
| de | Um ein neues Gerät freizugeben, lege auf diesem iPhone in „Einstellungen“ einen Code fest. |
| tr | Yeni bir cihazı onaylamak için bu iPhone’da Ayarlar’dan bir kod belirleyin. |
| id | Untuk menyetujui perangkat baru, atur kode sandi di iPhone ini lewat Pengaturan. |
| hi | नए डिवाइस को मंज़ूरी देने के लिए, इस iPhone की सेटिंग्स में पासकोड सेट करें। |
| ar | للموافقة على جهاز جديد، يلزم ضبط رمز مرور لهذا الـiPhone من «الإعدادات». |

### `recoveryKey.offer.failed`

W6 (D349e). K11, under the offer, when iOS did not save the recovery key to Passwords (the system sheet failed; declining it says nothing). She can tap Save to Passwords again.

| Language | Text |
|---|---|
| en | It wasn't saved to Passwords. Try again. |
| pt-BR | Não foi salva no Senhas. Tente de novo. |
| pt-PT | Não foi guardada em Palavras-passe. Tente novamente. |
| es-MX | No se guardó en Contraseñas. Intenta de nuevo. |
| es | No se ha guardado en Contraseñas. Inténtalo de nuevo. |
| it | Non è stata salvata in Password. Riprova. |
| fr | Elle n’a pas été enregistrée dans Mots de passe. Réessayez. |
| de | Er wurde nicht in „Passwörter“ gespeichert. Versuch es noch einmal. |
| tr | Parolalar’a kaydedilmedi. Tekrar deneyin. |
| id | Belum tersimpan ke Kata Sandi. Coba lagi. |
| hi | “पासवर्ड” में सेव नहीं हुई। फिर से कोशिश करें। |
| ar | لم يتم الحفظ في «كلمات السر». يُرجى المحاولة مرة أخرى. |

### `account.delete.done.removeKey`

W6 (security checklist 8). On the last screen of deleting her account, when she saved her recovery key in the Passwords app from this iPhone. Removes it; iOS asks her first. Glossary recovery key; Passwords is the iOS app name (recoveryKey.offer.save).

| Language | Text |
|---|---|
| en | Remove recovery key from Passwords |
| pt-BR | Remover a chave de recuperação do Senhas |
| pt-PT | Remover a chave de recuperação de Palavras-passe |
| es-MX | Quitar la llave de recuperación de Contraseñas |
| es | Quitar la clave de recuperación de Contraseñas |
| it | Rimuovi la chiave di recupero da Password |
| fr | Retirer la clé de secours de Mots de passe |
| de | Wiederherstellungsschlüssel aus „Passwörter“ entfernen |
| tr | Kurtarma anahtarını Parolalar’dan kaldır |
| id | Hapus kunci pemulihan dari Kata Sandi |
| hi | “पासवर्ड” से रिकवरी कुंजी हटाएँ |
| ar | إزالة مفتاح الاسترداد من «كلمات السر» |

### `account.delete.done.recoveryKey`

W6 (security checklist 8). On the last screen of deleting her account, when her saved recovery key could not be removed from here (she declined iOS's question, or it failed). Says where she can delete it herself.

| Language | Text |
|---|---|
| en | Your recovery key is still in the Passwords app, under bellohub.app. You can delete it there. |
| pt-BR | Sua chave de recuperação continua no app Senhas, em bellohub.app. Você pode apagá-la por lá. |
| pt-PT | A sua chave de recuperação continua na app Palavras-passe, em bellohub.app. Pode apagá-la aí. |
| es-MX | Tu llave de recuperación sigue en la app Contraseñas, en bellohub.app. Puedes borrarla ahí. |
| es | Tu clave de recuperación sigue en la app Contraseñas, en bellohub.app. Puedes borrarla ahí. |
| it | La tua chiave di recupero è ancora nell’app Password, sotto bellohub.app. Puoi eliminarla da lì. |
| fr | Votre clé de secours est toujours dans l’app Mots de passe, sous bellohub.app. Vous pouvez l’y supprimer. |
| de | Dein Wiederherstellungsschlüssel ist noch in der App „Passwörter“ unter bellohub.app. Dort kannst du ihn löschen. |
| tr | Kurtarma anahtarınız hâlâ Parolalar uygulamasında, bellohub.app altında. Oradan silebilirsiniz. |
| id | Kunci pemulihanmu masih ada di app Kata Sandi, di bawah bellohub.app. Kamu bisa menghapusnya di sana. |
| hi | आपकी रिकवरी कुंजी अब भी “पासवर्ड” ऐप में bellohub.app के अंतर्गत है। आप उसे वहाँ से हटा सकते हैं। |
| ar | لا يزال مفتاح الاسترداد في تطبيق «كلمات السر» ضمن bellohub.app، ويمكن حذفه من هناك. |

## Notes for the copy pass

- **"Get a new number" (coordinator point 3).** K20 has two buttons: `deviceAccess.expired.newNumber` ("Get a new
  number") when a number was shown, and `deviceAccess.expired.askAgain` when the request lapsed before any number.
  `deviceApproval.expired` quotes the first, which is the one the new device shows after a number; the two agree.
- **`recoveryKey.saved.message`, `recoveryKey.use.message`, `recoveryKey.use.otherDevices`, `recoveryKey.use.wrong`
  and `account.delete.done.recoveryKey` say "under bellohub.app".** The AutoFill host is `keys.bellohub.app` (D349a); check how
  Passwords lists it and change the five rows if it shows the subdomain.
- **`deviceAccess.allHere.message`** is parked with K2/K3 (D349b, docs/plans/md-step6-parked-strings.json); its
  second count is visit records, as LANG-64 assumed. It needs the three plural substitutions when a build shows it.
- **`common.ok`** was dropped; `common.done` is used.
- The device list in `deviceAccess.approve.message` is joined on the iPhone with a disjunctive list format in the
  interface language (`DeviceModelName.list`), never by the server.
- **SEC-07 on "Replace form key"** reuses `deviceAccess.recentSignIn` ("Sign in again to change your key. It's how we
  know it's you."): check it reads right there too (the form key is a key).
