# App Store metadata: Français (`fr`)

App Store Connect localization: **French (France)**. Markets: France, Belgique, Suisse romande, Luxembourg (wave 3, D65).
Written by bellohub-marketing-writer in wave 5 ST-01 (2026-11-27), adapted from the English master (`en.md`).
State: `needs_review` (D41: no native reader yet). True to the launch build with iCloud sync on (D102, LP-08): records stay on
the iPhone and in her own iCloud, encrypted, and in its backup; the backup key is not a feature (D63). Terms follow `docs/strings/glossary.csv` and
docs/07 §4. Every count below was computed by script (characters as App Store Connect counts them); recount if you edit.

| Field | Text | Length |
|---|---|---|
| Name | Bello Hub : RDV et clients | 26 / 30 |
| Subtitle | Agenda et dossiers clients | 26 / 30 |
| Keywords | esthétique,institut,coiffure,ongles,cils,sourcils,barbier,maquillage permanent,massage,rendez-vous | 98 / 100 |
| Promotional text | « Une dispo demain ? » Désormais, il suffit d'envoyer votre lien. Vos clients réservent en ligne, et chaque rendez-vous, photo et note reste privé sur votre iPhone. | 164 / 170 |

## Description (3655 / 4000)

```text
Bello Hub, à vos côtés à chaque étape.

« Une dispo demain ? » arrive pile quand vous avez les mains prises. Un client fidèle vous parle d'une allergie à garder en tête dans six semaines. Bello Hub répond au premier message avec votre lien de réservation et vous remet le second sous les yeux au prochain rendez-vous.

Pour la beauté et l'esthétique en indépendant : esthétique, coiffure, ongles, cils et sourcils, maquillage, barbier, tatouage et maquillage permanent, massage. En institut, en salon ou à domicile.

VOTRE JOURNÉE EN UN COUP D'ŒIL
• Les rendez-vous du jour, les demandes à traiter et les rappels à envoyer, sur l'Accueil
• Agenda du jour et de la semaine avec vos créneaux libres ; horaires, pauses et jours de repos réglés une fois
• Rappels prêts la veille : chacun ouvre WhatsApp avec le texte écrit, il ne reste qu'à appuyer sur Envoyer
• Vos rendez-vous aussi dans Calendrier Apple, noms masqués si vous préférez
• Un rendez-vous marqué terminé par erreur ? Touchez Annuler

UN LIEN QUI PREND LES RÉSERVATIONS PENDANT QUE VOUS TRAVAILLEZ
• Vos clients réservent depuis votre lien, dans n'importe quel navigateur : sans app, sans mot de passe
• Réservation directe ou sur validation, avec vos propres règles d'annulation
• Confirmation par e-mail et rappel la veille
• Liste d'attente pour les créneaux libérés, et protection contre les rendez-vous manqués avec la limite que vous fixez
• Partagez le lien ou son QR code partout où vos clients vous cherchent

UN DOSSIER QUI SE SOUVIENT DE CHAQUE CLIENT
• Avant de commencer : ce que vous avez noté, comme une allergie, et le dernier rendez-vous, sur un seul écran
• Historique des rendez-vous, notes, habitudes et programmes de soins
• Photos avant et après rangées avec le rendez-vous, jamais dans votre pellicule
• Fiche santé remplie avant le rendez-vous, qui arrive scellée sur votre iPhone
• La fiche de soin reste modifiable 24 heures ; ensuite, les changements s'ajoutent en corrections datées
• Relances selon l'intervalle de chaque prestation, et les clients sans retour récent
• Importez depuis vos contacts ou un tableur ; exportez un dossier en PDF, ou toutes vos données

LA CONFIDENTIALITÉ DÈS LA CONCEPTION
• Vos dossiers restent sur votre iPhone et dans votre iCloud, chiffrés par l'app, et s'ouvrent sur un nouvel iPhone avec le même compte Apple
• La fiche santé est scellée dans le navigateur du client : Bello Hub ne peut pas la lire
• Verrouillage Face ID ; l'écran verrouillé n'affiche jamais le nom d'un client
• Pas de pub, pas de pistage, pas de mesure d'audience
• Bello Hub organise ce que vous notez. Il ne donne jamais d'avis médical

POUR CHAQUE FAÇON D'UTILISER L'IPHONE
VoiceOver avec rotors, Contrôle vocal, les plus grandes tailles de texte, Texte en gras, Augmenter le contraste, Afficher les contours, Réduire les animations et Mode sombre.

AUCUN ENCAISSEMENT
Bello Hub n'encaisse aucun paiement et n'émet aucune facture. Afficher vos tarifs est facultatif.

BELLO HUB PRO
Vos 10 premiers dossiers clients sont gratuits ; les clients supprimés comptent aussi. Ensuite, Bello Hub Pro, mensuel ou annuel, supprime la limite, et rien de ce que vous avez déjà n'est jamais bloqué. Le paiement est débité de votre compte Apple à la confirmation de l'achat. L'abonnement se renouvelle automatiquement, sauf si vous le désactivez au moins 24 heures avant la fin de la période en cours. Gérez-le ou résiliez-le dans les réglages de votre compte App Store.

Aide : https://bellohub.app/help
Accessibilité : https://bellohub.app/accessibility
Conditions d'utilisation : https://bellohub.app/terms
Politique de confidentialité : https://bellohub.app/privacy
```

## What's new in 1.0 (317 / 4000)

App Store Connect does not ask for release notes on a first version; keep this for the first update's notes or the launch e-mail.

```text
Bienvenue dans Bello Hub. Cette première version réunit votre agenda, un lien de réservation que vos clients ouvrent dans n'importe quel navigateur, un dossier privé pour chaque client avec photos avant et après, la fiche santé remplie avant le rendez-vous et Bello Hub Pro une fois vos 10 dossiers gratuits utilisés.
```

## TestFlight: what to test (1982 / 4000)

```text
Merci de tester Bello Hub. Suivez ces étapes dans l'ordre et dites-nous où vous avez hésité ou ce que vous attendiez :

1. Connectez-vous avec Apple et terminez la configuration : votre métier, votre région, vos prestations et vos horaires.
2. Dans Plus > Page de réservation, choisissez votre adresse et touchez Passer en ligne. Ouvrez votre lien (bellohub.app/votre-nom) dans Safari ou sur un autre téléphone et réservez comme un client : un code arrive d'abord par e-mail, puis la confirmation.
3. Dans Alertes, acceptez ou refusez une demande de réservation. Essayez une demande de déplacement et la liste d'attente.
4. Ajoutez un client à la main ou depuis vos contacts. Depuis son dossier, touchez Envoyer la fiche santé, remplissez-la comme le client et regardez-la arriver dans Alertes.
5. Ouvrez le rendez-vous : consultez Avant de commencer, prenez des photos avant et après et enregistrez la fiche de soin. Marquez-le terminé, puis touchez Annuler.
6. Activez le Verrouillage Face ID dans Plus > Confidentialité et sécurité, et Calendrier Apple dans Plus > Intégrations.
7. Vous avez un deuxième iPhone avec le même compte Apple ? Connectez-vous à Bello Hub dessus et vérifiez que vos clients y sont.
8. Après votre 10e client, abonnez-vous à Bello Hub Pro avec votre compte Sandbox (les achats TestFlight ne sont pas facturés).
9. Si vous utilisez VoiceOver, Contrôle vocal ou un grand texte, faites une journée normale avec et dites-nous ce qui vous a gêné.
10. Pour finir : Plus > Compte > Supprimer le compte supprime votre compte et ses données sur le serveur.

Bon à savoir sur cette version :
• La connexion se fait uniquement avec Apple.
• Vos dossiers restent sur cet iPhone et dans votre iCloud, chiffrés par l'app.
• Les messages ouvrent WhatsApp avec le texte prêt ; c'est vous qui les envoyez.
• Les notes vocales et l'IA ne font pas partie de cette version.
• Les e-mails de réservation partent de agenda@mail.bellohub.app. S'il en manque un, dites-le-nous.
```

## Bello Hub Pro (subscription localization)

No free trial and no introductory offer (D33, D42): the first 10 client registrations are free, then the plan.

| Field | Text | Length |
|---|---|---|
| Group display name | Bello Hub Pro | 13 / 30 |
| Monthly: display name | Mensuel | 7 / 30 |
| Yearly: display name | Annuel | 6 / 30 |
| Description (both plans) | Dossiers clients illimités | 26 / 45 |

## Screenshot captions

One line over each screenshot, in this order. The raw screens come from `LocalizationScreenshotUITests`
(`<localization>-<screen>.png`); number 7 needs a Before you start capture the test does not take yet (ST-02).

| # | Screen | Caption | Length |
|---|---|---|---|
| 1 | booking-page | « Une dispo demain ? » Envoyez votre lien. | 42 |
| 2 | booking-request | Des réservations à toute heure. Vous décidez. | 45 |
| 3 | home | Votre journée en un coup d'œil | 30 |
| 4 | calendar (week) | Chaque rendez-vous, chaque créneau libre | 40 |
| 5 | client | Souvenez-vous de chaque client | 30 |
| 6 | privacy | Vos dossiers restent sur votre iPhone | 37 |
| 7 | before you start (new capture) | Ce que vous avez noté, avant de commencer | 41 |
