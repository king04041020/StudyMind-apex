# KAVELYNT — Cahier des charges produit

Dernière mise à jour : 3 décembre 2026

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
