# Configuration FCM de KAVELYNT

Le code enregistre les jetons FCM dans le document privé de chaque compte et fait passer les annonces globales par le Cloudflare Worker existant. Le Worker vérifie le jeton Firebase et l'UID du fondateur avant de créer une annonce ou d'envoyer une notification.

## 1. Compte de service Google pour le Worker

Le Worker a besoin d'un compte de service Google dédié au projet Firebase `studymind-4f791`.

1. Dans Google Cloud Console, sélectionne le projet `studymind-4f791`.
2. Active les API **Firebase Cloud Messaging API** et **Cloud Firestore API**.
3. Crée un compte de service dédié aux notifications.
4. Attribue-lui uniquement les rôles nécessaires : **Firebase Cloud Messaging API Admin** (`roles/firebasecloudmessaging.admin`) et **Cloud Datastore User** (`roles/datastore.user`).
5. Crée une clé JSON pour ce compte de service.
6. Dans les paramètres du Cloudflare Worker `studymind-assistant-2026`, ajoute un secret nommé `FCM_SERVICE_ACCOUNT_JSON` et colle le contenu JSON complet de la clé.

Ne place jamais ce JSON dans GitHub, dans le code source, dans un message ou dans une capture d'écran. Cette clé permet au Worker d'accéder aux services Google. Si elle est exposée, révoque-la immédiatement et crée-en une nouvelle.

Le secret est nécessaire avant que l'envoi push fonctionne. Sans lui, l'annonce sera refusée avec un message de configuration manquante.

## 2. Notifications Web

1. Dans Firebase Console > Paramètres du projet > Cloud Messaging, crée ou consulte le certificat Web Push.
2. Copie la **clé privée VAPID publique** affichée par Firebase (clé Web Push).
3. Ajoute-la dans les secrets GitHub du dépôt sous le nom `FCM_WEB_VAPID_KEY`.
4. Relance la compilation Web après l'ajout du secret.

Le navigateur demandera à chaque utilisateur son autorisation. S'il refuse, le site ne peut pas forcer l'affichage des notifications. Le site doit être servi en HTTPS.

## 3. Android

La permission Android 13+ est demandée par l'application après la connexion. L'utilisateur doit l'autoriser dans Android. Les versions antérieures utilisent le mécanisme de notification de leur système.

## 4. iOS

Pour recevoir des notifications sur iPhone, il faut également :
- une clé d'authentification APNs créée dans le compte Apple Developer et ajoutée dans Firebase Console > Paramètres du projet > Cloud Messaging ;
- l'identifiant de l'application iOS correspondant à celui enregistré dans Firebase ;
- la capacité Push Notifications et un profil de signature compatible.

Sans cette configuration Apple, le code iOS peut compiler mais la livraison push sur iPhone ne peut pas être considérée comme activée ou testée.

## 5. Portée réelle de @EVERYONE

Une annonce est enregistrée dans le centre de notifications KAVELYNT et envoyée à tous les jetons FCM encore valides. Cela couvre les appareils connectés à un compte qui ont autorisé les notifications. Les permissions système/navigateur, les jetons invalides ou l'absence de connexion peuvent empêcher une notification push ; l'annonce reste consultable dans l'application après reconnexion.

Les annonces programmées sont prises en charge par un déclencheur Cloudflare toutes les minutes.
