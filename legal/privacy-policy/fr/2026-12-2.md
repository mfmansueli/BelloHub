---
document: privacy-policy
localization: fr
region: France
version: 2026-12-2
status: draft
framework: RGPD + Loi Informatique et Libertés
structure: gdpr-core + annex FR
review: LEGAL-REVIEW
---
# Politique de confidentialité

En vigueur depuis {{EFFECTIVE_DATE}}. Cette politique couvre l'app Bello Hub et les pages de réservation sur {{WEB_BASE_URL}}. La partie A est la partie commune, identique dans toutes les langues européennes. La partie B est l'annexe nationale pour la France.

# Partie A. Partie commune

## A1. Qui nous sommes
Bello Hub est exploité par {{OPERATOR_NAME}}, {{OPERATOR_ADDRESS}}. Pour toute aide et toute question sur vos données, écrivez à {{OPERATOR_EMAIL}}. Nous avons deux rôles. Pour le compte du professionnel lui-même, nous sommes responsable du traitement. Pour les réservations et les informations sur les clients qu'un professionnel conserve dans Bello Hub, **le professionnel est le responsable du traitement et nous sommes son sous-traitant**, et nous agissons sur ses instructions, selon l'accord de traitement des données de nos conditions.

## A2. Ce qui reste sur l'iPhone du professionnel
Tout ce qu'un professionnel conserve sur un client se trouve sur l'iPhone du professionnel : réponses de santé, questionnaires santé et réponses aux formulaires du professionnel lui-même, suivis de consentement (photos ou fichiers des versions papier, et consentements signés par lien avec leur signature et, s'il est demandé, un selfie), notes, allergies, photos des soins, et les photos et fichiers envoyés par un client. L'app chiffre les parties sensibles avec une clé conservée dans le trousseau iCloud du professionnel, jamais chez nous. Tant que le professionnel utilise iCloud sur l'iPhone, les dossiers sont aussi synchronisés avec l'iCloud du professionnel (CloudKit, d'Apple), les parties sensibles restant chiffrées par l'app ; un nouvel iPhone connecté au même compte Apple les retrouve ainsi. Les dossiers chiffrés font aussi partie de la sauvegarde de l'iPhone du professionnel (dans iCloud, avec la sauvegarde iCloud, ou sur un ordinateur). Bello Hub n'en garde aucune copie et nos serveurs ne les détiennent jamais sous une forme lisible.

## A3. Ce que conservent nos serveurs
- **Le professionnel :** l'identifiant « Se connecter avec Apple » et l'e-mail partagé par Apple (il peut s'agir d'une adresse relais privée) ; l'adresse de la page de réservation, le pays, la langue et le fuseau horaire ; le profil public qu'il choisit de publier (nom, nom de l'activité, photo, présentation, ville, formations, prestations et prix, règles, le WhatsApp pour les clients et, s'il le choisit, l'adresse) ; horaires de travail et créneaux occupés (les horaires seulement, sans données de clients) ; jetons de notification ; réglages du compte. L'abonnement est vérifié sur l'iPhone, avec Apple ; nous ne recevons aucune donnée de paiement.
- **Un client qui réserve en ligne :** nom, téléphone portable, e-mail (vérifié par un code), la prestation, les options et le nombre d'accompagnants, l'horaire, une courte note facultative, le statut de la réservation, les demandes de liste d'attente, les demandes de déplacement ou d'annulation, un signalement de retard et la langue. Quand le professionnel ajoute un rendez-vous à la main alors que la page de réservation est en ligne, les mêmes données (l'e-mail est facultatif) sont hébergées pour que le client reçoive un lien personnel.
- **Pour reconnaître un client qui revient :** pour chaque professionnel, une empreinte à clé du numéro de portable du client (pas le numéro lui-même), le nombre de réservations, les absences ou annulations tardives notées par le professionnel, si la réservation en ligne est bloquée pour cette personne, si le client compte dans les inscriptions gratuites du professionnel et la date du dernier questionnaire santé, pour ne pas en redemander un avant 12 mois.
- **Ce qu'un client envoie scellé :** un questionnaire santé, les réponses à l'un des formulaires du professionnel lui-même avec les photos et fichiers qu'il demande, un consentement signé par lien, un suivi après le soin (comment cela se passe, une note et une photo facultatives) et des demandes sur ses données. Le client peut remplir le questionnaire santé du professionnel après avoir réservé, depuis la confirmation ou le lien personnel, ou depuis un lien que le professionnel envoie ; les formulaires et consentements propres au professionnel arrivent par un lien que le professionnel envoie à ce client (A4). Tout est chiffré dans le navigateur du client avec la clé du professionnel, et nous ne pouvons pas le lire. Nous savons seulement que quelque chose a été envoyé, quand, de quel type d'élément il s'agit, et sa taille approximative.
- **Un lien de formulaire ou de consentement :** les questions du formulaire ou le texte du consentement (le texte du professionnel lui-même, jamais les réponses d'un client), sa version, s'il demande un selfie, combien de photos et de fichiers il accepte et, quand le lien concerne un rendez-vous, la date et l'heure de ce rendez-vous (jamais le client ni la prestation). Nous notons aussi quand il a reçu une réponse et une empreinte de chaque élément scellé reçu, pour qu'un même élément ne soit jamais accepté deux fois.
- **Journaux de sécurité :** ce qui s'est passé et quand (par exemple un changement de clé ou la suppression d'un compte), avec une référence pseudonyme et sans contenu.
- **Rien d'autre.** Aucun identifiant publicitaire, aucune mesure d'audience, aucun cookie de suivi, aucun rapport de plantage qui lit du texte.

## A4. Photos, fichiers et consentements envoyés par lien
Un professionnel peut envoyer à un client un lien vers l'un de ses propres formulaires ou consentements. Ce que le client envoie par ce lien est scellé dans son navigateur, élément par élément, avec la clé du professionnel : seul l'iPhone du professionnel peut l'ouvrir, pas Bello Hub.
- **Photos et fichiers.** Un formulaire peut demander des photos (par exemple de la zone à traiter) ou des fichiers (un PDF ou une image, comme un résultat d'analyse). Rien n'est envoyé tant que le client n'a pas coché une case qui l'autorise. Avant qu'une photo ou une image quitte l'appareil, la page la réduit et en retire la localisation et les informations de l'appareil photo ; un PDF est envoyé tel quel. Les éléments volumineux attendent, scellés, dans notre stockage de fichiers jusqu'à ce que l'iPhone du professionnel les récupère.
- **Consentements.** Le texte d'un consentement est celui du professionnel : Bello Hub ne rédige aucun texte de consentement et ne juge pas de sa validité. Le client le lit, saisit ses nom et prénom, coche « J'ai lu et j'accepte » et signe du doigt (ou, s'il ne peut pas dessiner, avec son nom saisi). Pour une personne de moins de 18 ans, c'est un parent ou un tuteur qui signe, en donnant son propre nom et en indiquant s'il s'agit de la mère, du père ou d'un autre tuteur. Le consentement signé conserve la version et une empreinte du texte exact affiché, le nom, la signature, la langue et l'heure de la signature.
- **Le selfie.** Certains consentements demandent aussi un selfie, pris sur le moment avec la caméra frontale (une photo de la galerie ne peut pas être utilisée) ; pour un mineur, c'est le parent ou le tuteur qui signe qui le prend. Le professionnel en décide pour chaque consentement, sauf pour les injections esthétiques, où l'app le demande toujours. Il sert uniquement à montrer qui a signé, si le consentement est un jour contesté. Une photo du visage est une donnée sensible : le selfie est donc petit (720 pixels de côté au plus), ne contient ni localisation ni informations de l'appareil photo, et elle est scellée avec la signature. Aucun visage n'est analysé, mesuré, comparé ni reconnu, ni par nous ni par l'app, et aucun scan du visage n'est effectué ni aucun gabarit biométrique créé.
- **Où tout est conservé.** Dans le dossier du client sur l'iPhone du professionnel (et dans l'iCloud du professionnel, A2) : les photos, marquées comme envoyées par le client, les fichiers, avec les fichiers du client, et le consentement signé, avec sa signature et son selfie. Ils sont effacés avec le client. Supprimer le client supprime aussi de nos serveurs les liens que le professionnel lui a envoyés et tout ce qui y attend encore.

## A5. Dans le navigateur du client
La page de réservation enregistre dans le navigateur la langue choisie ; après une réservation confirmée par code, un jeton qui permet à ce navigateur de ne plus saisir le code la fois suivante sur cette page (90 jours, effacé avec « Oublier cet appareil »), avec l'e-mail pour lequel il a été émis ; et, pendant la réservation, les choix faits jusque-là (prestation, horaire, nom, portable) dans le stockage de l'onglet, que le navigateur efface à la fermeture de l'onglet. Les réponses de santé, les codes et les liens personnels ne sont jamais enregistrés dans le navigateur. Nous n'utilisons aucun cookie.

## A6. E-mails et WhatsApp
- Les e-mails de réservation partent de agenda@mail.bellohub.app : le code de vérification ; la confirmation ou « demande reçue » ; une demande acceptée ou refusée ; un rendez-vous déplacé ou annulé ; une modification refusée ; un rappel la veille ; et, quand le professionnel ne répond pas à une demande sous 48 heures ou avant l'horaire, un avis indiquant qu'elle n'a pas été confirmée à temps, avec un lien pour choisir un autre horaire. Ils ne contiennent que les éléments de la réservation (quoi, quand, où, le lien personnel, les règles), jamais d'informations de santé.
- Les réponses à ces e-mails arrivent à notre adresse d'assistance ({{OPERATOR_EMAIL}}), pas au professionnel. Pour joindre le professionnel, utilisez le bouton WhatsApp ou les coordonnées de la page de réservation.
- La page de réservation affiche le WhatsApp du professionnel. Le toucher ouvre WhatsApp avec un message prérempli ; cette conversation a lieu entre le client et le professionnel, sur WhatsApp et selon les conditions de WhatsApp, et ne passe pas par Bello Hub. Si le code n'arrive pas, le client peut confirmer avec le professionnel sur WhatsApp : la réservation reste une demande non vérifiée, avec une courte référence, et elle est libérée au bout de 24 heures si le professionnel ne l'accepte pas.
- Nous n'envoyons pas de SMS.

## A7. Pourquoi nous les utilisons, et sur quelle base
- Pour fournir l'app et les pages de réservation, remettre au professionnel, scellés, les formulaires, photos, fichiers et consentements signés qu'un client lui envoie, vérifier les e-mails et envoyer les e-mails ci-dessus : exécution d'un contrat (article 6, paragraphe 1, point b), du RGPD).
- Pour sécuriser le service, prévenir les abus et corriger les problèmes : intérêt légitime (point f)).
- Pour respecter nos obligations légales : point c).
- Pour les réservations et les informations sur les clients, y compris ce qu'un client envoie par lien, nous sommes sous-traitant : la base légale est celle du professionnel. Les informations de santé sont des catégories particulières de données (article 9) ; lorsqu'elles sont traitées, c'est sur la base retenue par le professionnel, en général le consentement explicite du client. Pour les photos et les fichiers, il s'agit en général du consentement que le client donne en cochant la case avant de les envoyer. Bello Hub ne fournit aucun texte de consentement.
- La signature et le selfie servent uniquement à montrer qui a signé un consentement. La base du professionnel est en général son intérêt légitime à pouvoir le prouver (article 6, paragraphe 1, point f)). Une photo du visage n'est une donnée biométrique au sens de l'article 4, point 14), du RGPD que si elle fait l'objet d'un traitement technique spécifique permettant d'identifier une personne, ce que ni nous ni l'app ne faisons. Si elle est tout de même traitée comme une catégorie particulière de données, la base est la constatation, l'exercice ou la défense d'un droit en justice (article 9, paragraphe 2, point f)), ou le consentement explicite de la personne qui signe (article 9, paragraphe 2, point a)) lorsque le professionnel s'appuie sur celui-ci.
Nous ne vendons pas de données personnelles et ne les partageons pas à des fins publicitaires.

## A8. Qui traite des données pour nous (sous-traitants ultérieurs)
- Google (Firebase et Google Cloud : base de données, fonctions, authentification, hébergement, notifications et stockage de fichiers), avec nos serveurs dans l'Union européenne ; et le service de messagerie de Google, qui héberge notre boîte d'assistance.
- Resend, qui achemine nos e-mails, configuré sur sa région européenne.
- Apple, pour « Se connecter avec Apple », l'acheminement des notifications et la facturation sur l'App Store. iCloud (où les dossiers sont synchronisés), le trousseau iCloud et les sauvegardes de l'iPhone sont des services Apple du professionnel lui-même.
Ils ne traitent les données que pour fournir leur service et sont liés par des conditions de traitement des données. Nous prévenons les professionnels dans l'app avant d'en ajouter ou d'en remplacer un.

## A9. Transferts hors d'Europe
Nos serveurs sont dans l'Union européenne. Lorsqu'un prestataire peut accéder à des données depuis un autre pays, nous nous appuyons sur une décision d'adéquation ou sur des clauses contractuelles types et les mesures supplémentaires qu'elles exigent. Les réponses de santé et les dossiers des clients n'arrivent jamais lisibles sur nos serveurs.

## A10. Durée de conservation
- Réservations, demandes liées et lien personnel : jusqu'à 7 jours après le rendez-vous.
- Une demande à laquelle le professionnel ne répond pas : libérée au bout de 24 heures si elle n'est pas vérifiée, sinon au bout de 48 heures, et dans tous les cas à l'horaire du rendez-vous.
- Liste d'attente : jusqu'à 7 jours après le dernier jour demandé.
- Enveloppes scellées, photos, fichiers et consentements signés compris : effacées dès que l'iPhone du professionnel les reçoit, et au plus tard 30 jours après leur envoi (y compris de notre stockage de fichiers).
- Liens de formulaire et de consentement : ils acceptent des réponses pendant 30 jours et sont supprimés 7 jours plus tard, ou plus tôt si le professionnel annule le lien.
- Jeton du navigateur pour les clients qui reviennent : 90 jours. Codes de vérification : 30 minutes.
- L'empreinte des clients qui reviennent (A3) : jusqu'à ce que le professionnel supprime ce client ou le compte.
- Journaux de sécurité : environ 13 mois.
- Supprimer un client efface ses données des serveurs, y compris les liens que le professionnel lui a envoyés et tout ce qui y attend encore. Supprimer le compte efface tout sous 30 jours, puis des sauvegardes de nos serveurs dans les 7 jours qui suivent. Les journaux techniques du serveur ne contiennent pas de données personnelles.
- Le professionnel décide combien de temps il conserve les dossiers sur l'iPhone et dans iCloud, selon les règles de sa profession.

## A11. Sécurité
Les champs sensibles sont chiffrés sur l'appareil, les connexions sont chiffrées, la base de données refuse tout accès direct et les pages qui scellent les formulaires, les photos, les fichiers et les signatures sont servies depuis notre propre domaine avec une politique de contenu stricte ; seules nos propres pages peuvent utiliser la caméra. Aucun système n'est parfaitement sûr : si notre serveur était compromis, une page qui scelle ce qu'envoie un client pourrait, en théorie, être modifiée. Nous réduisons ce risque par les contrôles décrits dans nos notes de sécurité, mais nous n'affirmons pas que ce soit impossible. Les notifications n'indiquent que l'événement (une nouvelle réservation, du nouveau de la part d'un client, un consentement signé), jamais le client ni ce qu'il a envoyé.

## A12. Intelligence artificielle
Bello Hub n'envoie rien des dossiers à aucun service d'intelligence artificielle. Quand un professionnel importe son propre formulaire (une photo, un PDF ou un fichier Word), l'iPhone en lit le texte et, sur les iPhone où Apple Intelligence est activé, le modèle d'Apple présent sur l'iPhone propose les questions ; sinon, une règle simple s'en charge. Seules les lignes de ce formulaire sont utilisées, jamais rien sur un client, et rien ne quitte l'iPhone. Le professionnel vérifie chaque question avant de l'enregistrer. L'app ne pose pas de diagnostic et ne donne pas de conseil sur les soins.

## A13. Vos droits
Vous pouvez demander l'accès, la rectification, l'effacement, la limitation, la portabilité et vous opposer au traitement, et vous pouvez retirer un consentement à tout moment, sans effet sur ce qui a été fait avant. Un client peut utiliser la page « Vos informations » de sa réservation ou s'adresser au professionnel, responsable de ses données ; nous aidons le professionnel à répondre. Les professionnels peuvent utiliser l'app ou écrire à {{OPERATOR_EMAIL}}. Nous répondons sous un mois. Vous pouvez introduire une réclamation auprès de l'autorité de contrôle indiquée en partie B. Exercer vos droits n'a jamais de conséquence négative pour vous.

## A14. Mineurs
Le service s'adresse aux professionnels et aux clients de 18 ans ou plus. Un parent ou un tuteur peut réserver pour un mineur et remplir le questionnaire santé à sa place, en indiquant son nom. Un consentement que le professionnel envoie par lien est signé par le parent ou le tuteur, qui prend aussi le selfie lorsqu'il est demandé (A4) ; tout autre consentement pour le soin d'un mineur est recueilli en personne par le professionnel.

## A15. Modifications
Lorsque nous modifions cette politique de manière importante, nous le signalons dans l'app et sur cette page avant que la modification s'applique, et nous conservons les versions précédentes.

# Partie B. Annexe nationale : France

## B1. Textes applicables
Le RGPD et la loi n° 78-17 du 6 janvier 1978 relative à l'informatique, aux fichiers et aux libertés s'appliquent.

## B2. Autorité de contrôle
L'autorité de contrôle est la Commission nationale de l'informatique et des libertés (CNIL), www.cnil.fr, auprès de laquelle vous pouvez introduire une réclamation.

## B3. Directives après le décès
Vous pouvez définir des directives relatives à la conservation, à l'effacement et à la communication de vos données après votre décès, en écrivant à {{OPERATOR_EMAIL}}.

## B4. Données de santé
Nos serveurs ne détiennent jamais de données de santé lisibles : seules circulent des enveloppes chiffrées que nous ne pouvons pas ouvrir. La question de savoir si la certification d'hébergeur de données de santé (HDS) s'applique à ces enveloppes reste à confirmer par un avocat.

## B5. Mineurs
La loi fixe à 15 ans l'âge du consentement aux services de la société de l'information ; Bello Hub ne s'adresse pas aux mineurs, qui ne réservent que par l'intermédiaire de leurs parents ou tuteurs.

## B6. Contact
{{OPERATOR_NAME}}, {{OPERATOR_ADDRESS}}, {{OPERATOR_EMAIL}}.
