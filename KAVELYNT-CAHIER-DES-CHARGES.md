# KAVELYNT — Cahier des charges produit

Dernière mise à jour : 9 décembre 2026

## 1. Vision et identité

KAVELYNT est une application d'apprentissage et de révision assistée par IA, avec une progression gamifiée inspirée des interfaces System d'anime/manhwa. Direction visuelle : originale, sombre, noir/violet/argent, lisible sur mobile et web. Ne pas copier l'identité graphique d'une œuvre existante.

Slogan de travail : « KAVELYNT — Ton savoir, ta puissance. »

La maquette promotionnelle et les visuels marketing sont reportés à la toute fin du projet. Priorité au produit fonctionnel.

## 2. Structure des cours

Présenter les contenus sous forme d'arborescence interactive et repliable :
- Cours : tronc / racine.
- Matières : branches.
- Chapitres : branches secondaires.
- Sous-points : feuilles.

Règles de capacité :
- Nombre de matières par cours : illimité.
- Maximum 5 chapitres par matière.
- Maximum 7 sous-points par chapitre.
- Maximum 3 fiches complètes par chapitre.
- Maximum 2 fiches par sous-point.

Afficher les compteurs et le nombre de places restantes. Bloquer la création lorsque la limite est atteinte. La suppression libère une place. Les limites doivent être vérifiées côté serveur, pas uniquement dans l'interface.

Chaque chapitre et sous-point conserve ses propres documents, fiches, exercices et statistiques. Permettre d'ajouter plusieurs photos par chapitre ou sous-point (appareil photo ou galerie), de les réordonner, remplacer et supprimer. Les photos de chaque niveau restent séparées. L'IA analyse le contenu associé pour préparer des fiches et exercices contextualisés.

## 3. Fiches, exercices et PDF

Générateur d'exercices par chapitre :
- Difficultés : facile, moyen, difficile.
- De 1 à 7 questions par génération.
- Maximum 3 générations d'exercices par chapitre.
- Maximum 3 téléchargements PDF par chapitre.
- Compteurs de génération et de téléchargement séparés.
- Aperçu avant téléchargement.
- Exercices ancrés dans le contenu du chapitre et de ses sous-points.

Les fiches doivent être enregistrées durablement et rester disponibles après fermeture ou changement d'écran. L'utilisateur peut supprimer une fiche individuellement.

## 4. Correction par photo

L'utilisateur peut photographier ou importer une ou plusieurs images de ses réponses manuscrites. L'IA doit :
- Lire les réponses avec prudence et signaler ce qui est illisible.
- Comparer chaque réponse à une solution attendue.
- Accepter les réponses courtes, exactes ou équivalentes.
- Donner une explication utile pour les erreurs.
- Afficher le résultat et attribuer les PR uniquement après vérification réelle des réponses.

Une simple photo ou un envoi de devoir ne donne aucun PR.

## 5. Comportement de l'IA

L'IA doit pouvoir discuter naturellement sur les cours, mais aussi en conversation libre sur des sujets quotidiens, centres d'intérêt, culture et projets. Ne pas ramener systématiquement une conversation libre aux études.

Prévoir deux modes :
- Mode Études.
- Mode Conversation libre.

Personnalités et comportements :
- KING : confiant, stratégique et charismatique.
- QUEEN : élégante, intelligente et bienveillante.
- Mentor : patient, encourageant et pédagogique.
- Rival : compétitif et provocateur, mais respectueux.
- Génie : analytique, curieux et inventif.
- Meilleur ami : détendu, drôle et naturel.
- Personnalisé : s'adapte aux préférences configurées.

Règle de correction souple : évaluer la justesse, pas la longueur. Pour « 1 + 1 = ? », « 2 » et « 1 + 1 = 2 » sont des réponses valides. Ne demander une justification que si la consigne la demande explicitement. Accepter les formulations différentes qui expriment la même réponse correcte. Ne pas pénaliser une réponse concise si elle répond à la question.

L'IA doit pouvoir créer des fiches, générer des exercices contextualisés, corriger les réponses, conserver les conversations et utiliser le contexte pertinent. Les conversations ne doivent pas disparaître quand l'utilisateur quitte l'écran.

## 6. Progression, PR et quêtes

Valeur des exercices :
- Facile : 1 PR.
- Moyen : 2 PR.
- Difficile : 5 PR.

Seuils de rang :
- E : 0 PR.
- D : 50 PR.
- C : 150 PR.
- B : 350 PR.
- A : 750 PR.
- S : 1 500 PR.
- SS : 3 000 PR.
- SSS : 5 000 PR.

Afficher un effet visuel lors d'un changement de rang.

Les quêtes principales et secondaires sont personnalisées selon les cours. Limiter la génération de quêtes personnalisées à 3 par semaine. Les récompenses doivent être persistantes, accordées uniquement après vérification de l'accomplissement et protégées contre les doublons et réclamations répétées. La quête secrète est spécifique au cours et accessible depuis le bouton dédié du cours ; supprimer l'ancien concept « quête secret RH ».

## 7. Langues

Séparer la langue de l'interface de la langue de conversation de l'IA. L'IA doit comprendre et répondre dans la langue choisie, produire les fiches et exercices dans cette langue, corriger les réponses manuscrites et traduire un cours sur demande.

Liste unique des 17 langues :
français, anglais, lingala, swahili, arabe, portugais, espagnol, japonais, allemand, coréen, russe, chinois, lituanien, polonais, hindi et grec, turc.

## 8. Profil utilisateur

À l'inscription, permettre de choisir :
- Un pseudo.
- Un genre/sexe facultatif, avec possibilité de ne pas répondre.
- Une photo de profil importée depuis la galerie ou prise avec la caméra.

Permettre de recadrer, remplacer ou supprimer la photo, et proposer un avatar par défaut. Le profil affiche le pseudo, la photo, le rang, les PR, les quêtes terminées et la progression des cours. Le pseudo et la photo sont visibles dans les conversations IA et les classements.

Le genre est facultatif et ne doit jamais influencer les rangs, récompenses ou la qualité des réponses de l'IA. Protéger les données de profil, en particulier celles des mineurs.

## 9. Mascotte et Gardiens

La mascotte est un compagnon original mêlant créature fantastique et intelligence artificielle, dans un style anime/manhwa. Son nom n'est pas imposé : au premier paramétrage, chaque utilisateur choisit un nom parmi ces neuf propositions :
NEXAR, KAIROS, VYRAK, KIKO, MOKI, NYXO, KAYN, NOVA, LYNX.

Le nom choisi est définitif pour l'utilisateur. L'utilisateur ne peut pas le modifier lui-même ; seul le fondateur peut exceptionnellement le changer. Le nom est indépendant du Gardien.

Le Gardien est attribué lors de la première utilisation via une roulette présentant trois formes :
- Phénix : sagesse, intelligence et renaissance.
- Dragon : puissance, ambition et autorité.
- Griffon : loyauté, courage et protection.

L'utilisateur lance la roulette ; le Gardien obtenu est définitif pour son compte. Il ne peut ni relancer ni changer son Gardien. Seul le fondateur peut le modifier.

Le nom de mascotte et le Gardien doivent être persistés sur le profil. Toute modification réservée au fondateur doit être autorisée côté serveur, journalisée et protégée contre les modifications client non autorisées.

## 10. Guide de première utilisation

Prévoir un tutoriel interactif lors de la première connexion, un bouton « Revoir le guide » dans les paramètres et une quête d'accueil présentant les fonctionnalités. Le guide doit fonctionner sur web et mobile.

## 11. Fondateur et sécurité

Le fondateur est l'unique détenteur des permissions fondatrices. Aucun système de cofondateur ou d'administrateurs Academy ne doit être introduit. Les actions fondatrices (notamment modification du Gardien ou du nom de mascotte) doivent être contrôlées côté serveur à partir d'une identité fondatrice vérifiée ; ne jamais se fier à un simple champ modifiable dans le profil ou à un bouton masqué dans l'application.

## 12. Périmètre exclu pour cette phase

L'espace communautaire est prévu pour une phase ultérieure : ne pas l'inclure dans le périmètre actuel et ne pas commencer son développement maintenant.

## 13. Ordre de travail recommandé

1. Auditer et stabiliser le socle actuel (authentification, sauvegarde locale/cloud, règles Firestore, Worker IA).
2. Réconcilier les demandes de modifications GitHub déjà ouvertes et vérifier les fonctionnalités déjà présentes avant de les réécrire.
3. Mettre en place les modèles de données et les contrôles serveur pour les profils, la mascotte, le Gardien, les quotas, les PR et les quêtes.
4. Construire l'arborescence des cours, puis les fiches, exercices et corrections.
5. Finaliser les modes IA, personnalités, conversations persistantes et langues.
6. Réaliser le tutoriel, les animations de rang et les écrans d'accueil.
7. Vérifier les builds Android, iOS non signé et Web/PWA, puis effectuer des tests fonctionnels.
8. Produire la maquette et les éléments promotionnels seulement à la fin.

Ne déclarer aucune fonctionnalité terminée sans test correspondant. Ne déployer aucune modification serveur en production sans vérifier les secrets et la configuration requise.

## 14. Gardien évolutif et tirages

Le Gardien est un compagnon issu d'un œuf, à l'apparence d'une créature fantastique, dont le rôle principal est d'accompagner l'utilisateur. Les seules espèces sont Dragon, Phénix et Griffon. Le nom de la mascotte reste indépendant de l'espèce du Gardien.

Les dix éléments et leurs probabilités de tirage simple sont :
- Feu : 18 %.
- Eau : 16 %.
- Glace : 15 %.
- Foudre : 12 %.
- Terre : 11 %.
- Vent : 10 %.
- Lumière : 7 %.
- Ténèbres : 5 %.
- Nature : 4 %.
- Arcanique : 2 %.

Le tirage du nombre d'éléments donne un élément dans 95 % des cas et deux éléments dans 5 % des cas. Lors d'un double élément, les deux éléments doivent être distincts. La pondération exacte des paires doubles reste à définir ; jusqu'à validation, les deux éléments sont tirés sans remise selon les poids individuels ci-dessus.

Quotas indépendants pour les comptes standards :
- 1 tirage d'espèce.
- 3 tirages du nombre d'éléments.
- 3 tirages d'éléments.

Le fondateur bénéficie de tirages illimités dans ces trois catégories. Les compteurs doivent être indépendants, persistants et protégés contre les modifications directes non autorisées. Le tirage initial du Gardien à l'inscription compte comme le tirage d'espèce de l'utilisateur standard.

Réinitialisation : `never_unless_admin`. Aucun renouvellement automatique. Seul un code spécial créé par le fondateur peut réinitialiser un ou plusieurs compteurs.

Le Gardien doit ensuite pouvoir progresser : niveau, XP, rang, stades d'évolution, compétences, personnalité, mémoire des interactions et pouvoirs spéciaux déblocables. Il reste un compagnon et ne doit pas être réduit à un objet de combat.

## 15. Codes spéciaux et Centre de commandement

Le profil comporte une entrée « Codes spéciaux ». Un code est créé et administré exclusivement par le fondateur. Il peut accorder notamment :
- La réinitialisation de tous les tirages ou d'une catégorie précise.
- Des tirages bonus.
- Un avantage temporaire ou une récompense d'événement.

Chaque code possède un identifiant, un avantage, une date de début facultative, une date d'expiration facultative, un nombre maximal d'utilisations, une audience autorisée et une limite d'utilisation par compte. Un même compte ne peut pas réclamer deux fois le même code. Le serveur doit contrôler l'activité, les dates, l'audience, le plafond global et l'historique avant d'appliquer l'avantage.

Le Centre de commandement est réservé au fondateur et protégé côté serveur. Il permet de créer, programmer, activer/désactiver et consulter les codes, publier des annonces et événements globaux, gérer leur calendrier et consulter l'historique ainsi que les statistiques de réception et de lecture. Aucun rôle d'administrateur secondaire ou de cofondateur n'est ajouté.

## 16. Notifications — fréquence équilibrée

Fréquence choisie : `balanced`. Les notifications doivent être liées à l'activité réelle de l'utilisateur, utiles et non répétitives. Elles cessent lorsqu'une tâche est terminée ou qu'un objectif est atteint. L'utilisateur peut choisir les catégories de notifications et ses heures de silence.

Prévoir une boîte de réception dans l'application, les notifications locales et les notifications push lorsque la configuration Firebase correspondante est disponible. Les annonces du Centre de commandement doivent apparaître dans la boîte de réception et leur lecture doit pouvoir être mesurée.

## 17. Synchronisation Android et Web

L'APK Android et le site Web sont deux interfaces du même compte KAVELYNT, jamais deux profils indépendants. Ils utilisent la même authentification Firebase, les mêmes données cloud et les mêmes règles métier.

Le pseudo, la photo, le rang, les PR, le Gardien, ses éléments, son niveau, ses compétences, les tirages, les quêtes, les cours, les fiches, les exercices, les conversations IA, les codes et les historiques doivent être identiques sur les deux plateformes. Une modification effectuée sur le Web doit apparaître sur Android, et inversement, sans action manuelle de transfert. Les changements hors ligne sont mis en attente puis synchronisés au retour du réseau, sans écraser les modifications concurrentes.

La recette finale doit vérifier au minimum : modification du rang sur Android puis lecture sur le Web ; évolution du Gardien sur le Web puis lecture sur Android ; création et validation d'un code sur une plateforme puis vérification sur l'autre. La synchronisation n'est pas déclarée validée avant ces tests croisés.


## 18. KAVELYNT ARENA — combats entre Gardiens

### Vision

KAVELYNT ARENA relie les efforts éducatifs à une compétition stratégique : les révisions et les exercices vérifiés permettent de gagner de l'énergie ; cette énergie sert à participer aux combats entre équipes de Gardiens. Le système doit encourager l'apprentissage réel sans favoriser le paiement ni les activités répétitives artificielles.

### Équipe de combat

- Chaque combattant aligne exactement 3 créatures dans son équipe.
- Les créatures proviennent du système de Gardiens existant : Dragon, Phénix et Griffon, avec leurs éléments et caractéristiques.
- Les statistiques de combat comprennent au minimum attaque, défense, vitesse, magie et endurance.
- Les espèces, éléments, compétences et choix tactiques doivent avoir des effets lisibles et équilibrés. La rareté ne doit pas garantir automatiquement la victoire.
- Les créatures restent des compagnons évolutifs ; le système de combat ne remplace pas leur rôle d'accompagnement.

### Énergie

- L'énergie se gagne principalement par les révisions, les exercices réellement réussis et les quêtes éducatives vérifiées.
- Une activité ne peut donner sa récompense qu'une seule fois lorsque celle-ci est conçue comme une récompense unique.
- Les gains sont calculés et validés côté serveur, avec plafonds et contrôles anti-farming à définir lors de l'équilibrage.
- L'énergie dépensée pour un combat a un coût variable selon le type de combat. Les coûts exacts et les différents formats seront définis avant l'implémentation.
- Le client ne peut ni créer ni modifier directement son énergie. Les opérations de dépense doivent être atomiques afin d'empêcher les doubles combats ou les doubles dépenses.
- Aucun achat d'énergie ne doit donner un avantage compétitif.

### Déroulement hybride des combats

Le mode choisi est hybride :
1. Avant le combat, le joueur compose son équipe de 3 créatures, consulte les informations autorisées sur l'adversaire et choisit une approche tactique.
2. Le joueur prépare sa stratégie et ses choix de compétences/formation.
3. Le combat se déroule automatiquement selon les statistiques, éléments, compétences, vitesse et stratégie sélectionnée.
4. Le serveur calcule le résultat, enregistre le journal du combat et met à jour les points.

Les résultats ne doivent jamais être décidés uniquement par le client. Les règles doivent être reproductibles, contrôlables et protégées contre la manipulation.

### Points de combat et défaites

- Les points de combat (PC) sont distincts des points de réussite éducatifs (PR) et de l'énergie.
- Les victoires font progresser le score compétitif selon un barème à définir.
- Une défaite entraîne une petite perte de PC, selon un barème à définir et avec un plancher empêchant un score négatif injustifié.
- Le calcul doit tenir compte de l'écart de niveau entre adversaires pour limiter les abus et les combats arrangés.
- Les PR ne sont jamais retirés à cause d'une défaite en Arena.

### Classements et saisons mensuelles

- Les saisons compétitives durent un mois.
- Un classement de saison mesure les performances obtenues pendant le mois et détermine les joueurs éligibles aux récompenses de fin de saison.
- Décision explicite : aucune réinitialisation du total permanent de points de combat. Les PC cumulés sur le compte sont conservés d'une saison à l'autre.
- Pour préserver l'équité des saisons mensuelles, conserver séparément le score obtenu pendant chaque saison, l'archiver à la clôture et ouvrir un nouveau compteur saisonnier pour le mois suivant. Cette ouverture ne supprime ni ne réduit le total permanent.
- Conserver l'historique des saisons, les positions finales, les résultats et les récompenses.
- Afficher distinctement le classement mensuel et le total permanent afin de ne pas les confondre.

### Récompenses du Top 100

- Seuls les 100 premiers du classement mensuel sont éligibles au tirage au sort de créatures de fin de saison.
- Les modalités, le nombre de gagnants, les probabilités et les créatures disponibles doivent être annoncés clairement avant le tirage.
- Le tirage doit être gratuit, vérifiable, journalisé et exécuté côté serveur ; aucune dépense d'argent ni achat de ticket ne donne accès à une meilleure chance.
- Prévoir une protection contre les comptes multiples, les combats arrangés et les comportements artificiels visant à entrer dans le Top 100.
- Les joueurs hors Top 100 conservent leur progression et peuvent participer à la saison suivante ; les récompenses de participation éventuelles restent à définir.

### Sécurité et anti-triche

- Valider côté serveur les gains et dépenses d'énergie, la composition autorisée des équipes, les combats, les résultats, les PC et les récompenses.
- Empêcher la réutilisation d'une même transaction de combat et les doubles attributions.
- Conserver un historique horodaté des combats et des changements de classement.
- Détecter les combats répétés entre mêmes comptes, les résultats anormaux et les tentatives de manipulation.
- Prévoir des limites raisonnables de combat et des mécanismes de signalement/révision.
- Ne pas pénaliser les PR ni la progression éducative en cas de défaite.

### Écrans Arena

Prévoir un onglet ARENA avec : Combattre, Mes créatures/Équipe, Énergie et historique, Classement, Saison en cours, Résultats et historique des saisons.

### Paramètres restant à équilibrer

Les valeurs exactes des gains d'énergie, coûts variables des combats, barèmes de PC gagnés/perdus, plafonds quotidiens, règles de matchmaking, capacités et raretés, nombre de gagnants du tirage et probabilités de récompense restent à définir et tester avant développement.

## 19. KAVELYNT PREMIUM — première version

### Formules et avantages

KAVELYNT propose une formule gratuite et une formule PREMIUM. PREMIUM comprend :

**IA et assistance**
- Un quota très élevé de messages IA.
- Des réponses IA prioritaires et plus rapides.
- Une mémoire et une personnalisation avancées de l'assistant.
- La conversation vocale avec l'IA.
- Une analyse plus poussée des documents et images.

**Révisions et apprentissage**
- Des quotas augmentés de génération de fiches et d'exercices.
- Des téléchargements PDF supplémentaires.
- Des corrections détaillées et expliquées.
- Des plans de révision personnalisés.
- Des quiz et examens blancs personnalisés.

**Personnalisation**
- Des thèmes visuels exclusifs.
- Des avatars et apparences exclusifs.
- Des effets visuels de profil et de rang.
- La personnalisation visuelle du Gardien.
- Des cadres et badges PREMIUM sur le profil.

**Confort et stockage**
- La consultation hors ligne de certaines fiches.
- Un espace de stockage supplémentaire.
- Une synchronisation et une sauvegarde avancées.
- Une expérience sans publicité si des publicités sont proposées dans l'application.

**Statistiques et progression**
- Des statistiques détaillées de progression.
- Un historique avancé des révisions.
- La détection des points faibles scolaires.
- Des recommandations intelligentes de révision.
- Un calendrier de révision intelligent.

**Communauté — phase ultérieure**
- Un badge PREMIUM dans la communauté.
- Un profil communautaire personnalisable.
- Des thèmes de conversation exclusifs.
Ces trois avantages ne seront activés qu'après la mise en service de l'espace communautaire.

### Quotas de génération

Les générations PREMIUM ne sont pas illimitées. Les quotas sont multipliés par cinq par rapport à la formule gratuite :

| Fonctionnalité | Gratuit | PREMIUM |
|---|---:|---:|
| Fiches complètes par chapitre | 3 | 15 |
| Fiches par sous-point | 2 | 10 |
| Générations d'exercices par chapitre | 3 | 15 |
| Téléchargements PDF par chapitre | 3 | 15 |
| Générations de quêtes personnalisées par semaine | 3 | 15 |

Les compteurs restent distincts et attachés à leur chapitre, sous-point ou période. Le serveur applique et vérifie les quotas ; l'interface seule ne peut pas les contourner.

### Prix et modalités

| Durée | Prix de référence |
|---|---:|
| Hebdomadaire | 4,99 EUR ou USD |
| Mensuelle | 9,99 EUR ou USD |
| Annuelle | 29,99 EUR ou USD |

Devises prévues : EUR, USD et CDF. Les montants exacts en CDF et les règles de conversion/régionalisation restent à valider avant toute facturation.

Moyens de paiement prévus :
- RDC : M-Pesa et Orange Money.
- France : Visa, Mastercard et Google Pay.

Les trois durées proposent au choix le renouvellement automatique ou le renouvellement manuel. L'utilisateur peut annuler à tout moment. Prévoir la gestion des paiements échoués, les remboursements selon des conditions clairement affichées, l'historique des paiements et les reçus.

Un essai gratuit de 4 jours est prévu une seule fois par compte. Le serveur doit empêcher la répétition de l'essai, y compris après annulation ou expiration. Les conditions de fin d'essai, l'existence éventuelle d'un renouvellement automatique, le moyen de paiement requis et toute date de prélèvement doivent être expliqués clairement avant activation ; aucune facturation surprise.

### Contrôle fondateur

Le compte fondateur dispose d'un contrôle PREMIUM de test et de gestion :
- Le fondateur peut passer librement son propre compte de Gratuit à PREMIUM et de PREMIUM à Gratuit.
- Ce changement est gratuit, sans paiement, sans essai et sans échéance.
- Il peut activer ou désactiver les droits PREMIUM pour tester les deux expériences.
- Cette dérogation est strictement réservée à l'identité fondatrice vérifiée côté serveur ; elle ne doit pas être activable par un champ de profil, un paramètre client ou une requête utilisateur ordinaire.
- Les changements sont journalisés. Ils ne créent ni transaction ni abonnement payant et ne doivent pas être accessibles aux autres utilisateurs.

### Équité et protections

PREMIUM ne doit pas être pay-to-win : aucun avantage d'abonnement ne doit acheter de l'énergie Arena, des points de combat, des chances de tirage supérieures ou une puissance compétitive directe. Les avantages communautaires restent soumis aux règles de sécurité et de modération. Les limites de coût, d'abus, de stockage et d'utilisation IA doivent être appliquées côté serveur.

### Éléments à finaliser avant activation commerciale

Valider les prix exacts en CDF, les prestataires de paiement réellement disponibles, les règles fiscales et de remboursement, les conditions d'essai et de renouvellement, les textes légaux et les exigences des boutiques d'applications. Ne pas activer de paiement réel tant que ces éléments et les tests serveur ne sont pas validés.

## 20. KAVELYNT MEMORY — flashcards et mémorisation espacée

- Depuis chaque matière, l'élève peut créer un paquet de flashcards à partir du contenu réel du cours.
- Chaque carte présente une question au recto et une réponse au verso. L'élève tente de répondre avant de révéler la réponse.
- Après révélation, l'élève indique « Je savais » ou « À revoir ». La planification est adaptative : une carte non maîtrisée revient rapidement ; une carte maîtrisée revient après des intervalles progressivement plus longs.
- Les cartes et leur progression sont enregistrées dans le compte et synchronisées entre les appareils.
- Les cartes doivent rester strictement liées au cours source, sans notions inventées ni doublons. Une génération invalide doit être refusée.
- Les flashcards sont un outil de mémorisation et ne donnent pas automatiquement de PR au simple fait de retourner une carte.
- Les paquets sont privés à leur propriétaire et peuvent être révisés à plusieurs reprises.

### État de la première intégration

La première version comprend la génération IA structurée, les paquets synchronisés dans Firestore et une révision avec planification simple. Le mode Premium fondateur est stocké séparément et protégé par les règles Firestore : seul le compte fondateur peut changer son propre niveau ; chaque bascule est inscrite dans un journal append-only privé au fondateur. Les paiements réels, les quotas Premium complets et la facturation ne sont pas activés dans cette version.
