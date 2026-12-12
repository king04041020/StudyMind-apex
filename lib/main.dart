import 'dart:convert';
import 'dart:math' as math;
import 'file_bytes_stub.dart' if (dart.library.io) 'file_bytes_io.dart';
import 'dart:typed_data';
import 'package:image_picker/image_picker.dart';
import 'package:printing/printing.dart';
import 'package:file_saver/file_saver.dart';

import 'package:file_picker/file_picker.dart';
import 'package:syncfusion_flutter_pdf/pdf.dart';

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'firebase_web_options.dart';
import 'firebase_web_config_missing_app.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'push_notifications.dart';
import 'guardian_hub.dart';
import 'app_text.dart';
import 'flashcards.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  if (kIsWeb && !hasFirebaseWebConfig) {
    runApp(const FirebaseWebConfigMissingApp());
    return;
  }
  await Firebase.initializeApp(options: kIsWeb ? firebaseWebOptions : null);
  runApp(const KavelyntApp());
}

const Color systemBlue = Color(0xFFB45CFF);
const Color deepBlue = Color(0xFF070311);
const Color panelBlue = Color(0xFF140A2A);
const Color kavelyntGold = Color(0xFFFFC83D);
const Color kavelyntPurple = Color(0xFF8B2CFF);
const String _kavelyntFounderUid = 'npOeGPmuHXQtQbkJZqcJwWz71y62';

const List<String> _uiTranslationCatalog = [
  "1. NOM DE TA MASCOTTE",
  "2. INVOQUE TON GARDIEN",
  "Adresse e-mail",
  "Système",
  "Ton Gardien et le nom de ta mascotte sont enregistrés sur ton compte.",
  "Ton Gardien t’accompagne",
  "Termine tes exercices et tes quêtes pour gagner des PR et monter en rang.",
  "Progresse avec les quêtes",
  "Demande des explications, des fiches et des exercices adaptés à tes documents.",
  "Travaille avec l’IA",
  "Crée tes espaces de cours, puis ajoute les contenus à réviser.",
  "Organise tes cours",
  "Tes statistiques et préférences",
  "PROFIL DU CHASSEUR",
  "Missions adaptées à tes cours • renouvellement tous les 14 jours",
  "JOURNAL DES QUÊTES",
  "Tes espaces de connaissances",
  "BIBLIOTHÈQUE",
  "Cours",
  "Quêtes",
  "Profil",
  "Ajoute le contenu de tes cours pour générer des quêtes personnalisées.",
  "Ajoute le contenu de tes cours pour générer des quêtes.",
  "Ajoute le contenu du cours avant de créer une feuille d’exercices.",
  "Ajouter",
  "Ajouter un chapitre",
  "Ajouter un sous-point",
  "Ajouter une page",
  "Annuler",
  "Annuler la sélection",
  "Apprendre • Réviser • Réussir",
  "Astuce : crée une matière pour organiser tes révisions par cours.",
  "Aucune fiche ou aucun exercice enregistré pour le moment.",
  "BIENVENUE DANS KAVELYNT",
  "Caméra",
  "Ce nom sera définitif. Seul le fondateur pourra exceptionnellement le modifier.",
  "Cette matière existe déjà.",
  "Cette quête secrète est déjà accomplie. Les PR ont été attribués une seule fois.",
  "Chaque quête doit être réellement accomplie puis expliquée. KING vérifie ta réponse avant d’attribuer les PR. Tu peux générer au maximum 3 séries de quêtes IA par semaine. Les récompenses ne sont attribuées qu’une seule fois.",
  "Choisir plusieurs photos dans la galerie",
  "Choisis le nom de ton compagnon, puis invoque ton Gardien.",
  "CHOISIS TA DIFFICULTÉ",
  "Choix",
  "Colle ici ton cours pour permettre à KING de créer des fiches et exercices IA.",
  "Commencer KAVELYNT",
  "Consulter la quête",
  "Contenu du chapitre (facultatif)",
  "Contenu du cours (facultatif)",
  "Contenu du sous-point (facultatif)",
  "CONTINUER",
  "Cours importé et enregistré sur cet appareil.",
  "Créer",
  "Créer une feuille PDF à imprimer",
  "Créer une matière",
  "DÉFI PERSONNALISÉ",
  "Développe cette matière en chapitres et sous-points",
  "Donne un nom à cette matière.",
  "Écris ta question…",
  "Écris ta réponse ici…",
  "En conversation libre, l’IA suit le sujet de discussion sans ramener automatiquement aux cours.",
  "Enregistrer",
  "ENTRAÎNEMENT",
  "Ex. : Comptabilité générale",
  "EXERCICE",
  "Exercices",
  "Explique ce que tu as fait ou réponds à la consigne…",
  "Fermer",
  "Fiche",
  "Galerie",
  "Générer",
  "Générer un nouvel exercice",
  "Genre (facultatif)",
  "GUIDE DE DÉPART",
  "IA",
  "Importer un cours (PDF, TXT, MD)",
  "Impossible d’enregistrer le guide. Réessaie.",
  "Impossible de charger les documents. Réessaie plus tard.",
  "Impossible de charger ton identité KAVELYNT. Vérifie ta connexion.",
  "Imprimer",
  "Kavelynt",
  "KAVELYNT",
  "KING",
  "KING prépare ta feuille d’exercices…",
  "KING prépare ta fiche de révision…",
  "La roulette attribue un Gardien au hasard. Ton choix sera définitif.",
  "Langue de l’application et de l’IA",
  "LANGUE DE RÉPONSE",
  "Le pseudo doit contenir de 3 à 24 caractères.",
  "Limite atteinte : 3 générations de quêtes IA par semaine.",
  "Limite atteinte : 5 chapitres maximum par matière.",
  "Limite atteinte : 7 sous-points maximum par chapitre.",
  "Mes documents",
  "MES DOCUMENTS ENREGISTRÉS",
  "Mes fiches et exercices enregistrés",
  "MES MATIÈRES",
  "MODE DE CONVERSATION",
  "Modifier le pseudo",
  "Mot de passe",
  "Niveau de difficulté",
  "Nom de l’assistant",
  "Nom de la matière",
  "Nom définitif",
  "Nom du chapitre",
  "Nom du sous-point",
  "Nombre de questions",
  "NOUVEAU RANG DÉBLOQUÉ",
  "Nouvelle mascotte",
  "PDF enregistré.",
  "Personnalisé",
  "Personnaliser l’assistant",
  "Personnaliser la feuille PDF",
  "Personnaliser mon assistant",
  "Personnalité",
  "Phénix • Dragon • Griffon",
  "Photographier plusieurs pages",
  "Photographier un cours et créer une matière",
  "Pouvoir du fondateur • Mascotte",
  "PROMOTION !",
  "Pseudo (3 à 24 caractères)",
  "QUEEN",
  "Quête secrète",
  "QUÊTES PERSONNALISÉES PAR IA",
  "RANGS DU SYSTÈME",
  "Rédige ta réponse…",
  "Réessayer",
  "Réponse validée et enregistrée. Tu ne peux recevoir les PR de cet exercice qu’une seule fois.",
  "Retour",
  "Réussis un exercice pour terminer cette mission.",
  "Revoir le guide",
  "Soumettre pour vérification",
  "Supprimer",
  "Supprimer ce document",
  "Supprimer la sélection",
  "Supprimer les documents ?",
  "Supprimer les matières ?",
  "Ta feuille PDF est prête",
  "Télécharger PDF",
  "Terminer",
  "TON PARCOURS",
  "TON RANG • TON ASCENSION",
  "TON RANG ACTUEL",
  "Ton travail porte ses fruits.",
  "Tout voir",
  "Vérifier",
  "Vérifier ma réponse",
  "Veux-tu photographier une autre page du même cours ?",
  "{points} XP",
  "{points} points de réussite",
  "CHASSEUR DE RANG {rank}",
  "Rang {rank}",
  "{assistantName} • {assistantStyle}",
  "{count} questions",
  "Générations cette semaine : {count} / 3",
  "{label} : +{points} PR",
  "Mascotte : {mascot}",
  "Mascotte modifiée : {mascot}",
  "Ton Gardien est le {guardian}.",
  "Page {count} ajoutée",
  "{feature} : prévu dans une prochaine version.",
  "Matière « {name} » créée et enregistrée.",
  "E — 0 PR\n",
  "Gardien",
  "Connecte-toi pour accéder à ton Gardien.",
  "GARDIEN",
  "Ton compagnon • ton identité • ton évolution",
  "Codes spéciaux",
  "Notifications",
  "Centre de commandement",
  "Tirer",
  "Saisis un code créé par le fondateur pour activer un avantage.",
  "Accès réservé au fondateur.",
  "CODES SPÉCIAUX",
  "Réinitialiser tous les tirages",
  "Réinitialiser tirage de forme",
  "Réinitialiser tirages élémentaires",
  "Réinitialiser tirages du nombre d’éléments",
  "Bonus : un tirage de forme",
  "Bonus : un tirage élémentaire",
  "Bonus : un tirage du nombre d’éléments",
  "Tous",
  "Utilisateurs",
  "Fondateur",
  "UID sélectionnés",
  "Définir",
  "Limite : une utilisation par compte.",
  "Créer le code",
  "ANNONCE GLOBALE",
  "Annonce",
  "Événement",
  "Publier l’annonce",
  "HISTORIQUE DES CODES",
  "HISTORIQUE DES ANNONCES ET LECTURES",
  "Connexion requise.",
  "Aucune notification pour le moment.",
  "Préférences de notification",
  "Fréquence : équilibrée",
  "Les rappels doivent rester utiles et éviter les répétitions.",
  "HEURES DE SILENCE",
  "Modifier",
  "Générations : illimitées",
  "Mode fondateur : générations de quêtes sans plafond. Chaque quête doit être réellement accomplie puis expliquée et chaque récompense est attribuée une seule fois.",
  "Initialisation du Gardien impossible. Vérifie ta connexion puis réessaie.",
  "Chargement du Gardien impossible. Vérifie ta connexion puis réessaie.",
  "Affinité : {count} élément(s)",
  "Début : {date}",
  "Fin : {date}",
  "{count} compte(s) ont ouvert cette annonce",
  "Tirages : {count}",
  "Illimités",
  "Feu",
  "Eau",
  "Glace",
  "Foudre",
  "Terre",
  "Vent",
  "Lumière",
  "Ténèbres",
  "Nature",
  "Arcanique",
  "Dragon",
  "Phénix",
  "Griffon",
  "Forme du Gardien",
  "Dragon • Phénix • Griffon",
  "Nombre d’éléments",
  "95 % : un élément • 5 % : deux éléments",
  "Éléments",
  "Feu, Eau, Glace, Foudre, Terre, Vent, Lumière, Ténèbres, Nature, Arcanique",
  "MISSION QUOTIDIENNE",
  "Échauffement intellectuel",
  "Mission accomplie.",
  "Termine correctement un exercice.",
  "TERMINÉE",
  "+1 PR",
  "Réalise la quête et explique ta réponse.",
  "Mode fondateur : aucune limite de tirage ni de génération.",
  "Code {code} créé.",
  "Pouvoir du fondateur actif",
  "Attribution définitive",
  "Principale",
  "Secondaire",
  "Quête",
  "E — 0 PR\nD — 50 PR\nC — 150 PR\nB — 350 PR\nA — 750 PR\nS — 1 500 PR\nSS — 3 000 PR\nSSS — 5 000 PR",
  "Gardien : {guardian}",
  "Tirage du Gardien effectué.",
  "Nombre d’éléments tiré.",
  "Tirage élémentaire effectué.",
  "Illimité",
  "Chapitres : {count}",
  "Chapitres ({count}/5)",
  "Sous-points {points} • Fiches {sheets} • Exercices {exercises} • PDF {pdf}",
  "Fiches {sheets} • Photos {photos}",
  "Sous-points {points}/7 • Fiches {sheets}/3 • Exercices {exercises}/3 • PDF {pdf}/3",
  "Fiches {sheets}/2 • Photos {photos}",
  "Traduction de l’interface impossible pour le moment : {error}",
  "Quêtes IA : {error}",
  "Matière créée sur cet appareil ; synchronisation à réessayer : {error}",
  "Matière « {title} » créée à partir de {count} page(s).",
  "Import des photos impossible : {error}",
  "Téléchargement impossible : {error}",
  "Feuille d’exercices impossible : {error}",
  "Import impossible : {error}",
  "Création de fiche impossible : {error}",
  "Ajouter un chapitre • {name}",
  "Ajouter un sous-point • {name}",
  "Fiche IA • {name}",
  "Supprimer {count} matière(s) sélectionnée(s) ? Cette action ne peut pas être annulée.",
  "{count} matière(s) sélectionnée(s)",
  "Supprimer {count} document(s) sélectionné(s) ?",
  "Récompense : +{points} PR",
  "QUÊTE SECRÈTE • {course}",
  "Photo non enregistrée : {error}",
  "Suppression impossible : {error}",
  "Modification impossible : {error}",
  "Préférence non enregistrée : {error}",
  "Modification refusée : {error}",
  "Pose une question à {assistantName}. Le contenu de ta matière sera transmis si disponible.",
  "Kavelynt • {assistantName}",
  "Notifications indisponibles : {error}",
  "Expiration : {date}",
  "Choisir mon Gardien",
  "Espèce",
  "Choisis ton ou tes éléments",
  "Éléments sélectionnés : {count}",
  "Configuration du Gardien",
  "Choisis directement son espèce, son nombre d’éléments et ses éléments. Aucun tirage consommé.",
  "Ton Gardien personnalisé a été enregistré.",
  "1 élément",
  "2 éléments",
];
String _uiText(String value) => translateKavelyntUi(value);

class KText extends StatelessWidget {
  const KText(
    this.data, {
    super.key,
    this.style,
    this.strutStyle,
    this.textAlign,
    this.textDirection,
    this.locale,
    this.softWrap,
    this.overflow,
    this.textScaleFactor,
    this.maxLines,
    this.semanticsLabel,
    this.textWidthBasis,
    this.textHeightBehavior,
    this.selectionColor,
    this.textScaler,
  });

  final String data;
  final TextStyle? style;
  final StrutStyle? strutStyle;
  final TextAlign? textAlign;
  final TextDirection? textDirection;
  final Locale? locale;
  final bool? softWrap;
  final TextOverflow? overflow;
  final double? textScaleFactor;
  final int? maxLines;
  final String? semanticsLabel;
  final TextWidthBasis? textWidthBasis;
  final TextHeightBehavior? textHeightBehavior;
  final Color? selectionColor;
  final TextScaler? textScaler;

  @override
  Widget build(BuildContext context) => ValueListenableBuilder<int>(
    valueListenable: kavelyntUiTranslationRevision,
    builder: (context, revision, child) => Text(
      translateKavelyntUi(data),
      style: style,
      strutStyle: strutStyle,
      textAlign: textAlign,
      textDirection: textDirection,
      locale: locale,
      softWrap: softWrap,
      overflow: overflow,
      textScaleFactor: textScaleFactor,
      maxLines: maxLines,
      semanticsLabel: semanticsLabel,
      textWidthBasis: textWidthBasis,
      textHeightBehavior: textHeightBehavior,
      selectionColor: selectionColor,
      textScaler: textScaler,
    ),
  );
}

Locale _localeForLanguage(String language) {
  const codes = {
    'Français': 'fr', 'English': 'en', 'العربية': 'ar',
    'Português': 'pt', 'Español': 'es', '日本語': 'ja',
    'Deutsch': 'de', '한국어': 'ko', 'Русский': 'ru',
    '中文': 'zh', 'Lietuvių': 'lt', 'Polski': 'pl',
    'हिन्दी': 'hi', 'Ελληνικά': 'el', 'Türkçe': 'tr',
    'Lingala': 'ln', 'Swahili': 'sw',
  };
  final code = codes[language] ?? 'fr';
  final supported = GlobalMaterialLocalizations.delegate.isSupported(Locale(code));
  return Locale(supported ? code : 'fr');
}

bool _hasPositiveAiVerdict(String output) {
  // Accept one explicit verdict line without requiring it to be the final byte.
  // Horizontal whitespace prevents the expression from consuming other lines.
  final matches = RegExp(
    r'^[ \t]*RESULTAT[ \t]*:[ \t]*(BONNE|A_REVOIR)[ \t]*,
    multiLine: true,
    caseSensitive: false,
  ).allMatches(output).toList();
  return matches.length == 1 &&
      matches.single.group(1)?.toUpperCase() == 'BONNE';
}

// Kavelynt — application éducative personnalisée.
// Founder access, Guardian state and shared UI locale corrections are covered by PR #14 regression checks.
class KavelyntApp extends StatefulWidget {
  const KavelyntApp({super.key});

  @override
  State<KavelyntApp> createState() => _KavelyntAppState();
}

class _KavelyntAppState extends State<KavelyntApp> {
  final GlobalKey<NavigatorState> _navigatorKey = GlobalKey<NavigatorState>();
  final GlobalKey<ScaffoldMessengerState> _messengerKey = GlobalKey<ScaffoldMessengerState>();
  int _points = 0;
  int _tab = 0;
  Set<String> _completedSecretCourseNames = {};
  int _questGenerationsThisWeek = 0;
  String _questGenerationWeek = '';
  bool _dailyQuestDone = false;
  String _dailyQuestDate = '';
  bool _loading = true;
  bool _isPremium = false;
  bool _localDataLoaded = false;
  String? _cloudUid;

  Set<String> _completedExercises = {};
  String _assistantName = 'KING';
  String _assistantStyle = 'Mentor';
  String _assistantIdentity = 'KING';
  String _customAssistantName = 'Mon assistant';
  String _language = 'Français';
  String _conversationMode = 'Études';

  List<Course> _courses = [];
  List<Map<String, String>> _aiQuests = [];
  Set<String> _completedQuestIds = {};
  String _questCycle = '';
  bool _questsLoading = false;

  bool get _isFounder => FirebaseAuth.instance.currentUser?.uid == _kavelyntFounderUid;

  @override
  void initState() {
    super.initState();
    _loadData();
    if (kIsWeb && Uri.base.queryParameters['openNotifications'] == '1') {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _navigatorKey.currentState?.push(MaterialPageRoute(builder: (_) => const KavelyntNotificationsPage()));
      });
    }
    FirebaseAuth.instance.authStateChanges().listen((user) {
      if (user != null) {
        PushNotifications.initialize(onNotificationTap: () {
          _navigatorKey.currentState?.push(MaterialPageRoute(builder: (_) => const KavelyntNotificationsPage()));
        });
      }
    });
  }

  Future<void> _loadData() async {
    final prefs = await SharedPreferences.getInstance();

    final now = DateTime.now();
    final todayKey = '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
    final savedDailyDate = prefs.getString('dailyQuestDate') ?? '';

    final savedCourses = prefs.getString('courses');
    List<Course> loadedCourses = _courses;

    if (savedCourses != null) {
      try {
        final decoded = jsonDecode(savedCourses) as List<dynamic>;
        loadedCourses = decoded.map((item) => Course.fromJson(item as Map<String, dynamic>)).where((course) => !{'Comptabilité générale','Mathématiques','Histoire'}.contains(course.name.trim())).toList();
      } catch (_) {
        loadedCourses = _courses;
      }
    }

    if (!mounted) return;
    setState(() {
      _points = prefs.getInt('points') ?? 0;
      _tab = (prefs.getInt('tab') ?? 0).clamp(0, 4).toInt();
      _completedSecretCourseNames = (prefs.getStringList('completedSecretCourseNames') ?? <String>[]).toSet();
      _questGenerationWeek = prefs.getString('questGenerationWeek') ?? _weekKey(DateTime.now());
      _questGenerationsThisWeek = _questGenerationWeek == _weekKey(DateTime.now()) ? (prefs.getInt('questGenerationsThisWeek') ?? 0) : 0;
      _dailyQuestDone = savedDailyDate == todayKey ? (prefs.getBool('dailyQuestDone') ?? false) : false;
      _dailyQuestDate = todayKey;
      _completedExercises =
          (prefs.getStringList('completedExercises') ?? <String>[]).toSet();
      final storedIdentity = prefs.getString('assistantIdentity') ?? 'KING';
      final legacyBestFriend = storedIdentity == 'MEILLEUR AMI';
      _assistantIdentity = storedIdentity == 'Garçon' || legacyBestFriend ? 'KING' : storedIdentity == 'Fille' ? 'QUEEN' : storedIdentity;
      _customAssistantName = prefs.getString('customAssistantName') ?? 'Mon assistant';
      _language = prefs.getString('appLanguage') ?? 'Français';
      _conversationMode = prefs.getString('conversationMode') ?? 'Études';
      _assistantName = prefs.getString('assistantName') ??
          (_assistantIdentity == 'QUEEN' ? 'QUEEN' : _assistantIdentity == 'PERSONNALISÉ' ? _customAssistantName : 'KING');
      _assistantStyle = legacyBestFriend ? 'Meilleur ami' : (prefs.getString('assistantStyle') ?? 'Mentor');
      _courses = loadedCourses;
      _aiQuests = prefs.getString('aiQuests') == null ? <Map<String,String>>[] : (jsonDecode(prefs.getString('aiQuests')!) as List).whereType<Map>().map((e) => Map<String,String>.from(e)).toList();
      _completedQuestIds = (prefs.getStringList('completedQuestIds') ?? <String>[]).toSet();
      _questCycle = prefs.getString('questCycle') ?? '';
      _loading = false;
    });
    _localDataLoaded = true;
    if (_language != 'Français') _loadUiTranslations(_language);
    await prefs.setString('dailyQuestDate', todayKey);
    if (savedDailyDate != todayKey) await prefs.setBool('dailyQuestDone', false);
  }

  Future<void> _syncCloudCourses() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null || !_localDataLoaded || _cloudUid == user.uid) return;
    _loadUiTranslations(_language);
    _cloudUid = user.uid;
    try {
      final ref = FirebaseFirestore.instance.collection('users').doc(user.uid).collection('appData').doc('main');
      final snapshot = await ref.get();
      final cloudData = snapshot.data() ?? {};
      final cloudCourses = cloudData['courses'];
      if (cloudCourses is List && cloudCourses.isNotEmpty) {
        final restored = cloudCourses
            .whereType<Map>()
            .map((item) => Course.fromJson(Map<String, dynamic>.from(item)))
            .toList();
        // Keep courses created locally while the first cloud sync was still running.
        final merged = <String, Course>{
          for (final course in restored) course.name.trim().toLowerCase(): course,
          for (final course in _courses) course.name.trim().toLowerCase(): course,
        }.values.toList();
        if (mounted) {
          setState(() {
            _courses = merged;
            _points = (cloudData['points'] as num?)?.toInt() ?? _points;
            _completedExercises = cloudData['completedExercises'] is List ? (cloudData['completedExercises'] as List).map((e)=>e.toString()).toSet() : _completedExercises;
            _dailyQuestDone = cloudData['dailyQuestDone'] as bool? ?? _dailyQuestDone;
            _dailyQuestDate = cloudData['dailyQuestDate']?.toString() ?? _dailyQuestDate;
            _completedSecretCourseNames = cloudData['completedSecretCourseNames'] is List ? (cloudData['completedSecretCourseNames'] as List).map((e)=>e.toString()).toSet() : _completedSecretCourseNames;
            final cloudWeek = cloudData['questGenerationWeek']?.toString() ?? _questGenerationWeek;
            _questGenerationWeek = cloudWeek;
            _questGenerationsThisWeek = cloudWeek == _weekKey(DateTime.now()) ? ((cloudData['questGenerationsThisWeek'] as num?)?.toInt() ?? _questGenerationsThisWeek) : 0;
            final cloudIdentity = cloudData['assistantIdentity']?.toString() ?? _assistantIdentity;
            final legacyBestFriend = cloudIdentity == 'MEILLEUR AMI';
            _assistantIdentity = legacyBestFriend ? 'KING' : cloudIdentity;
            _assistantName = cloudData['assistantName']?.toString() ?? (legacyBestFriend ? 'KING' : _assistantName);
            _assistantStyle = legacyBestFriend ? 'Meilleur ami' : (cloudData['assistantStyle']?.toString() ?? _assistantStyle);
            _customAssistantName = cloudData['customAssistantName']?.toString() ?? _customAssistantName;
            _language = cloudData['appLanguage']?.toString() ?? _language;
            _conversationMode = cloudData['conversationMode']?.toString() ?? _conversationMode;
            _aiQuests = cloudData['aiQuests'] is List ? (cloudData['aiQuests'] as List).whereType<Map>().map((e) => Map<String,String>.from(e)).toList() : _aiQuests;
            _completedQuestIds = cloudData['completedQuestIds'] is List ? (cloudData['completedQuestIds'] as List).map((e)=>e.toString()).toSet() : _completedQuestIds;
            _questCycle = cloudData['questCycle']?.toString() ?? _questCycle;
          });
          if (_language != 'Français') await _loadUiTranslations(_language);
          final prefs = await SharedPreferences.getInstance();
          await prefs.setString('courses', jsonEncode(_courses.map((c) => c.toJson()).toList()));
          await ref.set(_cloudState(), SetOptions(merge: true));
        }
      } else {
        await ref.set(_cloudState(), SetOptions(merge: true));
      }
      final premiumSnapshot = await FirebaseFirestore.instance.collection('users').doc(user.uid).collection('premiumState').doc('main').get();
      if (mounted) setState(() => _isPremium = premiumSnapshot.data()?['tier'] == 'premium');
      await _ensureAiQuests();
    } catch (error) { _cloudUid = null; debugPrint('Kavelynt cloud sync failed: $error'); }
  }

  Map<String, dynamic> _cloudState() => {
    'courses': _courses.map((course) => course.toJson()).toList(), 'points': _points,
    'completedExercises': _completedExercises.toList(), 'dailyQuestDone': _dailyQuestDone,
    'dailyQuestDate': _dailyQuestDate, 'completedSecretCourseNames': _completedSecretCourseNames.toList(),
    'aiQuests': _aiQuests, 'completedQuestIds': _completedQuestIds.toList(), 'questCycle': _questCycle,
    'questGenerationsThisWeek': _questGenerationsThisWeek, 'questGenerationWeek': _questGenerationWeek,
    'assistantIdentity': _assistantIdentity, 'assistantName': _assistantName,
    'assistantStyle': _assistantStyle, 'customAssistantName': _customAssistantName, 'appLanguage': _language, 'conversationMode': _conversationMode,
    'updatedAt': FieldValue.serverTimestamp(),
  };

  Future<void> _saveStudyArtifact(String type, Course course, String content) async {
    final prefs = await SharedPreferences.getInstance();
    List<dynamic> saved = [];
    try {
      final raw = prefs.getString('studyArtifacts');
      if (raw != null) saved = jsonDecode(raw) as List<dynamic>;
    } catch (_) {}
    final artifactId = 'artifact-${DateTime.now().microsecondsSinceEpoch}';
    saved.insert(0, {
      'id': artifactId,
      'type': type, 'course': course.name, 'content': content,
      'createdAt': DateTime.now().toIso8601String(),
    });
    if (!_isFounder && saved.length > 100) saved = saved.take(100).toList();
    await prefs.setString('studyArtifacts', jsonEncode(saved));

    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;
    try {
      await FirebaseFirestore.instance.collection('users').doc(user.uid).collection('studyArtifacts').doc(artifactId).set({
        'id': artifactId, 'type': type, 'course': course.name, 'content': content, 'createdAt': FieldValue.serverTimestamp(),
      });
    } catch (error) {
      debugPrint('Kavelynt archive cloud save failed; local copy kept: $error');
    }
  }
  Future<String> _generateStudyContent({required String task, required Course course, String answer = '', String difficulty = 'Moyen', int questionCount = 10, List<String> courseNames = const []}) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) throw Exception('Connecte-toi à ton compte Firebase.');
    if (course.content.trim().length < 20) throw Exception('Ajoute le contenu du cours avant de générer une fiche ou un exercice.');
    final token = await user.getIdToken(true);
    final response = await http.post(Uri.parse('https://studymind-assistant-2026.kayumbagradel05.workers.dev/api/generate'),
      headers: {'Content-Type': 'application/json', 'Authorization': 'Bearer $token'},
      body: jsonEncode({'task': task, 'course': course.name, 'text': course.content, 'answer': answer, 'difficulty': difficulty, 'questionCount': questionCount, 'courseNames': courseNames, 'language': _language}),
    ).timeout(const Duration(seconds: 100));
    Map<String, dynamic> data;
    try {
      final decoded = jsonDecode(response.body);
      data = decoded is Map<String, dynamic> ? decoded : <String, dynamic>{};
    } catch (_) {
      throw Exception('Le serveur IA a renvoyé une réponse illisible (HTTP ${response.statusCode}).');
    }
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw Exception(data['error']?.toString() ?? 'Service IA indisponible (HTTP ${response.statusCode}).');
    }
    final content = data['content']?.toString() ?? '';
    if (content.isEmpty) throw Exception('L’IA n’a renvoyé aucun contenu.');
    return content;
  }
  Future<void> _saveData() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('points', _points);
    await prefs.setInt('tab', _tab);
    await prefs.setStringList('completedSecretCourseNames', _completedSecretCourseNames.toList());
    await prefs.setInt('questGenerationsThisWeek', _questGenerationsThisWeek);
    await prefs.setString('questGenerationWeek', _questGenerationWeek);
    await prefs.setBool('dailyQuestDone', _dailyQuestDone);
    await prefs.setString('dailyQuestDate', _dailyQuestDate);
    await prefs.setStringList('completedExercises', _completedExercises.toList());
    await prefs.setString('assistantIdentity', _assistantIdentity);
    await prefs.setString('customAssistantName', _customAssistantName);
    await prefs.setString('assistantName', _assistantName);
    await prefs.setString('assistantStyle', _assistantStyle);
    await prefs.setString('appLanguage', _language);
    await prefs.setString('conversationMode', _conversationMode);
    await prefs.setString(
      'courses',
      jsonEncode(_courses.map((course) => course.toJson()).toList()),
    );
    await prefs.setString('aiQuests', jsonEncode(_aiQuests));
    await prefs.setStringList('completedQuestIds', _completedQuestIds.toList());
    await prefs.setString('questCycle', _questCycle);
    final user = FirebaseAuth.instance.currentUser;
    if (user != null) {
      try {
        await FirebaseFirestore.instance.collection('users').doc(user.uid).collection('appData').doc('main').set({
          ..._cloudState(),
        }, SetOptions(merge: true));
      } catch (error) { debugPrint('Kavelynt cloud save failed: $error'); }
    }
  }

  String get _rank {
    if (_points >= 5000) return 'SSS';
    if (_points >= 3000) return 'SS';
    if (_points >= 1500) return 'S';
    if (_points >= 750) return 'A';
    if (_points >= 350) return 'B';
    if (_points >= 150) return 'C';
    if (_points >= 50) return 'D';
    return 'E';
  }

  int get _nextRankAt {
    if (_points < 50) return 50;
    if (_points < 150) return 150;
    if (_points < 350) return 350;
    if (_points < 750) return 750;
    if (_points < 1500) return 1500;
    if (_points < 3000) return 3000;
    if (_points < 5000) return 5000;
    return 5000;
  }

  void _award(int points, String label) {
    if (points <= 0) return;
    final previousRank = _rank;
    setState(() => _points += points);
    final promotedRank = _rank;
    _saveData();
    if (promotedRank != previousRank) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        final context = _navigatorKey.currentContext;
        if (context == null) return;
        showGeneralDialog<void>(
          context: context,
          barrierDismissible: true,
          barrierLabel: 'Promotion de rang',
          barrierColor: Colors.black.withValues(alpha: 0.82),
          transitionDuration: const Duration(milliseconds: 420),
          pageBuilder: (dialogContext, animation, secondaryAnimation) =>
              _RankPromotionDialog(previousRank: previousRank, rank: promotedRank),
          transitionBuilder: (context, animation, secondaryAnimation, child) {
            final curved = CurvedAnimation(parent: animation, curve: Curves.easeOutBack);
            return FadeTransition(
              opacity: animation,
              child: ScaleTransition(scale: curved, child: child),
            );
          },
        );
      });
    } else {
      _messengerKey.currentState?.showSnackBar(
        SnackBar(
          content: KText('$label : +$points PR'),
          backgroundColor: const Color(0xFF126B91),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid != null && _cloudUid != uid) { Future.microtask(_syncCloudCourses); }
    final scheme = ColorScheme.fromSeed(
      seedColor: kavelyntPurple,
      brightness: Brightness.dark,
      surface: deepBlue,
    );

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Kavelynt',
      locale: _localeForLanguage(_language),
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: const [Locale('ar'), Locale('de'), Locale('el'), Locale('en'), Locale('es'), Locale('fr'), Locale('hi'), Locale('ja'), Locale('ko'), Locale('ln'), Locale('lt'), Locale('pl'), Locale('pt'), Locale('ru'), Locale('sw'), Locale('tr'), Locale('zh')],
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: scheme,
        scaffoldBackgroundColor:
            deepBlue,
        appBarTheme: AppBarTheme(
          backgroundColor: deepBlue,
          elevation: 0,
        ),
      ),
      navigatorKey: _navigatorKey,
      scaffoldMessengerKey: _messengerKey,
      home: AuthGate(onAuthenticated: _syncCloudCourses, child: CompanionSetupGate(child: Scaffold(
        body: SafeArea(
          child: _loading
              ? const Center(
                  child: CircularProgressIndicator(color: systemBlue),
                )
              : IndexedStack(
                  index: _tab,
                  children: [
                    _Dashboard(
                      points: _points,
                      rank: _rank,
                      nextRankAt: _nextRankAt,
                      courses: _courses,
                      onOpenCourses: () => _changeTab(1),
                      onOpenQuests: () => _changeTab(2),
                    ),
                    _CoursesPage(
                      isFounder: _isFounder,
                      courses: _courses,
                      onAdd: _addCourse,
                      onExercise: _openExercise,
                      onImport: _importCourse,
                      onTakePhoto: _takeCoursePhoto,
                      onWorksheet: _generateExerciseWorksheet,
                      onSummary: _showSummary,
                      onFlashcards: _openFlashcards,
                      isPremium: _isPremium,
                      onSecretQuest: _openCourseSecretQuest,
                      onDeleteCourses: _deleteCourses,
                      onAddChapter: _addChapter,
                      onAddSubPoint: _addSubPoint,
                      onToggleChapterComplete: _toggleChapterComplete,
                      onToggleSubPointComplete: _toggleSubPointComplete,
                      onNodeRevision: _showNodeRevision,
                      onNodeExercise: _openNodeExercise,
                      onNodeWorksheet: _generateNodeWorksheet,
                      onArchive: () => _navigatorKey.currentState!.push(MaterialPageRoute(builder: (_) => const StudyArtifactArchivePage())),
                    ),
                    _QuestsPage(
                      dailyDone: _dailyQuestDone, quests: _aiQuests,
                      completedQuestIds: _completedQuestIds, loading: _questsLoading,
                      generationsUsed: _questGenerationsThisWeek, isFounder: _isFounder,
                      onRefresh: _generateAiQuests, onVerifyQuest: _verifyAiQuest,
                    ),
                    const GuardianHubPage(),
                    _ProfilePage(
                      points: _points,
                      isFounder: _isFounder,
                      isPremium: _isPremium,
                      onFounderPremiumChanged: _setFounderPremium,
                      rank: _rank,
                      assistantName: _assistantName,
                      assistantStyle: _assistantStyle,
                      assistantIdentity: _assistantIdentity,
                      onAssistantChanged: _changeAssistant,
                      language: _language,
                      onLanguageChanged: _changeLanguage,
                      conversationMode: _conversationMode,
                      onConversationModeChanged: _changeConversationMode,
                    ),
                  ],
                ),
        ),
        floatingActionButton: _loading ? null : FloatingActionButton.extended(
          onPressed: () => _navigatorKey.currentState!.push(MaterialPageRoute(builder: (_) => AssistantChatPage(mode: _assistantIdentity, style: _assistantStyle, course: _courses.isNotEmpty ? _courses.first.name : '', courseContext: _courses.isNotEmpty ? _courses.first.content : '', assistantName: _assistantName, language: _language, conversationMode: _conversationMode))),
          icon: const Icon(Icons.auto_awesome), label: const KText('IA'),
        ),
        bottomNavigationBar: _loading
            ? null
            : NavigationBar(
                selectedIndex: _tab,
                onDestinationSelected: _changeTab,
                destinations: [
                  NavigationDestination(
                    icon: Icon(Icons.grid_view_rounded),
                    label: _uiText('Système'),
                  ),
                  NavigationDestination(
                    icon: Icon(Icons.menu_book_rounded),
                    label: _uiText('Cours'),
                  ),
                  NavigationDestination(
                    icon: Icon(Icons.assignment_turned_in_outlined),
                    label: _uiText('Quêtes'),
                  ),
                  NavigationDestination(
                    icon: Icon(Icons.shield_moon_outlined),
                    label: _uiText('Gardien'),
                  ),
                  NavigationDestination(
                    icon: Icon(Icons.person_outline),
                    label: _uiText('Profil'),
                  ),
                ],
              ),
      ))),
    );
  }

  Future<void> _setFounderPremium(bool enabled) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null || !_isFounder) throw Exception('Action réservée au fondateur.');
    final userRef = FirebaseFirestore.instance.collection('users').doc(user.uid);
    final batch = FirebaseFirestore.instance.batch();
    batch.set(userRef.collection('premiumState').doc('main'), {
      'tier': enabled ? 'premium' : 'free',
      'updatedAt': FieldValue.serverTimestamp(),
      'updatedBy': user.uid,
    });
    batch.set(userRef.collection('premiumAudit').doc(), {
      'tier': enabled ? 'premium' : 'free',
      'actorUid': user.uid,
      'createdAt': FieldValue.serverTimestamp(),
    });
    await batch.commit();
    if (mounted) setState(() => _isPremium = enabled);
  }

  void _openFlashcards(Course course) {
    final sourceParts = <String>[course.content];
    for (final chapter in course.chapters) {
      sourceParts.add(chapter.name);
      sourceParts.add(chapter.content);
      for (final point in chapter.subPoints) {
        sourceParts.add(point.name);
        sourceParts.add(point.content);
      }
    }
    final source = sourceParts.where((part) => part.trim().isNotEmpty).join('\n\n');
    _navigatorKey.currentState?.push(MaterialPageRoute(builder: (_) => FlashcardsPage(
      course: course.name, courseContent: source, language: _language,
    )));
  }

  void _changeTab(int index) {
    setState(() => _tab = index);
    _saveData();
  }

  void _changeConversationMode(String mode) {
    setState(() => _conversationMode = mode);
    _saveData();
  }

  void _changeLanguage(String language) {
    setState(() {
      _language = language;
      setKavelyntUiTranslations({});
    });
    _saveData();
    _loadUiTranslations(language);
  }

  Future<void> _loadUiTranslations(String language) async {
    if (language == 'Français') {
      if (mounted) setState(() => setKavelyntUiTranslations({}));
      return;
    }
    final prefs = await SharedPreferences.getInstance();
    final cacheKey = 'uiTranslations_$language';
    final cached = prefs.getString(cacheKey);
    if (cached != null) {
      try {
        final decoded = jsonDecode(cached);
        if (decoded is Map) {
          final map = decoded.map((key, value) => MapEntry(key.toString(), value.toString()));
          final cacheComplete = _uiTranslationCatalog.every((key) =>
              map[key] != null && map[key]!.trim().isNotEmpty);
          if (cacheComplete) {
            if (mounted && _language == language) {
              setState(() => setKavelyntUiTranslations(Map<String, String>.from(map)));
            }
            return;
          }
        }
      } catch (_) {}
    }
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;
    try {
      final token = await user.getIdToken(true);
      final response = await http.post(
        Uri.parse('https://studymind-assistant-2026.kayumbagradel05.workers.dev/api/translate-ui'),
        headers: {'Content-Type': 'application/json', 'Authorization': 'Bearer $token'},
        body: jsonEncode({'language': language, 'strings': _uiTranslationCatalog}),
      ).timeout(const Duration(seconds: 110));
      Map<String, dynamic> data;
      try {
        final decoded = jsonDecode(response.body);
        data = decoded is Map<String, dynamic> ? decoded : <String, dynamic>{};
      } catch (_) {
        throw Exception('Réponse de traduction illisible.');
      }
      if (response.statusCode < 200 || response.statusCode >= 300) {
        throw Exception(data['error']?.toString() ?? 'Service de traduction indisponible.');
      }
      final translated = data['translations'];
      if (translated is! List || translated.length != _uiTranslationCatalog.length) {
        throw Exception('Le catalogue de traduction est incomplet.');
      }
      final map = <String, String>{};
      for (var i = 0; i < _uiTranslationCatalog.length; i++) {
        final value = translated[i]?.toString().trim() ?? '';
        if (value.isEmpty) throw Exception('Une traduction est manquante.');
        map[_uiTranslationCatalog[i]] = value;
      }
      await prefs.setString(cacheKey, jsonEncode(map));
      if (mounted && _language == language) setState(() => setKavelyntUiTranslations(map));
    } catch (error) {
      debugPrint('Kavelynt UI translation failed: $error');
      if (mounted && _language == language) {
        _messengerKey.currentState?.showSnackBar(SnackBar(content: KText('Traduction de l’interface impossible pour le moment : $error')));
      }
    }
  }

  void _changeAssistant(String identity, String style, [String? customName]) {
    setState(() {
      _assistantIdentity = identity;
      if (customName != null && customName.trim().isNotEmpty) _customAssistantName = customName.trim();
      _assistantName = identity == 'QUEEN' ? 'QUEEN' : identity == 'PERSONNALISÉ' ? _customAssistantName : 'KING';
      _assistantStyle = style;
    });
    _saveData();
  }


  String _weekKey(DateTime date) {
    final thursday = date.add(Duration(days: 4 - date.weekday));
    final year = thursday.year;
    final januaryFourth = DateTime(year, 1, 4);
    final firstMonday = januaryFourth.subtract(Duration(days: januaryFourth.weekday - 1));
    final week = thursday.difference(firstMonday).inDays ~/ 7 + 1;
    return '$year-W${week.toString().padLeft(2, '0')}';
  }

  Future<void> _generateAiQuests() async {
    if (_questsLoading || _courses.isEmpty) return;
    final currentWeek = _weekKey(DateTime.now());
    if (_questGenerationWeek != currentWeek) {
      _questGenerationWeek = currentWeek;
      _questGenerationsThisWeek = 0;
    }
    if (!_isFounder && _questGenerationsThisWeek >= 3) {
      _messengerKey.currentState?.showSnackBar(const SnackBar(content: KText('Limite atteinte : 3 générations de quêtes IA par semaine.')));
      await _saveData();
      return;
    }
    final eligibleCourses = _courses.where((course) => course.content.trim().length >= 20).toList();
    final source = eligibleCourses
        .map((course) => 'MATIÈRE EXACTE: ${course.name}\nCONTENU DU COURS:\n${course.content}')
        .join('\n\n---\n\n')
        .trim();
    if (source.length < 20) {
      _messengerKey.currentState?.showSnackBar(const SnackBar(content: KText('Ajoute le contenu de tes cours pour générer des quêtes.')));
      return;
    }
    setState(() => _questsLoading = true);
    try {
      final raw = await _generateStudyContent(
        task: 'quests',
        course: Course(name: 'Quêtes liées aux matières', detail: 'Quêtes Kavelynt', icon: Icons.assignment, content: source),
        courseNames: eligibleCourses.map((course) => course.name).toList(),
      );
      final cleaned = raw.replaceFirst(RegExp(r'^\s*\x60\x60\x60(?:json)?\s*'), '').replaceFirst(RegExp(r'\s*\x60\x60\x60\s*$'), '').trim();
      final decoded = jsonDecode(cleaned);
      final dynamic quests = decoded is Map<String, dynamic> ? decoded['quests'] : decoded;
      if (quests is! List) throw Exception('Format de quêtes invalide.');
      final generationId = DateTime.now().microsecondsSinceEpoch;
      final items = <Map<String,String>>[];
      for (final quest in quests.whereType<Map>()) {
        final title = quest['title']?.toString() ?? 'Mission Kavelynt';
        final parsedReward = int.tryParse(quest['reward']?.toString() ?? '') ?? 5;
        final requestedCourse = quest['course']?.toString().trim() ?? '';
        final matchingCourse = eligibleCourses.where((item) => item.name.trim().toLowerCase() == requestedCourse.toLowerCase());
        if (matchingCourse.isEmpty) continue;
        items.add({
          'id': 'quest-$generationId-${items.length}',
          'title': title,
          'description': quest['description']?.toString() ?? '',
          'course': matchingCourse.first.name,
          'type': quest['type']?.toString() ?? 'Principale',
          'reward': parsedReward.clamp(1, 20).toString(),
        });
      }
      if (items.length < 2) throw Exception('Le modèle a renvoyé trop peu de quêtes.');
      if (!mounted) return;
      setState(() {
        _aiQuests = items;
        _questCycle = DateTime.now().toUtc().toIso8601String();
        _completedQuestIds = <String>{};
        _questGenerationWeek = currentWeek;
        if (!_isFounder) _questGenerationsThisWeek += 1;
      });
      await _saveData();
    } catch (error) {
      if (mounted) _messengerKey.currentState?.showSnackBar(SnackBar(content: KText('Quêtes IA : $error')));
    } finally {
      if (mounted) setState(() => _questsLoading = false);
    }
  }

  Future<void> _ensureAiQuests() async {
    final date = DateTime.tryParse(_questCycle);
    final expired = date == null || DateTime.now().toUtc().difference(date).inDays >= 14;
    if ((_aiQuests.isEmpty || expired) && (_isFounder || _questGenerationsThisWeek < 3)) {
      await _generateAiQuests();
    }
  }

  Future<void> _verifyAiQuest(Map<String, String> quest) async {
    final id = quest['id'] ?? '';
    if (id.isEmpty || _completedQuestIds.contains(id) || _courses.isEmpty) return;
    final answerController = TextEditingController();
    bool checking = false;
    String feedback = '';
    await showDialog<void>(
      context: _navigatorKey.currentContext!,
      builder: (dialogContext) => StatefulBuilder(
        builder: (dialogContext, setDialogState) => AlertDialog(
          title: KText(quest['title'] ?? 'Quête IA'),
          content: SingleChildScrollView(child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
            KText(quest['description'] ?? ''),
            const SizedBox(height: 10),
            KText('Matière : ${quest['course'] ?? 'Cours'}', style: const TextStyle(color: systemBlue)),
            const SizedBox(height: 12),
            TextField(controller: answerController, maxLines: 5, enabled: !checking, onChanged: (_) => setDialogState(() {}), decoration: InputDecoration(border: OutlineInputBorder(), hintText: _uiText('Explique ce que tu as fait ou réponds à la consigne…'))),
            if (feedback.isNotEmpty) ...[const SizedBox(height: 10), KText(feedback, style: const TextStyle(color: Colors.orangeAccent))],
            if (checking) const Padding(padding: EdgeInsets.only(top: 10), child: LinearProgressIndicator()),
          ])),
          actions: [
            TextButton(onPressed: checking ? null : () => Navigator.pop(dialogContext), child: const KText('Fermer')),
            FilledButton(
              onPressed: checking || answerController.text.trim().length < 12 ? null : () async {
                setDialogState(() { checking = true; feedback = 'KING vérifie ta réalisation…'; });
                try {
                  final courseName = (quest['course'] ?? '').trim().toLowerCase();
                  final matching = _courses.where((c) => c.name.trim().toLowerCase() == courseName);
                  if (matching.isEmpty) {
                    throw Exception('La matière associée à cette quête est introuvable. Actualise les quêtes puis réessaie.');
                  }
                  final sourceCourse = matching.first;
                  // A quest can refer to material stored in chapters or sub-points,
                  // not only to the top-level course text.
                  final courseParts = <String>[sourceCourse.content];
                  for (final chapter in sourceCourse.chapters) {
                    courseParts.add('CHAPITRE : ${chapter.name}');
                    courseParts.add(chapter.content);
                    for (final point in chapter.subPoints) {
                      courseParts.add('SOUS-POINT : ${point.name}');
                      courseParts.add(point.content);
                    }
                  }
                  final completeCourseContent = courseParts
                      .where((part) => part.trim().isNotEmpty)
                      .join('\n\n');
                  if (completeCourseContent.trim().length < 20) {
                    throw Exception('Ajoute le contenu du cours ou de ses chapitres avant de soumettre cette quête.');
                  }
                  final course = Course(
                    name: sourceCourse.name,
                    detail: sourceCourse.detail,
                    icon: sourceCourse.icon,
                    content: completeCourseContent,
                    chapters: sourceCourse.chapters,
                  );
                  final verdict = await _generateStudyContent(
                    task: 'quest_validation',
                    course: course,
                    answer: 'TYPE DE QUÊTE : ${quest['type'] ?? 'Quête'}\\nTITRE DE LA QUÊTE : ${quest['title']}\\nOBJECTIF : ${quest['description']}\\nRÉPONSE / PREUVE FOURNIE PAR L’ÉLÈVE : ${answerController.text.trim()}',
                  );
                  final valid = _hasPositiveAiVerdict(verdict);
                  if (!valid) {
                    setDialogState(() { checking = false; feedback = verdict; });
                    return;
                  }
                  if (mounted && !_completedQuestIds.contains(id)) {
                    setState(() => _completedQuestIds.add(id));
                    await _saveData();
                    _award(int.tryParse(quest['reward'] ?? '5') ?? 5, 'Quête accomplie');
                  }
                  if (dialogContext.mounted) Navigator.pop(dialogContext);
                } catch (error) {
                  setDialogState(() { checking = false; feedback = 'Validation impossible : $error'; });
                }
              },
              child: const KText('Soumettre pour vérification'),
            ),
          ],
        ),
      ),
    );
    answerController.dispose();
  }

  Future<void> _openCourseSecretQuest(Course course) async {
    final alreadyDone = _completedSecretCourseNames.contains(course.name);
    await _navigatorKey.currentState!.push(MaterialPageRoute(
      builder: (_) => CourseSecretQuestPage(
        course: course,
        alreadyCompleted: alreadyDone,
        onCompleted: () {
          if (_completedSecretCourseNames.contains(course.name)) return;
          setState(() => _completedSecretCourseNames.add(course.name));
          _saveData();
          _award(2, 'Quête secrète de ${course.name} terminée');
        },
      ),
    ));
  }

  Future<void> _deleteCourses(List<Course> selected) async {
    if (selected.isEmpty) return;
    final names = selected.map((c) => c.name).toSet();
    setState(() {
      _courses.removeWhere((c) => names.contains(c.name));
      _completedSecretCourseNames.removeAll(names);
    });
    await _saveData();
    if (mounted) _messengerKey.currentState?.showSnackBar(SnackBar(content: KText('${names.length} matière(s) supprimée(s).')));
  }


  void _addCourse() {
    final nameController = TextEditingController();
    final contentController = TextEditingController();
    showDialog(
      context: _navigatorKey.currentContext!,
      builder: (ctx) => AlertDialog(
        title: const KText('Créer une matière'),
        content: SizedBox(width: double.maxFinite, child: SingleChildScrollView(child: Column(mainAxisSize: MainAxisSize.min, children: [
          TextField(controller: nameController, autofocus: true, decoration: InputDecoration(labelText: _uiText('Nom de la matière'), hintText: _uiText('Ex. : Comptabilité générale'))),
          const SizedBox(height: 12),
          TextField(controller: contentController, minLines: 3, maxLines: 7, decoration: InputDecoration(labelText: _uiText('Contenu du cours (facultatif)'), hintText: _uiText('Colle ici ton cours pour permettre à KING de créer des fiches et exercices IA.'), border: OutlineInputBorder())),
        ]))),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const KText('Annuler')),
          FilledButton(
            onPressed: () async {
              final name = nameController.text.trim();              if (name.isEmpty) {
                ScaffoldMessenger.of(ctx).showSnackBar(
                  const SnackBar(content: KText('Donne un nom à cette matière.')),
                );
                return;
              }
              final normalized = name.toLowerCase();
              if (_courses.any((course) => course.name.trim().toLowerCase() == normalized)) {
                ScaffoldMessenger.of(ctx).showSnackBar(
                  const SnackBar(content: KText('Cette matière existe déjà.')),
                );
                return;
              }
              final content = contentController.text.trim();
              final course = Course(
                name: name,
                detail: content.isEmpty
                    ? 'Nouvel espace de cours'
                    : 'Cours ajouté • ${content.length} caractères',
                icon: Icons.auto_stories,
                content: content,
              );
              setState(() => _courses.add(course));
              Navigator.pop(ctx);
              try {
                await _saveData();
                if (mounted) {
                  _messengerKey.currentState!.showSnackBar(
                    SnackBar(content: KText('Matière « $name » créée et enregistrée.')),
                  );
                }
              } catch (error) {
                if (mounted) {
                  _messengerKey.currentState!.showSnackBar(
                    SnackBar(content: KText('Matière créée sur cet appareil ; synchronisation à réessayer : $error')),
                  );
                }
              }
            },
            child: const KText('Créer'),
          ),
        ],
      ),
    ).then((_) { nameController.dispose(); contentController.dispose(); });
  }
  Future<void> _takeCoursePhoto() async {
    try {
      final source = await showModalBottomSheet<ImageSource>(
        context: _navigatorKey.currentContext!,
        builder: (ctx) => SafeArea(child: Column(mainAxisSize: MainAxisSize.min, children: [
          ListTile(leading: const Icon(Icons.photo_library_outlined), title: const KText('Choisir plusieurs photos dans la galerie'), onTap: () => Navigator.pop(ctx, ImageSource.gallery)),
          ListTile(leading: const Icon(Icons.camera_alt_outlined), title: const KText('Photographier plusieurs pages'), onTap: () => Navigator.pop(ctx, ImageSource.camera)),
        ])),
      );
      if (source == null) return;
      final picker = ImagePicker();
      final List<XFile> photos = [];
      if (source == ImageSource.gallery) {
        photos.addAll(await picker.pickMultiImage(imageQuality: 82, maxWidth: 2200));
      } else {
        while (photos.length < 12) {
          final photo = await picker.pickImage(source: ImageSource.camera, imageQuality: 82, maxWidth: 2200);
          if (photo == null) break;
          photos.add(photo);
          if (photos.length >= 12) break;
          final addAnother = await showDialog<bool>(
            context: _navigatorKey.currentContext!,
            builder: (ctx) => AlertDialog(
              title: KText('Page ${photos.length} ajoutée'),
              content: const KText('Veux-tu photographier une autre page du même cours ?'),
              actions: [
                TextButton(onPressed: () => Navigator.pop(ctx, false), child: const KText('Terminer')),
                FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const KText('Ajouter une page')),
              ],
            ),
          );
          if (addAnother != true) break;
        }
      }
      if (photos.isEmpty) return;
      if (photos.length > 12) throw Exception('Sélectionne au maximum 12 pages à la fois.');
      final user = FirebaseAuth.instance.currentUser;
      if (user == null) throw Exception('Connecte-toi à ton compte Firebase.');
      final token = await user.getIdToken(true);
      final extractedPages = <String>[];
      String title = 'Cours photographié';
      for (var index = 0; index < photos.length; index++) {
        final photo = photos[index];
        final bytes = await photo.readAsBytes();
        if (bytes.isEmpty || bytes.length > 8 * 1024 * 1024) {
          throw Exception('La photo ${index + 1} doit faire moins de 8 Mo. Réduis sa résolution puis réessaie.');
        }
        final response = await http.post(
          Uri.parse('https://studymind-assistant-2026.kayumbagradel05.workers.dev/api/generate'),
          headers: {'Content-Type': 'application/json', 'Authorization': 'Bearer $token'},
          body: jsonEncode({'task': 'extract_course', 'course': 'Cours photographié', 'imageBase64': base64Encode(bytes), 'mimeType': photo.mimeType ?? 'image/jpeg'}),
        ).timeout(const Duration(seconds: 100));
        Map<String, dynamic> data;
        try {
          final decoded = jsonDecode(response.body);
          data = decoded is Map<String, dynamic> ? decoded : <String, dynamic>{};
        } catch (_) {
          throw Exception('La page ${index + 1} a renvoyé une réponse illisible.');
        }
        if (response.statusCode < 200 || response.statusCode >= 300) {
          throw Exception(data['error']?.toString() ?? 'Extraction de la page ${index + 1} impossible (HTTP ${response.statusCode}).');
        }
        final extracted = data['content']?.toString().trim() ?? '';
        if (extracted.length < 20) throw Exception('La page ${index + 1} est trop floue ou illisible. Reprends-la avec une bonne lumière.');
        final lines = extracted.split('\n');
        if (index == 0) {
          final firstLine = lines.isNotEmpty ? lines.first.trim() : '';
          if (firstLine.toUpperCase().startsWith('TITRE:')) title = firstLine.substring(6).trim();
          extractedPages.add(index == 0 && title != 'Cours photographié' ? lines.skip(1).join('\n').trim() : extracted);
        } else {
          extractedPages.add('PAGE ${index + 1}\n$extracted');
        }
      }
      if (title.trim().isEmpty) title = 'Cours photographié';
      if (_courses.any((c) => c.name.trim().toLowerCase() == title.toLowerCase())) {
        throw Exception('Une matière portant ce nom existe déjà.');
      }
      final content = extractedPages.where((page) => page.trim().isNotEmpty).join('\n\n');
      if (content.length < 30) throw Exception('Le texte extrait est trop court pour créer une matière.');
      final course = Course(name: title, detail: '${photos.length} page(s) photographiée(s) • ${content.length} caractères', icon: Icons.camera_alt_outlined, content: content);
      setState(() => _courses.add(course));
      await _saveData();
      if (!mounted) return;
      _messengerKey.currentState?.showSnackBar(SnackBar(content: KText('Matière « $title » créée à partir de ${photos.length} page(s).')));
      _showSummary(course);
    } catch (error) {
      if (!mounted) return;
      _messengerKey.currentState?.showSnackBar(SnackBar(content: KText('Import des photos impossible : $error')));
    }
  }

  Future<Map<String, String>> _generateWorksheetData({required Course course, required String difficulty, required int questionCount}) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) throw Exception('Connecte-toi à ton compte Firebase.');
    if (course.content.trim().length < 20) throw Exception('Ajoute le contenu du chapitre avant de créer une feuille PDF.');
    final token = await user.getIdToken(true);
    final response = await http.post(
      Uri.parse('https://studymind-assistant-2026.kayumbagradel05.workers.dev/api/generate'),
      headers: {'Content-Type': 'application/json', 'Authorization': 'Bearer $token'},
      body: jsonEncode({'task': 'worksheet', 'course': course.name, 'text': course.content, 'difficulty': difficulty, 'questionCount': questionCount, 'language': _language}),
    ).timeout(const Duration(seconds: 120));
    Map<String, dynamic> data;
    try {
      final decoded = jsonDecode(response.body);
      data = decoded is Map<String, dynamic> ? decoded : <String, dynamic>{};
    } catch (_) {
      throw Exception('Réponse IA illisible (HTTP ${response.statusCode}).');
    }
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw Exception(data['error']?.toString() ?? 'Service IA indisponible (HTTP ${response.statusCode}).');
    }
    final questions = data['content']?.toString().trim() ?? '';
    final answerKey = data['answerKey']?.toString().trim() ?? '';
    if (questions.length < 30 || answerKey.length < 10) {
      throw Exception('Les questions et le corrigé n’ont pas été séparés correctement. Réessaie.');
    }
    return {'content': questions, 'answerKey': answerKey};
  }

  Future<String> _saveWorksheetAnswerKey(Course course, String answerKey) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) throw Exception('Connexion requise pour enregistrer le corrigé privé.');
    final id = 'worksheet-${DateTime.now().microsecondsSinceEpoch}';
    await FirebaseFirestore.instance.collection('users').doc(user.uid).collection('worksheetAnswerKeys').doc(id).set({
      'course': course.name,
      'answerKey': answerKey,
      'createdAt': FieldValue.serverTimestamp(),
    });
    return id;
  }

  Future<void> _generateExerciseWorksheet(Course course) async {
    if (course.content.trim().length < 20) {
      _messengerKey.currentState?.showSnackBar(const SnackBar(content: KText('Ajoute le contenu du cours avant de créer une feuille d’exercices.')));
      return;
    }
    String difficulty = 'Moyen';
    int questionCount = 10;
    final options = await showDialog<bool>(
      context: _navigatorKey.currentContext!,
      builder: (ctx) => StatefulBuilder(builder: (ctx, setDialogState) => AlertDialog(
        title: const KText('Personnaliser la feuille PDF'),
        content: Column(mainAxisSize: MainAxisSize.min, children: [
          DropdownButtonFormField<String>(
            value: difficulty,
            decoration: InputDecoration(labelText: _uiText('Niveau de difficulté')),
            items: const ['Facile', 'Moyen', 'Difficile', 'Progressif'].map((v) => DropdownMenuItem(value: v, child: KText(v))).toList(),
            onChanged: (v) { if (v != null) setDialogState(() => difficulty = v); },
          ),
          const SizedBox(height: 12),
          DropdownButtonFormField<int>(
            value: questionCount,
            decoration: InputDecoration(labelText: _uiText('Nombre de questions')),
            items: const [5, 10, 15, 20].map((v) => DropdownMenuItem(value: v, child: KText('$v questions'))).toList(),
            onChanged: (v) { if (v != null) setDialogState(() => questionCount = v); },
          ),
        ]),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const KText('Annuler')),
          FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const KText('Générer')),
        ],
      )),
    );
    if (options != true) return;
    showDialog(context: _navigatorKey.currentContext!, barrierDismissible: false, builder: (_) => const AlertDialog(content: Row(children: [CircularProgressIndicator(), SizedBox(width: 14), Expanded(child: KText('KING prépare ta feuille d’exercices…'))])));
    try {
      final worksheet = await _generateWorksheetData(course: course, difficulty: difficulty, questionCount: questionCount);
      final content = worksheet['content']!;
      await _saveWorksheetAnswerKey(course, worksheet['answerKey']!);
      try { await _saveStudyArtifact('worksheet', course, content); } catch (e) { debugPrint('Worksheet archive failed: $e'); }
      if (!mounted) return;
      _navigatorKey.currentState?.pop();
      final document = PdfDocument();
      try {
        final page = document.pages.add();
        final printable = 'Kavelynt • ${course.name}\nFEUILLE D’EXERCICES\nDifficulté : $difficulty • $questionCount questions\n\n$content\n\nNom : __________________________    Date : ______________';
        PdfTextElement(text: printable, font: PdfStandardFont(PdfFontFamily.helvetica, 11)).draw(
          page: page,
          bounds: Rect.fromLTWH(36, 36, page.getClientSize().width - 72, page.getClientSize().height - 72),
          format: PdfLayoutFormat(layoutType: PdfLayoutType.paginate),
        );
        final bytes = Uint8List.fromList(await document.save());
        final safeName = course.name.replaceAll(RegExp(r'[^a-zA-Z0-9_-]+'), '_');
        if (!mounted) return;
        showDialog<void>(
          context: _navigatorKey.currentContext!,
          builder: (ctx) => AlertDialog(
            title: const KText('Ta feuille PDF est prête'),
            content: KText('$questionCount questions • $difficulty\nTu peux enregistrer le PDF sur ton appareil ou l’imprimer.'),
            actions: [
              TextButton(onPressed: () {
                Navigator.pop(ctx);
                _navigatorKey.currentState?.push(MaterialPageRoute(builder: (_) => WorksheetSubmissionPage(
                  course: course,
                  answerKey: worksheet['answerKey']!,
                  language: _language,
                )));
              }, child: const KText('Corriger mes réponses en photos')),
              TextButton(onPressed: () async {
                try {
                  await FileSaver.instance.saveAs(name: 'Kavelynt-$safeName', bytes: bytes, ext: 'pdf', mimeType: MimeType.pdf);
                  _messengerKey.currentState?.showSnackBar(const SnackBar(content: KText('PDF enregistré. Tu peux ensuite envoyer tes réponses en photos ou vidéo depuis cette fenêtre.')));
                } catch (error) {
                  if (ctx.mounted) ScaffoldMessenger.of(ctx).showSnackBar(SnackBar(content: KText('Téléchargement impossible : $error')));
                }
              }, child: const KText('Télécharger PDF')),
              FilledButton(onPressed: () async {
                await Printing.layoutPdf(name: 'Kavelynt-$safeName.pdf', onLayout: (_) async => bytes);
              }, child: const KText('Imprimer')),
            ],
          ),
        );
      } finally {
        document.dispose();
      }
    } catch (error) {
      if (!mounted) return;
      _navigatorKey.currentState?.pop();
      _messengerKey.currentState?.showSnackBar(SnackBar(content: KText('Feuille d’exercices impossible : $error')));
    }
  }

  void _toggleChapterComplete(Course course, StudyChapter chapter) {
    setState(() {
      chapter.completed = !chapter.completed;
      for (final point in chapter.subPoints) { point.completed = chapter.completed; }
    });
    _saveData();
  }

  void _toggleSubPointComplete(Course course, StudyChapter chapter, StudySubPoint point) {
    setState(() {
      point.completed = !point.completed;
      chapter.completed = chapter.subPoints.isNotEmpty && chapter.subPoints.every((item) => item.completed);
    });
    _saveData();
  }

  Future<void> _addChapter(Course course) async {
    if (!_isFounder && course.chapters.length >= 5) {
      _messengerKey.currentState?.showSnackBar(const SnackBar(content: KText('Limite atteinte : 5 chapitres maximum par matière.')));
      return;
    }
    final name = TextEditingController();
    final content = TextEditingController();
    final result = await showDialog<bool>(context: _navigatorKey.currentContext!, builder: (ctx) => AlertDialog(
      title: KText('Ajouter un chapitre • ${course.name}'),
      content: SizedBox(width: double.maxFinite, child: Column(mainAxisSize: MainAxisSize.min, children: [
        TextField(controller: name, decoration: InputDecoration(labelText: _uiText('Nom du chapitre'))),
        const SizedBox(height: 10),
        TextField(controller: content, minLines: 2, maxLines: 5, decoration: InputDecoration(labelText: _uiText('Contenu du chapitre (facultatif)'))),
      ])),
      actions: [
        TextButton(onPressed: () => Navigator.pop(ctx, false), child: const KText('Annuler')),
        FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const KText('Ajouter')),
      ],
    ));
    if (result == true && name.text.trim().isNotEmpty) {
      setState(() => course.chapters.add(StudyChapter(name: name.text.trim(), content: content.text.trim())));
      await _saveData();
    }
    name.dispose(); content.dispose();
  }

  Future<void> _addSubPoint(Course course, StudyChapter chapter) async {
    if (!_isFounder && chapter.subPoints.length >= 7) {
      _messengerKey.currentState?.showSnackBar(const SnackBar(content: KText('Limite atteinte : 7 sous-points maximum par chapitre.')));
      return;
    }
    final name = TextEditingController();
    final content = TextEditingController();
    final result = await showDialog<bool>(context: _navigatorKey.currentContext!, builder: (ctx) => AlertDialog(
      title: KText('Ajouter un sous-point • ${chapter.name}'),
      content: SizedBox(width: double.maxFinite, child: Column(mainAxisSize: MainAxisSize.min, children: [
        TextField(controller: name, decoration: InputDecoration(labelText: _uiText('Nom du sous-point'))),
        const SizedBox(height: 10),
        TextField(controller: content, minLines: 2, maxLines: 5, decoration: InputDecoration(labelText: _uiText('Contenu du sous-point (facultatif)'))),
      ])),
      actions: [
        TextButton(onPressed: () => Navigator.pop(ctx, false), child: const KText('Annuler')),
        FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const KText('Ajouter')),
      ],
    ));
    if (result == true && name.text.trim().isNotEmpty) {
      setState(() => chapter.subPoints.add(StudySubPoint(name: name.text.trim(), content: content.text.trim())));
      await _saveData();
    }
    name.dispose(); content.dispose();
  }

  Future<void> _importCourse() async {
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['pdf', 'txt', 'md'],
        withData: true,
      );
      if (result == null || result.files.isEmpty) return;
      final file = result.files.single;
      final bytes = file.bytes ?? (file.path != null ? await readLocalFileBytes(file.path!) : null);
      if (bytes == null) throw Exception('Fichier inaccessible.');
      String extracted;
      final extension = (file.extension ?? '').toLowerCase();
      if (extension == 'pdf') {
        final document = PdfDocument(inputBytes: bytes);
        try {
          extracted = PdfTextExtractor(document).extractText();
        } finally {
          document.dispose();
        }
      } else {
        extracted = utf8.decode(bytes, allowMalformed: true);
      }
      if (extracted.trim().isEmpty) {
        throw Exception('Aucun texte détecté. Pour un PDF scanné ou une photo, une fonction OCR sera nécessaire.');
      }
      final title = file.name.replaceAll(RegExp(r'\.(pdf|txt|md)$', caseSensitive: false), '');
      final course = Course(
        name: title.isEmpty ? 'Cours importé' : title,
        detail: 'Document importé • ${extracted.length} caractères',
        icon: Icons.description_outlined,
        content: extracted,
      );
      setState(() => _courses.add(course));
      await _saveData();
      if (!mounted) return;
      _messengerKey.currentState!.showSnackBar(const SnackBar(content: KText('Cours importé et enregistré sur cet appareil.')));
      _showSummary(course);
    } catch (error) {
      if (!mounted) return;
      _messengerKey.currentState!.showSnackBar(SnackBar(content: KText('Import impossible : $error')));
    }
  }

  Future<void> _showSummary(Course course) async {
    if (course.content.trim().length < 20) {
      _comingSoon(_navigatorKey.currentContext!, 'Ajoute le contenu de cette matière avec Importer un cours pour créer une fiche IA.');
      return;
    }
    showDialog(context: _navigatorKey.currentContext!, barrierDismissible: false, builder: (ctx) => const AlertDialog(content: Row(children: [CircularProgressIndicator(), SizedBox(width: 16), Expanded(child: KText('KING prépare ta fiche de révision…'))])));
    try {
      final generated = await _generateStudyContent(task: 'revision', course: course);
      // L'affichage ne dépend pas des règles Firestore : conserver la fiche même
      // si son archivage cloud échoue.
      try { await _saveStudyArtifact('revision', course, generated); }
      catch (saveError) { debugPrint('Kavelynt fiche non archivée : $saveError'); }
      if (!mounted) return;
      _navigatorKey.currentState?.pop();
      showDialog(context: _navigatorKey.currentContext!, builder: (ctx) => AlertDialog(title: KText('Fiche IA • ${course.name}'), content: SizedBox(width: double.maxFinite, child: SingleChildScrollView(child: SelectableText(generated))), actions: [TextButton(onPressed: () { Navigator.pop(ctx); _navigatorKey.currentState?.push(MaterialPageRoute(builder: (_) => const StudyArtifactArchivePage())); }, child: const KText('Mes documents')), TextButton(onPressed: () => Navigator.pop(ctx), child: const KText('Fermer'))]));
    } catch (error) {
      if (!mounted) return;
      _navigatorKey.currentState?.pop();
      _messengerKey.currentState!.showSnackBar(SnackBar(content: KText('Création de fiche impossible : $error')));
    }
  }
  Course _makeNodeCourse(Course parent, String nodeName, String content) => Course(
    name: '${parent.name} • $nodeName',
    detail: 'Contenu ciblé : $nodeName',
    icon: parent.icon,
    content: content.trim(),
  );

  void _showNodeRevision(Course parent, String nodeName, String content) {
    if (content.trim().length < 20) {
      _messengerKey.currentState?.showSnackBar(const SnackBar(content: KText('Ajoute le contenu de ce chapitre ou sous-point avant de générer sa fiche.')));
      return;
    }
    _showSummary(_makeNodeCourse(parent, nodeName, content));
  }

  void _openNodeExercise(Course parent, String nodeName, String content) {
    if (content.trim().length < 20) {
      _messengerKey.currentState?.showSnackBar(const SnackBar(content: KText('Ajoute le contenu de ce chapitre ou sous-point avant de générer un exercice.')));
      return;
    }
    _openExercise(_makeNodeCourse(parent, nodeName, content));
  }

  void _generateNodeWorksheet(Course parent, String nodeName, String content) {
    if (content.trim().length < 20) {
      _messengerKey.currentState?.showSnackBar(const SnackBar(content: KText('Ajoute le contenu de ce chapitre ou sous-point avant de créer un PDF.')));
      return;
    }
    _generateExerciseWorksheet(_makeNodeCourse(parent, nodeName, content));
  }

  void _openExercise(Course course) {
    final exerciseId = course.name;
    Navigator.push(
      _navigatorKey.currentContext!,
      MaterialPageRoute(
        builder: (_) => ExercisePage(
          course: course,
          language: _language,
          alreadySubmitted: _completedExercises.contains(exerciseId),
          onAward: _award,
          onSubmitted: () {
            if (_completedExercises.contains(exerciseId)) return;
            setState(() => _completedExercises.add(exerciseId));
            _saveData();

            if (!_dailyQuestDone) {
              setState(() => _dailyQuestDone = true);
              _saveData();
              _award(1, 'Mission quotidienne terminée');
            }
          },
        ),
      ),
    );
  }
}


class StudySubPoint {
  StudySubPoint({required this.name, this.content = '', this.revisionSheetsCreated = 0, this.completed = false, List<String>? photoUrls})
      : photoUrls = photoUrls ?? [];
  final String name;
  final String content;
  int revisionSheetsCreated;
  bool completed;
  final List<String> photoUrls;
  Map<String, dynamic> toJson() => {'name': name, 'content': content, 'revisionSheetsCreated': revisionSheetsCreated, 'completed': completed, 'photoUrls': photoUrls};
  factory StudySubPoint.fromJson(Map<String, dynamic> json) => StudySubPoint(
    name: json['name']?.toString() ?? 'Sous-point',
    content: json['content']?.toString() ?? '',
    revisionSheetsCreated: (json['revisionSheetsCreated'] as num?)?.toInt() ?? 0,
    completed: json['completed'] as bool? ?? false,
    photoUrls: (json['photoUrls'] as List?)?.map((e) => e.toString()).toList(),
  );
}

class StudyChapter {
  StudyChapter({required this.name, this.content = '', List<StudySubPoint>? subPoints,
    this.revisionSheetsCreated = 0, this.exerciseGenerations = 0, this.pdfDownloads = 0, this.completed = false, List<String>? photoUrls})
      : subPoints = subPoints ?? [], photoUrls = photoUrls ?? [];
  final String name;
  final String content;
  final List<StudySubPoint> subPoints;
  int revisionSheetsCreated;
  int exerciseGenerations;
  int pdfDownloads;
  bool completed;
  double get progress => subPoints.isEmpty ? (completed ? 1.0 : 0.0) : subPoints.where((point) => point.completed).length / subPoints.length;
  final List<String> photoUrls;
  Map<String, dynamic> toJson() => {
    'name': name, 'content': content, 'subPoints': subPoints.map((e) => e.toJson()).toList(),
    'revisionSheetsCreated': revisionSheetsCreated, 'exerciseGenerations': exerciseGenerations,
    'pdfDownloads': pdfDownloads, 'completed': completed, 'photoUrls': photoUrls,
  };
  factory StudyChapter.fromJson(Map<String, dynamic> json) => StudyChapter(
    name: json['name']?.toString() ?? 'Chapitre',
    content: json['content']?.toString() ?? '',
    subPoints: (json['subPoints'] as List?)?.whereType<Map>().map((e) => StudySubPoint.fromJson(Map<String, dynamic>.from(e))).toList(),
    revisionSheetsCreated: (json['revisionSheetsCreated'] as num?)?.toInt() ?? 0,
    exerciseGenerations: (json['exerciseGenerations'] as num?)?.toInt() ?? 0,
    pdfDownloads: (json['pdfDownloads'] as num?)?.toInt() ?? 0,
    completed: json['completed'] as bool? ?? false,
    photoUrls: (json['photoUrls'] as List?)?.map((e) => e.toString()).toList(),
  );
}

class Course {
  Course({required this.name, required this.detail, required this.icon, this.content = '', List<StudyChapter>? chapters})
      : chapters = chapters ?? [];

  final String name;
  final String detail;
  final IconData icon;
  final String content;
  final List<StudyChapter> chapters;
  double get progress => chapters.isEmpty ? 0.0 : chapters.map((chapter) => chapter.progress).fold<double>(0.0, (sum, value) => sum + value) / chapters.length;

  Map<String, dynamic> toJson() => {
    'name': name, 'detail': detail, 'iconCodePoint': icon.codePoint,
    'fontFamily': icon.fontFamily, 'fontPackage': icon.fontPackage, 'content': content,
    'chapters': chapters.map((e) => e.toJson()).toList(),
  };

  factory Course.fromJson(Map<String, dynamic> json) => Course(
    name: json['name'] as String? ?? 'Matière',
    detail: json['detail'] as String? ?? '',
    content: json['content'] as String? ?? '',
    chapters: (json['chapters'] as List?)?.whereType<Map>().map((e) => StudyChapter.fromJson(Map<String, dynamic>.from(e))).toList(),
    icon: IconData(json['iconCodePoint'] as int? ?? Icons.auto_stories.codePoint,
      fontFamily: json['fontFamily'] as String? ?? 'MaterialIcons',
      fontPackage: json['fontPackage'] as String?),
  );
}

class _ProgressTreeIcon extends StatelessWidget {
  const _ProgressTreeIcon({required this.icon, required this.progress});
  final IconData icon;
  final double progress;

  @override
  Widget build(BuildContext context) {
    final value = progress.clamp(0.0, 1.0).toDouble();
    final percent = (value * 100).round();
    return SizedBox(width: 48, height: 48, child: Stack(alignment: Alignment.center, children: [
      SizedBox.expand(child: CircularProgressIndicator(value: value, strokeWidth: 3, backgroundColor: Colors.white12, valueColor: const AlwaysStoppedAnimation<Color>(systemBlue))),
      Column(mainAxisSize: MainAxisSize.min, children: [Icon(icon, size: 17, color: kavelyntGold), KText('${percent}%', style: const TextStyle(fontSize: 9, fontWeight: FontWeight.w900))]),
    ]));
  }
}

class _RankPromotionDialog extends StatefulWidget {
  const _RankPromotionDialog({required this.previousRank, required this.rank});

  final String previousRank;
  final String rank;

  @override
  State<_RankPromotionDialog> createState() => _RankPromotionDialogState();
}

class _RankPromotionDialogState extends State<_RankPromotionDialog>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1500),
  )..forward();

  Color get _accent {
    switch (widget.rank) {
      case 'SSS': return const Color(0xFFFFD76A);
      case 'SS': return const Color(0xFFCF9BFF);
      case 'S': return const Color(0xFFFFB65C);
      case 'A': return const Color(0xFF69D8FF);
      case 'B': return const Color(0xFF70E0B0);
      case 'C': return const Color(0xFF8DB7FF);
      case 'D': return const Color(0xFFB5C7D8);
      default: return const Color(0xFF72CFFF);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 24),
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, child) {
          final pulse = 0.88 + (_controller.value * 0.12);
          return Transform.scale(
            scale: pulse,
            child: Container(
              padding: const EdgeInsets.fromLTRB(24, 30, 24, 24),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(28),
                gradient: const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [Color(0xFF142C48), Color(0xFF071321), Color(0xFF102B45)],
                ),
                border: Border.all(color: _accent.withValues(alpha: 0.8), width: 1.8),
                boxShadow: [
                  BoxShadow(color: _accent.withValues(alpha: 0.32 * _controller.value), blurRadius: 38, spreadRadius: 5),
                ],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Opacity(
                    opacity: Curves.easeOut.transform(_controller.value.clamp(0.0, 1.0)),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        Icon(Icons.auto_awesome, color: _accent, size: 25),
                        Icon(Icons.stars_rounded, color: _accent, size: 38),
                        Icon(Icons.auto_awesome, color: _accent, size: 25),
                      ],
                    ),
                  ),
                  const SizedBox(height: 18),
                  KText('PROMOTION !', style: TextStyle(color: _accent, fontSize: 17, fontWeight: FontWeight.w900, letterSpacing: 3)),
                  const SizedBox(height: 8),
                  const KText('NOUVEAU RANG DÉBLOQUÉ', textAlign: TextAlign.center, style: TextStyle(color: Colors.white70, fontSize: 12, letterSpacing: 1.4, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 18),
                  KText(
                    widget.rank,
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 76,
                      height: 1,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 4,
                      shadows: [Shadow(color: _accent.withValues(alpha: 0.9), blurRadius: 28)],
                    ),
                  ),
                  const SizedBox(height: 12),
                  KText('Rang ${widget.previousRank}  →  ${widget.rank}', style: const TextStyle(color: Colors.white70, fontSize: 15, fontWeight: FontWeight.w600)),
                  const SizedBox(height: 22),
                  KText('Ton travail porte ses fruits.', textAlign: TextAlign.center, style: TextStyle(color: _accent, fontSize: 15, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 24),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton(
                      style: FilledButton.styleFrom(backgroundColor: _accent, foregroundColor: const Color(0xFF071321), padding: const EdgeInsets.symmetric(vertical: 14)),
                      onPressed: () => Navigator.of(context).pop(),
                      child: const KText('CONTINUER', style: TextStyle(fontWeight: FontWeight.w900, letterSpacing: 1)),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class _Dashboard extends StatelessWidget {
  const _Dashboard({required this.points, required this.rank, required this.nextRankAt, required this.courses, required this.onOpenCourses, required this.onOpenQuests});
  final int points, nextRankAt;
  final String rank;
  final List<Course> courses;
  final VoidCallback onOpenCourses, onOpenQuests;

  @override
  Widget build(BuildContext context) {
    final previous = _previousThreshold(points);
    final progress = points >= 5000 ? 1.0 : ((points - previous) / (nextRankAt - previous)).clamp(0.0, 1.0);
    final remaining = points >= 5000 ? 0 : nextRankAt - points;
    return Container(
      decoration: const BoxDecoration(gradient: LinearGradient(begin: Alignment.topCenter,end: Alignment.bottomCenter,colors:[Color(0xFF100522),Color(0xFF070311),Color(0xFF030109)])),
      child: Stack(children:[
        Positioned(top:20,right:-60,child:_orb(200,kavelyntPurple)),
        Positioned(top:360,left:-70,child:_orb(190,const Color(0xFF5B16D6))),
        ListView(padding:const EdgeInsets.fromLTRB(18,14,18,30),children:[
          Row(children:[
            Container(width:48,height:48,decoration:BoxDecoration(borderRadius:BorderRadius.circular(15),gradient:const LinearGradient(colors:[Color(0xFF4A00C8),Color(0xFFB000FF)]),boxShadow:[BoxShadow(color:kavelyntPurple.withOpacity(.5),blurRadius:20)]),child:const Icon(Icons.auto_awesome,color:Colors.white,size:29)),
            const SizedBox(width:12),
            const Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[KText('Kavelynt',style:TextStyle(fontSize:22,fontWeight:FontWeight.w900,color:Colors.white)),KText('Apprendre • Réviser • Réussir',style:TextStyle(color:Color(0xFFB98BFF),fontSize:11,fontWeight:FontWeight.w600))])),
            _pill(Icons.workspace_premium,'Rang $rank',kavelyntPurple),
            const SizedBox(width:6),
            _pill(Icons.star_rounded,'$points XP',kavelyntGold),
          ]),
          const SizedBox(height:22),
          Container(padding:const EdgeInsets.all(20),decoration:BoxDecoration(borderRadius:BorderRadius.circular(28),gradient:const LinearGradient(begin:Alignment.topLeft,end:Alignment.bottomRight,colors:[Color(0xFF241044),Color(0xFF10051F),Color(0xFF090313)]),border:Border.all(color:kavelyntPurple.withOpacity(.8)),boxShadow:[BoxShadow(color:kavelyntPurple.withOpacity(.22),blurRadius:28),BoxShadow(color:kavelyntGold.withOpacity(.08),blurRadius:35)]),
            child:Column(children:[
              Row(children:[
                Container(width:62,height:62,decoration:BoxDecoration(shape:BoxShape.circle,color:kavelyntPurple.withOpacity(.18),border:Border.all(color:kavelyntGold,width:1.5)),child:const Icon(Icons.workspace_premium,color:kavelyntGold,size:36)),
                const SizedBox(width:14),
                Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
                  const KText('TON RANG ACTUEL',style:TextStyle(color:Color(0xFFC49AFF),fontSize:11,letterSpacing:1.5,fontWeight:FontWeight.bold)),
                  KText('Rang $rank',style:const TextStyle(color:Colors.white,fontSize:23,fontWeight:FontWeight.w900)),
                  KText(points>=5000?'Rang maximal atteint':'Encore $remaining XP pour progresser',style:const TextStyle(color:Color(0xFFBDA8D7),fontSize:11)),
                ])),
                const Icon(Icons.auto_awesome,color:kavelyntGold,size:30),
              ]),
              const SizedBox(height:20),
              Container(width:116,height:116,decoration:BoxDecoration(shape:BoxShape.circle,gradient:const LinearGradient(colors:[Color(0xFFFFE28A),Color(0xFFFFA900),Color(0xFFB95B00)]),border:Border.all(color:const Color(0xFFFFF0B8),width:2),boxShadow:[BoxShadow(color:kavelyntGold.withOpacity(.65),blurRadius:28,spreadRadius:3),BoxShadow(color:kavelyntPurple.withOpacity(.7),blurRadius:35,spreadRadius:8)]),child:Center(child:KText(rank,style:const TextStyle(color:Color(0xFF35104F),fontSize:58,fontWeight:FontWeight.w900,shadows:[Shadow(color:Colors.white54,blurRadius:8)])))),
              const SizedBox(height:12),
              const KText('TON RANG • TON ASCENSION',style:TextStyle(color:kavelyntGold,fontSize:12,fontWeight:FontWeight.w900,letterSpacing:1.8)),
              const SizedBox(height:18),
              ClipRRect(borderRadius:BorderRadius.circular(30),child:Stack(children:[
                Container(height:13,color:Colors.white.withOpacity(.09)),
                FractionallySizedBox(widthFactor:progress,child:Container(height:13,decoration:const BoxDecoration(gradient:LinearGradient(colors:[Color(0xFF8B2CFF),Color(0xFFE04DFF),Color(0xFFFFC83D)])))),
              ])),
              const SizedBox(height:8),
              Row(mainAxisAlignment:MainAxisAlignment.spaceBetween,children:[KText('$points XP',style:const TextStyle(color:Color(0xFFE6D5FF),fontSize:12,fontWeight:FontWeight.bold)),KText(points>=5000?'MAX':'$nextRankAt XP',style:const TextStyle(color:kavelyntGold,fontSize:12,fontWeight:FontWeight.bold))]),
              const SizedBox(height:17),
              Container(padding:const EdgeInsets.symmetric(horizontal:14,vertical:11),decoration:BoxDecoration(color:const Color(0xFF170A2B),borderRadius:BorderRadius.circular(16),border:Border.all(color:kavelyntGold.withOpacity(.8))),child:Row(mainAxisAlignment:MainAxisAlignment.center,children:[const Icon(Icons.bolt,color:kavelyntGold,size:20),const SizedBox(width:7),KText(points>=5000?'RANG SUPRÊME ATTEINT':'PROCHAIN OBJECTIF : $nextRankAt XP',style:const TextStyle(color:kavelyntGold,fontSize:11,fontWeight:FontWeight.w900,letterSpacing:.6))])),
            ]),
          ),
          const SizedBox(height:18),
          Row(children:[
            Expanded(child:_stat(Icons.menu_book_rounded,'${courses.length}','Matières',const Color(0xFFB76BFF))),
            const SizedBox(width:9),
            Expanded(child:_stat(Icons.star_rounded,'$points','XP gagnés',kavelyntGold)),
            const SizedBox(width:9),
            Expanded(child:_stat(Icons.local_fire_department_rounded,'∞','Progression',const Color(0xFFFF8B5B))),
          ]),
          const SizedBox(height:22),
          const KText('TON PARCOURS',style:TextStyle(color:Color(0xFFC49AFF),fontSize:12,fontWeight:FontWeight.w900,letterSpacing:1.8)),
          const SizedBox(height:12),
          Row(children:[
            Expanded(child:_feature(Icons.menu_book_rounded,'Mes cours','Apprendre et réviser',onOpenCourses)),
            const SizedBox(width:12),
            Expanded(child:_feature(Icons.flag_rounded,'Quêtes','Défis et récompenses',onOpenQuests)),
          ]),
          const SizedBox(height:20),
          Row(mainAxisAlignment:MainAxisAlignment.spaceBetween,children:[const KText('MES MATIÈRES',style:TextStyle(color:Color(0xFFC49AFF),fontSize:12,fontWeight:FontWeight.w900,letterSpacing:1.8)),TextButton(onPressed:onOpenCourses,child:const KText('Tout voir',style:TextStyle(color:kavelyntGold)))]),
          if(courses.isEmpty)_feature(Icons.add_circle_outline,'Ajouter une matière','Commence ton parcours',onOpenCourses)
          else ...courses.take(3).map((course)=>Container(margin:const EdgeInsets.only(bottom:9),decoration:BoxDecoration(color:const Color(0xFF120822),borderRadius:BorderRadius.circular(17),border:Border.all(color:kavelyntPurple.withOpacity(.35))),child:ListTile(leading:Icon(course.icon,color:const Color(0xFFC18AFF)),title:KText(course.name,style:const TextStyle(color:Colors.white,fontWeight:FontWeight.bold)),subtitle:KText(course.detail,style:const TextStyle(color:Color(0xFFB6A5C9))),trailing:const Icon(Icons.chevron_right,color:kavelyntGold),onTap:onOpenCourses))),
        ]),
      ]),
    );
  }

  Widget _pill(IconData icon,String label,Color color)=>Container(padding:const EdgeInsets.symmetric(horizontal:8,vertical:8),decoration:BoxDecoration(color:color.withOpacity(.13),borderRadius:BorderRadius.circular(24),border:Border.all(color:color.withOpacity(.65))),child:Row(mainAxisSize:MainAxisSize.min,children:[Icon(icon,size:14,color:color),const SizedBox(width:4),KText(label,style:TextStyle(color:color,fontSize:10,fontWeight:FontWeight.w900))]));
  Widget _stat(IconData icon,String value,String label,Color color)=>Container(padding:const EdgeInsets.symmetric(vertical:14,horizontal:5),decoration:BoxDecoration(color:const Color(0xFF120822),borderRadius:BorderRadius.circular(16),border:Border.all(color:color.withOpacity(.35))),child:Column(children:[Icon(icon,color:color,size:22),const SizedBox(height:6),KText(value,style:const TextStyle(color:Colors.white,fontWeight:FontWeight.w900,fontSize:16)),KText(label,textAlign:TextAlign.center,style:const TextStyle(color:Color(0xFFB6A5C9),fontSize:10))]));
  Widget _feature(IconData icon,String title,String subtitle,VoidCallback action)=>InkWell(onTap:action,borderRadius:BorderRadius.circular(18),child:Container(padding:const EdgeInsets.all(15),decoration:BoxDecoration(color:const Color(0xFF16092A),borderRadius:BorderRadius.circular(18),border:Border.all(color:kavelyntPurple.withOpacity(.55)),boxShadow:[BoxShadow(color:kavelyntPurple.withOpacity(.10),blurRadius:16)]),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Icon(icon,color:kavelyntGold,size:25),const SizedBox(height:12),KText(title,style:const TextStyle(color:Colors.white,fontWeight:FontWeight.w900,fontSize:14)),const SizedBox(height:4),KText(subtitle,style:const TextStyle(color:Color(0xFFB6A5C9),fontSize:11))])));
  Widget _orb(double size,Color color)=>IgnorePointer(child:Container(width:size,height:size,decoration:BoxDecoration(shape:BoxShape.circle,gradient:RadialGradient(colors:[color.withOpacity(.18),color.withOpacity(.04),Colors.transparent]))));
}

int _previousThreshold(int points) {
  if (points >= 5000) return 5000;
  if (points >= 3000) return 3000;
  if (points >= 1500) return 1500;
  if (points >= 750) return 750;
  if (points >= 350) return 350;
  if (points >= 150) return 150;
  if (points >= 50) return 50;
  return 0;
}


class _CoursesPage extends StatefulWidget {
  const _CoursesPage({
    required this.isFounder, required this.courses, required this.onAdd, required this.onExercise,
    required this.onImport, required this.onTakePhoto, required this.onWorksheet,
    required this.onSummary, required this.onFlashcards, required this.isPremium, required this.onSecretQuest,
    required this.onDeleteCourses, required this.onAddChapter, required this.onAddSubPoint, required this.onToggleChapterComplete, required this.onToggleSubPointComplete,
    required this.onNodeRevision, required this.onNodeExercise, required this.onNodeWorksheet, required this.onArchive,
  });
  final bool isFounder;
  final List<Course> courses;
  final VoidCallback onAdd;
  final void Function(Course) onExercise;
  final VoidCallback onImport;
  final VoidCallback onTakePhoto;
  final void Function(Course) onWorksheet;
  final void Function(Course) onSummary;
  final void Function(Course) onFlashcards;
  final bool isPremium;
  final void Function(Course) onSecretQuest;
  final void Function(List<Course>) onDeleteCourses;
  final void Function(Course) onAddChapter;
  final void Function(Course, StudyChapter) onAddSubPoint;
  final void Function(Course, StudyChapter) onToggleChapterComplete;
  final void Function(Course, StudyChapter, StudySubPoint) onToggleSubPointComplete;
  final void Function(Course, String, String) onNodeRevision;
  final void Function(Course, String, String) onNodeExercise;
  final void Function(Course, String, String) onNodeWorksheet;
  final VoidCallback onArchive;
  @override
  State<_CoursesPage> createState() => _CoursesPageState();
}

class _CoursesPageState extends State<_CoursesPage> {
  final Set<String> _selected = {};

  Future<void> _confirmDelete() async {
    final chosen = widget.courses.where((c) => _selected.contains(c.name)).toList();
    if (chosen.isEmpty) return;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const KText('Supprimer les matières ?'),
        content: KText('Supprimer ${chosen.length} matière(s) sélectionnée(s) ? Cette action ne peut pas être annulée.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const KText('Annuler')),
          FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const KText('Supprimer')),
        ],
      ),
    );
    if (confirmed == true) {
      widget.onDeleteCourses(chosen);
      setState(() => _selected.clear());
    }
  }

  @override
  Widget build(BuildContext context) => ListView(
    padding: const EdgeInsets.all(18),
    children: [
      _pageHeader('BIBLIOTHÈQUE', 'Tes espaces de connaissances'),
      if (widget.isPremium) const Padding(padding: EdgeInsets.only(top: 6), child: KText('MODE PREMIUM ACTIF • FONDATEUR', style: TextStyle(color: kavelyntGold, fontWeight: FontWeight.w900, fontSize: 11))),
      const SizedBox(height: 14),
      Row(children: [
        Expanded(child: FilledButton.icon(onPressed: widget.onAdd, icon: const Icon(Icons.add), label: const KText('Créer une matière'))),
        const SizedBox(width: 8),
        IconButton(
          tooltip: _uiText(_selected.isEmpty ? 'Tout sélectionner' : 'Supprimer les matières sélectionnées'),
          onPressed: _selected.isEmpty ? () => setState(() => _selected.addAll(widget.courses.map((c) => c.name))) : _confirmDelete,
          icon: Icon(_selected.isEmpty ? Icons.checklist : Icons.delete_outline, color: _selected.isEmpty ? systemBlue : Colors.redAccent),
        ),
        if (_selected.isNotEmpty) IconButton(tooltip: _uiText('Annuler la sélection'), onPressed: () => setState(() => _selected.clear()), icon: const Icon(Icons.close)),
      ]),
      if (_selected.isNotEmpty) Padding(padding: const EdgeInsets.only(top: 4), child: KText('${_selected.length} matière(s) sélectionnée(s)', style: const TextStyle(color: systemBlue))),
      const SizedBox(height: 12),
      OutlinedButton.icon(onPressed: widget.onImport, icon: const Icon(Icons.upload_file), label: const KText('Importer un cours (PDF, TXT, MD)')),
      const SizedBox(height: 8),
      OutlinedButton.icon(onPressed: widget.onTakePhoto, icon: const Icon(Icons.photo_camera_outlined), label: const KText('Photographier un cours et créer une matière')),
      const SizedBox(height: 8),
      OutlinedButton.icon(onPressed: widget.onArchive, icon: const Icon(Icons.inventory_2_outlined), label: const KText('Mes fiches et exercices enregistrés')),
      const SizedBox(height: 14),
      ...widget.courses.map((course) => Card(
        child: Padding(
          padding: const EdgeInsets.all(8),
          child: Column(children: [
            ListTile(
              leading: Checkbox(value: _selected.contains(course.name), onChanged: (value) => setState(() { if (value == true) { _selected.add(course.name); } else { _selected.remove(course.name); } })),
              title: Row(children: [
                _ProgressTreeIcon(icon: Icons.account_tree_rounded, progress: course.progress),
                const SizedBox(width: 10),
                Expanded(child: KText(course.name, style: const TextStyle(fontWeight: FontWeight.bold))),
              ]),
              subtitle: KText(course.detail),
            ),
            ExpansionTile(
              tilePadding: const EdgeInsets.symmetric(horizontal: 8),
              title: KText(widget.isFounder ? 'Chapitres : ${course.chapters.length}' : 'Chapitres (${course.chapters.length}/5)', style: const TextStyle(fontWeight: FontWeight.bold)),
              subtitle: const KText('Développe cette matière en chapitres et sous-points'),
              children: [
                if (widget.isFounder || course.chapters.length < 5)
                  ListTile(leading: const Icon(Icons.add_circle_outline, color: systemBlue),
                    title: const KText('Ajouter un chapitre'),
                    trailing: widget.isFounder ? const KText('Illimité') : KText('${5-course.chapters.length} restant(s)', style: const TextStyle(color: Colors.white60, fontSize: 11)),
                    onTap: () => widget.onAddChapter(course)),
                ...course.chapters.map((chapter) => ExpansionTile(
                  tilePadding: const EdgeInsets.only(left: 16, right: 8),
                  leading: _ProgressTreeIcon(icon: Icons.call_split_rounded, progress: chapter.progress),
                  title: KText(chapter.name),
                  subtitle: KText(widget.isFounder
                      ? 'Sous-points ${chapter.subPoints.length} • Fiches ${chapter.revisionSheetsCreated} • Exercices ${chapter.exerciseGenerations} • PDF ${chapter.pdfDownloads}'
                      : 'Sous-points ${chapter.subPoints.length}/7 • Fiches ${chapter.revisionSheetsCreated}/3 • Exercices ${chapter.exerciseGenerations}/3 • PDF ${chapter.pdfDownloads}/3'),
                  children: [
                    ListTile(
                      leading: Icon(chapter.completed ? Icons.check_circle : Icons.radio_button_unchecked, color: systemBlue),
                      title: KText(chapter.completed ? 'Marquer le chapitre comme non terminé' : 'Marquer le chapitre comme terminé'),
                      onTap: () => widget.onToggleChapterComplete(course, chapter),
                    ),
                    if (widget.isFounder || chapter.subPoints.length < 7)
                      ListTile(leading: const Icon(Icons.add, color: systemBlue),
                        title: const KText('Ajouter un sous-point'),
                        trailing: widget.isFounder ? const KText('Illimité') : KText('${7-chapter.subPoints.length} restant(s)', style: const TextStyle(color: Colors.white60, fontSize: 11)),
                        onTap: () => widget.onAddSubPoint(course, chapter)),
                    Wrap(spacing: 4, children: [
                      TextButton.icon(onPressed: () => widget.onNodeRevision(course, chapter.name, [chapter.content, ...chapter.subPoints.map((p) => '${p.name}\n${p.content}')].where((s) => s.trim().isNotEmpty).join('\n\n')), icon: const Icon(Icons.menu_book_outlined), label: const KText('Fiche du chapitre')),
                      TextButton.icon(onPressed: () => widget.onNodeExercise(course, chapter.name, [chapter.content, ...chapter.subPoints.map((p) => '${p.name}\n${p.content}')].where((s) => s.trim().isNotEmpty).join('\n\n')), icon: const Icon(Icons.quiz_outlined), label: const KText('Exercice du chapitre')),
                      TextButton.icon(onPressed: () => widget.onNodeWorksheet(course, chapter.name, [chapter.content, ...chapter.subPoints.map((p) => '${p.name}\n${p.content}')].where((s) => s.trim().isNotEmpty).join('\n\n')), icon: const Icon(Icons.picture_as_pdf_outlined), label: const KText('PDF du chapitre')),
                    ]),
                    ...chapter.subPoints.map((point) => Column(children: [
                      ListTile(
                        leading: _ProgressTreeIcon(icon: Icons.eco_outlined, progress: point.completed ? 1.0 : 0.0),
                        title: KText(point.name),
                        subtitle: KText(widget.isFounder ? 'Fiches ${point.revisionSheetsCreated} • Photos ${point.photoUrls.length}' : 'Fiches ${point.revisionSheetsCreated}/2 • Photos ${point.photoUrls.length}'),
                        trailing: Icon(point.completed ? Icons.check_circle : Icons.circle_outlined, color: point.completed ? Colors.green : Colors.white54),
                        onTap: () => widget.onToggleSubPointComplete(course, chapter, point),
                      ),
                      Wrap(spacing: 4, children: [
                        TextButton.icon(onPressed: () => widget.onNodeRevision(course, point.name, point.content), icon: const Icon(Icons.menu_book_outlined), label: const KText('Fiche')),
                        TextButton.icon(onPressed: () => widget.onNodeExercise(course, point.name, point.content), icon: const Icon(Icons.quiz_outlined), label: const KText('Exercice')),
                        TextButton.icon(onPressed: () => widget.onNodeWorksheet(course, point.name, point.content), icon: const Icon(Icons.picture_as_pdf_outlined), label: const KText('PDF')),
                      ]),
                    ])),
                  ],
                )),
              ],
            ),
            Wrap(spacing: 4, runSpacing: 4, children: [
              TextButton.icon(onPressed: () => widget.onSummary(course), icon: const Icon(Icons.summarize_outlined), label: const KText('Fiche')),
              TextButton.icon(onPressed: () => widget.onFlashcards(course), icon: const Icon(Icons.style_outlined), label: const KText('Flashcards')),
              TextButton.icon(onPressed: () => widget.onSecretQuest(course), icon: const Icon(Icons.visibility_off_outlined), label: const KText('Quête secrète')),
              FilledButton.tonalIcon(onPressed: () => widget.onExercise(course), icon: const Icon(Icons.play_arrow), label: const KText('Exercices')),
            ]),
            Align(alignment: Alignment.centerRight, child: TextButton.icon(onPressed: () => widget.onWorksheet(course), icon: const Icon(Icons.picture_as_pdf_outlined), label: const KText('Créer une feuille PDF à imprimer'))),
          ]),
        ),
      )),
      const SizedBox(height: 12),
      const KText('Astuce : crée une matière pour organiser tes révisions par cours.', style: TextStyle(color: Colors.white60)),
    ],
  );
}


class StudyArtifactArchivePage extends StatefulWidget {
  const StudyArtifactArchivePage({super.key});
  @override
  State<StudyArtifactArchivePage> createState() => _StudyArtifactArchivePageState();
}

class _StudyArtifactArchivePageState extends State<StudyArtifactArchivePage> {
  List<Map<String, dynamic>> _localArtifacts = [];
  List<Map<String, dynamic>> _visibleDocs = [];
  final Set<String> _selected = {};
  bool _selectionMode = false;

  @override
  void initState() { super.initState(); _loadLocalArtifacts(); }

  Future<void> _loadLocalArtifacts() async {
    final prefs = await SharedPreferences.getInstance();
    try {
      final raw = prefs.getString('studyArtifacts');
      final decoded = raw == null ? <dynamic>[] : jsonDecode(raw) as List<dynamic>;
      if (mounted) setState(() => _localArtifacts = decoded.whereType<Map>().map((item) => Map<String, dynamic>.from(item)).toList());
    } catch (error) { debugPrint('Kavelynt local archive load failed: $error'); }
  }

  Future<void> _deleteOne(Map<String, dynamic> document) async {
    final key = document['_key']?.toString();
    if (key == null || key.isEmpty) return;
    setState(() {
      _selectionMode = true;
      _selected
        ..clear()
        ..add(key);
    });
    await _deleteSelected();
  }

  Future<void> _deleteSelected() async {
    final chosen = _visibleDocs.where((d) => _selected.contains(d['_key']?.toString())).toList();
    if (chosen.isEmpty) return;
    final confirmed = await showDialog<bool>(context: context, builder: (ctx) => AlertDialog(
      title: const KText('Supprimer les documents ?'),
      content: KText('Supprimer ${chosen.length} document(s) sélectionné(s) ?'),
      actions: [
        TextButton(onPressed: () => Navigator.pop(ctx, false), child: const KText('Annuler')),
        FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const KText('Supprimer')),
      ],
    ));
    if (confirmed != true) return;
    final user = FirebaseAuth.instance.currentUser;
    final cloudIds = chosen.where((d) => d['_cloudId'] != null).map((d) => d['_cloudId'].toString()).toSet();
    final localKeys = chosen.where((d) => d['_localKey'] != null).map((d) => d['_localKey'].toString()).toSet();
    if (user != null) {
      final collection = FirebaseFirestore.instance.collection('users').doc(user.uid).collection('studyArtifacts');
      for (final id in cloudIds) { try { await collection.doc(id).delete(); } catch (e) { debugPrint('Artifact cloud delete failed: $e'); } }
    }
    final updated = _localArtifacts.where((item) {
      final id = item['id']?.toString();
      final fallback = 'local:${item['type']}:${item['course']}:${item['createdAt']}:${item['content']}';
      return !(id != null && localKeys.contains(id)) && !localKeys.contains(fallback);
    }).toList();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('studyArtifacts', jsonEncode(updated));
    if (mounted) setState(() { _localArtifacts = updated; _selected.clear(); _selectionMode = false; });
  }

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    final stream = user == null ? null : FirebaseFirestore.instance.collection('users').doc(user.uid).collection('studyArtifacts').orderBy('createdAt', descending: true).snapshots();
    return Scaffold(
      appBar: AppBar(
        title: const KText('MES DOCUMENTS ENREGISTRÉS'),
        actions: [
          IconButton(tooltip: _uiText(_selectionMode ? 'Annuler la sélection' : 'Sélectionner plusieurs documents'), onPressed: () => setState(() { _selectionMode = !_selectionMode; _selected.clear(); }), icon: Icon(_selectionMode ? Icons.close : Icons.checklist)),
          if (_selectionMode) IconButton(tooltip: _uiText('Supprimer la sélection'), onPressed: _selected.isEmpty ? null : _deleteSelected, icon: const Icon(Icons.delete_outline, color: Colors.redAccent)),
        ],
      ),
      body: user == null ? _buildLocalArtifactList() : StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        stream: stream,
        builder: (context, snapshot) {
          final cloud = snapshot.hasData ? snapshot.data!.docs.map((doc) => <String,dynamic>{...doc.data(), '_cloudId':doc.id}).toList() : <Map<String,dynamic>>[];
          final combined = _buildCombined(cloud);
          _visibleDocs = combined;
          if (snapshot.hasError && combined.isEmpty) return const Center(child: KText('Impossible de charger les documents. Réessaie plus tard.'));
          if (!snapshot.hasData && _localArtifacts.isEmpty) return const Center(child: CircularProgressIndicator());
          return _buildArtifactList(combined);
        },
      ),
    );
  }

  Widget _buildLocalArtifactList() {
    final combined = _buildCombined(const []);
    _visibleDocs = combined;
    return _buildArtifactList(combined);
  }

  List<Map<String,dynamic>> _buildCombined(List<Map<String,dynamic>> cloud) {
    final combined = <Map<String,dynamic>>[...cloud];
    for (final local in _localArtifacts) {
      final id = local['id']?.toString();
      final localKey = id ?? 'local:${local['type']}:${local['course']}:${local['createdAt']}:${local['content']}';
      final duplicateIndex = combined.indexWhere((c) => c['type']==local['type'] && c['course']==local['course'] && c['content']==local['content']);
      if (duplicateIndex >= 0) {
        combined[duplicateIndex]['_localKey'] = localKey;
      } else {
        combined.add({...local, '_localKey':localKey, '_key':'local:$localKey'});
      }
    }
    for (var i=0;i<combined.length;i++) {
      combined[i]['_key'] ??= 'cloud:${combined[i]['_cloudId'] ?? combined[i]['id'] ?? i}';
    }
    return combined;
  }

  Widget _buildArtifactList(List<Map<String, dynamic>> docs) {
    if (docs.isEmpty) return const Center(child: KText('Aucune fiche ou aucun exercice enregistré pour le moment.'));
    return ListView.builder(
      padding: const EdgeInsets.all(16), itemCount: docs.length,
      itemBuilder: (context,index) {
        final data=docs[index];
        final revision=data['type']=='revision';
        final title='${revision ? 'Fiche de révision' : 'Exercice'} • ${data['course'] ?? 'Cours'}';
        final createdAt=data['createdAt'];
        final dateLabel=createdAt is Timestamp ? createdAt.toDate().toLocal().toString().substring(0,16) : createdAt is String ? (DateTime.tryParse(createdAt)?.toLocal().toString().substring(0,16) ?? 'Enregistré') : 'Enregistré';
        return Card(child: ListTile(
          leading: _selectionMode ? Checkbox(value:_selected.contains(data['_key']),onChanged:(v)=>setState(()=>v==true?_selected.add(data['_key'].toString()):_selected.remove(data['_key'].toString()))) : Icon(revision?Icons.summarize_outlined:Icons.assignment_outlined,color:systemBlue),
          title:KText(title),subtitle:KText(dateLabel),trailing:_selectionMode?null:IconButton(tooltip: _uiText('Supprimer ce document'),onPressed:()=>_deleteOne(data),icon:const Icon(Icons.delete_outline,color:Colors.redAccent)),
          onTap: _selectionMode ? ()=>setState(()=>_selected.contains(data['_key'])?_selected.remove(data['_key']):_selected.add(data['_key'].toString())) : ()=>showDialog(context:context,builder:(dialogContext)=>AlertDialog(
            title:KText(title),content:SizedBox(width:double.maxFinite,child:SingleChildScrollView(child:SelectableText(data['content']?.toString()??'Contenu indisponible.'))),
            actions:[TextButton(onPressed:()=>Navigator.pop(dialogContext),child:const KText('Fermer'))],
          )),
        ));
      },
    );
  }
}

class ExercisePage extends StatefulWidget {
  const ExercisePage({
    super.key,
    required this.course,
    required this.language,
    required this.onAward,
    required this.alreadySubmitted,
    required this.onSubmitted,
  });

  final Course course;
  final String language;
  final void Function(int, String) onAward;
  final bool alreadySubmitted;
  final VoidCallback onSubmitted;

  @override
  State<ExercisePage> createState() => _ExercisePageState();
}

class _ExercisePageState extends State<ExercisePage> {
  String _difficulty = 'Facile';
  // Une ancienne réussite ne doit pas empêcher de générer un nouvel exercice.
  // Les PR restent protégés contre les doublons dans le parent.
  bool _submitted = false;
  bool _rewardClaimed = false;
  final TextEditingController _answer = TextEditingController();
  String _feedback = '';
  String? _generatedQuestion;
  bool _aiBusy = false;

  @override
  void initState() {
    super.initState();    _rewardClaimed = widget.alreadySubmitted;
    if (widget.course.content.trim().length >= 20) _generateAiExercise();
  }

  Future<String> _callStudyAi(String task, {String answer = ''}) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) throw Exception('Connexion Firebase requise.');
    final token = await user.getIdToken(true);
    final response = await http.post(
      Uri.parse('https://studymind-assistant-2026.kayumbagradel05.workers.dev/api/generate'),
      headers: {'Content-Type': 'application/json', 'Authorization': 'Bearer $token'},
      body: jsonEncode({'task': task, 'course': widget.course.name, 'text': widget.course.content, 'answer': answer, 'difficulty': _difficulty, 'language': widget.language}),
    ).timeout(const Duration(seconds: 100));
    Map<String, dynamic> data;
    try {
      final decoded = jsonDecode(response.body);
      data = decoded is Map<String, dynamic> ? decoded : <String, dynamic>{};
    } catch (_) {
      throw Exception('Réponse IA illisible (HTTP ${response.statusCode}).');
    }
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw Exception(data['error']?.toString() ?? 'Service IA indisponible (HTTP ${response.statusCode}).');
    }
    final content = data['content']?.toString() ?? '';
    if (content.trim().isEmpty) throw Exception('Le service IA n’a renvoyé aucun exercice.');
    return content;
  }

  Future<void> _saveGeneratedExercise(String content) async {
    final prefs = await SharedPreferences.getInstance();
    List<dynamic> saved = [];
    try {
      final raw = prefs.getString('studyArtifacts');
      if (raw != null) saved = jsonDecode(raw) as List<dynamic>;
    } catch (_) {}
    final artifactId = 'artifact-${DateTime.now().microsecondsSinceEpoch}';
    saved.insert(0, {
      'id': artifactId,
      'type': 'exercise', 'course': widget.course.name, 'content': content,
      'difficulty': _difficulty, 'createdAt': DateTime.now().toIso8601String(),
    });
    if (FirebaseAuth.instance.currentUser?.uid != _kavelyntFounderUid && saved.length > 100) saved = saved.take(100).toList();
    await prefs.setString('studyArtifacts', jsonEncode(saved));

    final user = FirebaseAuth.instance.currentUser;
    if (user != null) {
      try {
        await FirebaseFirestore.instance.collection('users').doc(user.uid).collection('studyArtifacts').doc(artifactId).set({
          'id': artifactId, 'type': 'exercise', 'course': widget.course.name, 'content': content, 'difficulty': _difficulty, 'createdAt': FieldValue.serverTimestamp(),
        });
      } catch (error) {
        debugPrint('Kavelynt exercise cloud archive failed; local copy kept: $error');
      }
    }
  }
  Future<void> _generateAiExercise() async {
    if (_aiBusy) return;
    if (widget.course.content.trim().length < 20) {
      setState(() => _feedback = 'Ajoute le contenu du cours pour générer un exercice personnalisé.');
      return;
    }
    setState(() {
      _aiBusy = true;
      _feedback = 'KING prépare un nouvel exercice…';
      _generatedQuestion = null;
      _answer.clear();
      _submitted = false;
    });
    try {
      final generated = await _callStudyAi('exercise');
      // Ne pas perdre l'exercice généré si l'archivage Firestore échoue.
      try { await _saveGeneratedExercise(generated); }
      catch (saveError) { debugPrint('Kavelynt exercice non archivé : $saveError'); }
      final marker = RegExp(r'^\s*(?:#+\s*)?CORRECTION(?:\s+DÉTAILLÉE)?\s*:?', multiLine: true, caseSensitive: false).firstMatch(generated);
      final question = marker == null ? generated : generated.substring(0, marker.start).trim();
      if (mounted && question.isNotEmpty) setState(() { _generatedQuestion = question; });
    } catch (error) {
      if (mounted) setState(() => _feedback = 'Exercice IA indisponible : $error');
    } finally { if (mounted) setState(() => _aiBusy = false); }
  }

  int get _reward =>
      _difficulty == 'Facile' ? 1 : _difficulty == 'Moyen' ? 2 : 5;

  String get _question {
    final name = widget.course.name.toLowerCase();
    if (name.contains('comptabil')) {
      return 'Une entreprise achète des marchandises pour 100 000 FC à crédit. Quels éléments faut-il débiter et créditer dans l’écriture ?';
    }
    if (name.contains('math')) {
      final lesson = widget.course.content.toLowerCase();
      if ((lesson.contains('addition') || lesson.contains('somme')) &&
          (lesson.contains('nombre rond') || lesson.contains('nombres ronds') || lesson.contains('centaine') || lesson.contains('dizaine'))) {
        return 'Calcule 300 + 400, puis explique comment tu as additionné ces nombres ronds.';
      }
      return 'À partir de la leçon fournie, résous un calcul portant uniquement sur la notion étudiée et explique brièvement ta méthode.';
    }
    if (name.contains('histoire')) {
      return 'Cite une cause majeure de la Première Guerre mondiale et explique brièvement son rôle.';
    }
    return 'Présente une notion importante de cette matière, donne sa définition et ajoute un exemple concret.';
  }

  bool _isCorrect(String rawAnswer) {
    final answer = _normalize(rawAnswer);
    final name = widget.course.name.toLowerCase();

    if (name.contains('comptabil')) {
      final hasDebit = answer.contains('debit');
      final hasCredit = answer.contains('credit');
      final hasSupplier = answer.contains('fournisseur');
      final hasPurchase =
          answer.contains('achat') || answer.contains('marchandise');
      return hasDebit && hasCredit && hasSupplier && hasPurchase;
    }

    if (name.contains('math')) {
      final lesson = widget.course.content.toLowerCase();
      if ((lesson.contains('addition') || lesson.contains('somme')) &&
          (lesson.contains('nombre rond') || lesson.contains('nombres ronds') || lesson.contains('centaine') || lesson.contains('dizaine'))) {
        return answer.contains('700') || answer.contains('sept cents') || answer.contains('sept cent');
      }
      return answer.isNotEmpty;
    }

    if (name.contains('histoire')) {
      return answer.contains('assassinat') ||
          answer.contains('nationalisme') ||
          answer.contains('alliance') ||
          answer.contains('imperialisme') ||
          answer.contains('rivalite');
    }

    return answer.length >= 80 && answer.contains('exemple');
  }

  String _normalize(String value) {
    return value
        .toLowerCase()
        .replaceAll('é', 'e')
        .replaceAll('è', 'e')
        .replaceAll('ê', 'e')
        .replaceAll('ë', 'e')
        .replaceAll('à', 'a')
        .replaceAll('â', 'a')
        .replaceAll('î', 'i')
        .replaceAll('ï', 'i')
        .replaceAll('ô', 'o')
        .replaceAll('ù', 'u')
        .replaceAll('û', 'u')
        .replaceAll('ç', 'c')
        .trim();
  }

  @override
  void dispose() {
    _answer.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const KText('ENTRAÎNEMENT')),
        body: ListView(
          padding: const EdgeInsets.all(18),
          children: [
            KText(
              widget.course.name,
              style: const TextStyle(
                color: systemBlue,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            _panel(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const KText(
                    'CHOISIS TA DIFFICULTÉ',
                    style: TextStyle(
                      color: systemBlue,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 1,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    children: ['Facile', 'Moyen', 'Difficile']
                        .map(
                          (difficulty) => ChoiceChip(
                            label: KText(difficulty),
                            selected: _difficulty == difficulty,
                            onSelected: _submitted
                                ? null
                                : (_) => setState(() {
                                      _difficulty = difficulty;
                                      _feedback = '';
                                    }),
                          ),
                        )
                        .toList(),
                  ),
                  const SizedBox(height: 10),
                  KText(
                    'Récompense : +$_reward PR',
                    style: const TextStyle(
                      color: systemBlue,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            _panel(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const KText(
                    'EXERCICE',
                    style: TextStyle(
                      color: systemBlue,
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 10),
                  KText(
                    _generatedQuestion ?? _question,
                    style: const TextStyle(fontSize: 16, height: 1.4),
                  ),
                  const SizedBox(height: 14),
                  if (_aiBusy) const LinearProgressIndicator(),
                  if (widget.course.content.trim().length >= 20)
                    Align(alignment: Alignment.centerRight, child: TextButton.icon(
                      onPressed: _aiBusy ? null : () {
                        setState(() {
                          _submitted = false;
                          _answer.clear();
                          _feedback = '';
                          _generatedQuestion = null;
                        });
                        _generateAiExercise();
                      },
                      icon: const Icon(Icons.auto_awesome),
                      label: const KText('Générer un nouvel exercice'),
                    )),
                  TextField(
                    controller: _answer,
                    enabled: !_submitted,
                    maxLines: 5,
                    decoration: InputDecoration(
                      border: OutlineInputBorder(),
                      hintText: _uiText('Écris ta réponse ici…'),
                    ),
                    onChanged: (_) => setState(() => _feedback = ''),
                  ),
                ],
              ),
            ),
            if (_feedback.isNotEmpty) ...[
              const SizedBox(height: 12),
              _panel(
                child: KText(
                  _feedback,
                  style: TextStyle(
                    color: _feedback.startsWith('Bonne')
                        ? systemBlue
                        : Colors.orangeAccent,
                  ),
                ),
              ),
            ],
            const SizedBox(height: 14),
            FilledButton.icon(
              onPressed: _submitted || _aiBusy || _answer.text.trim().isEmpty
                  ? null
                  : _submitAnswer,
              icon: const Icon(Icons.check_circle_outline),
              label: KText(
                _submitted ? 'Exercice déjà soumis' : 'Vérifier ma réponse',
              ),
            ),
            if (_submitted)
              Padding(
                padding: const EdgeInsets.only(top: 12),
                child: _panel(
                  child: const KText(
                    'Réponse validée et enregistrée. Tu ne peux recevoir les PR de cet exercice qu’une seule fois.',
                    style: TextStyle(color: systemBlue),
                  ),
                ),
              ),
            const SizedBox(height: 10),
            KText(
              widget.course.content.trim().length >= 20 ? 'Exercice et correction générés à partir de ton cours par l’IA.' : 'Importe le cours dans cette matière pour générer des exercices personnalisés par l’IA.',
              style: TextStyle(color: Colors.white54, fontSize: 12),
            ),
          ],
        ),
      );

  Future<void> _submitAnswer() async {
    if (_aiBusy || _answer.text.trim().isEmpty) return;
    if (widget.course.content.trim().length >= 20) {
      setState(() { _aiBusy = true; _feedback = 'KING corrige ta réponse…'; });
      try {
        final correction = await _callStudyAi('correction', answer: 'Consigne : ${_generatedQuestion ?? _question}\nRéponse : ${_answer.text}');
        final correct = _hasPositiveAiVerdict(correction);
        if (!mounted) return;
        setState(() { _feedback = correction; _submitted = correct; });
        if (correct) {
          widget.onSubmitted();
          if (!_rewardClaimed) {
            _rewardClaimed = true;
            widget.onAward(_reward, 'Exercice réussi');
          }
        }
      } catch (error) {
        if (mounted) setState(() => _feedback = 'Correction IA indisponible : $error. Réessaie.');
      } finally { if (mounted) setState(() => _aiBusy = false); }
      return;
    }
    if (!_isCorrect(_answer.text)) {
      setState(() { _feedback = 'Réponse non validée. Relis la consigne et essaie encore.'; });
      return;
    }
    setState(() { _submitted = true; _feedback = 'Bonne réponse ! Ton exercice est validé.'; });
    widget.onSubmitted();
    if (!_rewardClaimed) {
      _rewardClaimed = true;
      widget.onAward(_reward, 'Exercice réussi');
    }
  }
}


class WorksheetSubmissionPage extends StatefulWidget {
  const WorksheetSubmissionPage({super.key, required this.course, required this.answerKey, required this.language});
  final Course course;
  final String answerKey;
  final String language;

  @override
  State<WorksheetSubmissionPage> createState() => _WorksheetSubmissionPageState();
}

class _WorksheetSubmissionPageState extends State<WorksheetSubmissionPage> {
  final List<XFile> _photos = [];
  XFile? _video;
  bool _busy = false;
  String _feedback = '';

  Future<void> _pickPhotos() async {
    try {
      final source = await showModalBottomSheet<ImageSource>(
        context: context,
        builder: (ctx) => SafeArea(child: Column(mainAxisSize: MainAxisSize.min, children: [
          ListTile(leading: const Icon(Icons.photo_library_outlined), title: const KText('Choisir dans la galerie'), onTap: () => Navigator.pop(ctx, ImageSource.gallery)),
          ListTile(leading: const Icon(Icons.camera_alt_outlined), title: const KText('Photographier une page'), onTap: () => Navigator.pop(ctx, ImageSource.camera)),
        ])),
      );
      if (source == null) return;
      final picker = ImagePicker();
      List<XFile> selected;
      if (source == ImageSource.gallery) {
        selected = await picker.pickMultiImage(imageQuality: 72, maxWidth: 1800);
      } else {
        final photo = await picker.pickImage(source: ImageSource.camera, imageQuality: 72, maxWidth: 1800);
        selected = photo == null ? <XFile>[] : <XFile>[photo];
      }
      if (!mounted || selected.isEmpty) return;
      if (selected.length + _photos.length > 8) {
        setState(() => _feedback = 'Tu peux envoyer jusqu’à 8 photos par correction.');
        return;
      }
      setState(() {
        _video = null;
        _photos.addAll(selected);
        _feedback = '';
      });
    } catch (error) {
      if (mounted) setState(() => _feedback = 'Sélection impossible : $error');
    }
  }

  Future<void> _pickVideo() async {
    try {
      final source = await showModalBottomSheet<ImageSource>(
        context: context,
        builder: (ctx) => SafeArea(child: Column(mainAxisSize: MainAxisSize.min, children: [
          ListTile(leading: const Icon(Icons.video_library_outlined), title: const KText('Choisir une vidéo'), onTap: () => Navigator.pop(ctx, ImageSource.gallery)),
          ListTile(leading: const Icon(Icons.videocam_outlined), title: const KText('Filmer mes réponses'), onTap: () => Navigator.pop(ctx, ImageSource.camera)),
        ])),
      );
      if (source == null) return;
      final selected = await ImagePicker().pickVideo(
        source: source,
        maxDuration: const Duration(seconds: 90),
        preferredCameraDevice: CameraDevice.rear,
      );
      if (selected == null || !mounted) return;
      setState(() {
        _photos.clear();
        _video = selected;
        _feedback = '';
      });
    } catch (error) {
      if (mounted) setState(() => _feedback = 'Sélection vidéo impossible : $error');
    }
  }

  Future<void> _submit() async {
    if (_busy || (_photos.isEmpty && _video == null)) return;
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      setState(() => _feedback = 'Connecte-toi pour envoyer tes réponses.');
      return;
    }
    setState(() { _busy = true; _feedback = 'KING lit tes pages et corrige tes réponses…'; });
    try {
      final token = await user.getIdToken(true);
      final images = <Map<String, String>>[];
      var totalBytes = 0;
      for (var i = 0; i < _photos.length; i++) {
        final file = _photos[i];
        final bytes = await file.readAsBytes();
        totalBytes += bytes.length;
        if (bytes.isEmpty || bytes.length > 5 * 1024 * 1024 || totalBytes > 12 * 1024 * 1024) {
          throw Exception('Les photos dépassent la limite de taille. Envoie moins de pages ou réduis leur résolution.');
        }
        images.add({'mimeType': file.mimeType ?? 'image/jpeg', 'data': base64Encode(bytes)});
      }
      String? videoBase64;
      String? videoMimeType;
      if (_video != null) {
        final videoBytes = await _video!.readAsBytes();
        if (videoBytes.isEmpty || videoBytes.length > 12 * 1024 * 1024) {
          throw Exception('La vidéo doit faire au maximum 12 Mo. Essaie une vidéo plus courte.');
        }
        videoBase64 = base64Encode(videoBytes);
        final videoName = _video!.name.toLowerCase();
        videoMimeType = videoName.endsWith('.mov') ? 'video/quicktime' : 'video/mp4';
      }
      final response = await http.post(
        Uri.parse('https://studymind-assistant-2026.kayumbagradel05.workers.dev/api/generate'),
        headers: {'Content-Type': 'application/json', 'Authorization': 'Bearer $token'},
        body: jsonEncode({
          'task': 'correction',
          'course': widget.course.name,
          'text': widget.course.content,
          'language': widget.language,
          'answer': 'CORRIGÉ DE RÉFÉRENCE PRIVÉ :\n${widget.answerKey}\n\nL’élève a répondu sur les images ou la vidéo jointe. Corrige chaque question en comparant aux réponses attendues. Signale toute partie illisible.',
          'images': images,
          if (videoBase64 != null) 'videoBase64': videoBase64,
          if (videoMimeType != null) 'videoMimeType': videoMimeType,
        }),
      ).timeout(const Duration(seconds: 180));
      Map<String, dynamic> data;
      try {
        final decoded = jsonDecode(response.body);
        data = decoded is Map<String, dynamic> ? decoded : <String, dynamic>{};
      } catch (_) {
        throw Exception('Réponse IA illisible (HTTP ${response.statusCode}).');
      }
      if (response.statusCode < 200 || response.statusCode >= 300) {
        throw Exception(data['error']?.toString() ?? 'Correction impossible (HTTP ${response.statusCode}).');
      }
      final result = data['content']?.toString().trim() ?? '';
      if (result.isEmpty) throw Exception('Aucune correction n’a été renvoyée.');
      if (mounted) setState(() => _feedback = result);
    } catch (error) {
      if (mounted) setState(() => _feedback = 'Correction non terminée : ${error.toString().replaceFirst('Exception: ', '')}');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const KText('CORRIGER MA FEUILLE')),
    body: ListView(padding: const EdgeInsets.all(18), children: [
      KText(widget.course.name, style: const TextStyle(color: systemBlue, fontWeight: FontWeight.bold)),
      const SizedBox(height: 10),
      const KText('Photographie les pages de ton questionnaire après avoir répondu. Place chaque page bien à plat, avec une bonne lumière et toutes les réponses visibles.'),
      const SizedBox(height: 14),
      OutlinedButton.icon(onPressed: _busy ? null : _pickPhotos, icon: const Icon(Icons.add_a_photo_outlined), label: const KText('Ajouter les photos de mes réponses')),
      const SizedBox(height: 8),
      OutlinedButton.icon(onPressed: _busy ? null : _pickVideo, icon: const Icon(Icons.video_library_outlined), label: const KText('Envoyer une vidéo de mes réponses')),
      const SizedBox(height: 8),
      if (_video != null) ListTile(
        leading: const Icon(Icons.video_file_outlined, color: systemBlue),
        title: Text(_video!.name),
        subtitle: const KText('Vidéo sélectionnée • maximum 90 secondes et 12 Mo'),
        trailing: IconButton(icon: const Icon(Icons.close), onPressed: _busy ? null : () => setState(() => _video = null)),
      ),
      if (_photos.isNotEmpty) ...[
        KText('${_photos.length} page(s) sélectionnée(s)'),
        ..._photos.asMap().entries.map((entry) => ListTile(
          leading: const Icon(Icons.image_outlined),
          title: Text(entry.value.name),
          trailing: IconButton(
            icon: const Icon(Icons.close),
            onPressed: _busy ? null : () => setState(() => _photos.removeAt(entry.key)),
          ),
        )),
        FilledButton.icon(onPressed: _busy ? null : _submit, icon: const Icon(Icons.auto_awesome), label: const KText('Envoyer à KING pour correction')),
      ],
      if (_busy) const Padding(padding: EdgeInsets.only(top: 12), child: LinearProgressIndicator()),
      if (_feedback.isNotEmpty) ...[
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(color: panelBlue, borderRadius: BorderRadius.circular(14), border: Border.all(color: systemBlue.withOpacity(.5))),
          child: SelectableText(_feedback, style: const TextStyle(height: 1.45)),
        ),
      ],
    ]),
  );
}

class _QuestsPage extends StatelessWidget {
  const _QuestsPage({
    required this.dailyDone, required this.quests, required this.completedQuestIds,
    required this.loading, required this.generationsUsed, required this.isFounder, required this.onRefresh,
    required this.onVerifyQuest,
  });
  final bool dailyDone, loading;
  final List<Map<String,String>> quests;
  final Set<String> completedQuestIds;
  final int generationsUsed;
  final bool isFounder;
  final VoidCallback onRefresh;
  final Future<void> Function(Map<String,String>) onVerifyQuest;

  @override
  Widget build(BuildContext context) => ListView(
    padding: const EdgeInsets.all(18),
    children: [
      _pageHeader('JOURNAL DES QUÊTES', 'Missions adaptées à tes cours • renouvellement tous les 14 jours'),
      const SizedBox(height:14),
      _questCard('MISSION QUOTIDIENNE','Échauffement intellectuel',dailyDone?'Mission accomplie.':'Termine correctement un exercice.',dailyDone?'TERMINÉE':'+1 PR',Icons.task_alt,(){if(!dailyDone)ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:KText('Réussis un exercice pour terminer cette mission.')));}),
      const SizedBox(height:18),
      Row(children:[
        const Expanded(child:KText('QUÊTES PERSONNALISÉES PAR IA',style:TextStyle(color:systemBlue,fontWeight:FontWeight.bold))),
        IconButton(onPressed:loading||(!isFounder&&generationsUsed>=3)?null:onRefresh,icon:const Icon(Icons.refresh)),
      ]),
      KText(isFounder ? 'Générations : illimitées' : 'Générations cette semaine : $generationsUsed / 3',style:const TextStyle(color:Colors.white60,fontSize:12)),
      if(loading)const LinearProgressIndicator(),
      if(quests.isEmpty&&!loading)const KText('Ajoute le contenu de tes cours pour générer des quêtes personnalisées.'),
      ...quests.map((q){
        final id=q['id']??'';
        final done=completedQuestIds.contains(id);
        return Card(child:ListTile(
          leading:Icon((q['type']??'').toLowerCase().contains('second')?Icons.bolt:Icons.flag,color:systemBlue),
          title:KText(q['title']??'Mission'),
          subtitle:Column(crossAxisAlignment:CrossAxisAlignment.start,mainAxisSize:MainAxisSize.min,children:[KText(q['type']??'Quête'),KText(q['course']??''),KText(q['description']??'')]),
          isThreeLine:true,
          trailing:done?const Icon(Icons.check_circle,color:Colors.green):TextButton(onPressed:()=>onVerifyQuest(q),child:const KText('Vérifier')),
        ));
      }),
      const SizedBox(height:12),
      _panel(child:KText(isFounder ? 'Mode fondateur : générations de quêtes sans plafond. Chaque quête doit être réellement accomplie puis expliquée et chaque récompense est attribuée une seule fois.' : 'Chaque quête doit être réellement accomplie puis expliquée. KING vérifie ta réponse avant d’attribuer les PR. Tu peux générer au maximum 3 séries de quêtes IA par semaine. Les récompenses ne sont attribuées qu’une seule fois.',style:const TextStyle(color:Colors.white70,height:1.4))),
    ],
  );
}

class CourseSecretQuestPage extends StatefulWidget {
  const CourseSecretQuestPage({super.key,required this.course,required this.alreadyCompleted,required this.onCompleted});
  final Course course;
  final bool alreadyCompleted;
  final VoidCallback onCompleted;
  @override
  State<CourseSecretQuestPage> createState()=>_CourseSecretQuestPageState();
}

class _CourseSecretQuestPageState extends State<CourseSecretQuestPage> {
  static const String _workerUrl='https://studymind-assistant-2026.kayumbagradel05.workers.dev/api/generate';
  final TextEditingController _answer=TextEditingController();
  Map<String,dynamic>? _quest;
  bool _busy=false;
  bool _done=false;
  String _feedback='';

  @override
  void initState(){super.initState();_done=widget.alreadyCompleted;if(!_done)_generate();}

  Future<String> _callAi(String task,{String answer=''}) async {
    final user=FirebaseAuth.instance.currentUser;
    if(user==null)throw Exception('Connexion Firebase requise.');
    final token=await user.getIdToken(true);
    final response=await http.post(Uri.parse(_workerUrl),headers:{'Content-Type':'application/json','Authorization':'Bearer $token'},body:jsonEncode({'task':task,'course':widget.course.name,'text':widget.course.content,'answer':answer})).timeout(const Duration(seconds:90));
    Map<String,dynamic> data;
    try{final decoded=jsonDecode(response.body);data=decoded is Map<String,dynamic>?decoded:<String,dynamic>{};}catch(_){throw Exception('Réponse IA illisible.');}
    if(response.statusCode<200||response.statusCode>=300)throw Exception(data['error']?.toString()??'Service IA indisponible.');
    return data['content']?.toString()??'';
  }

  Future<void> _generate() async {
    if(widget.course.content.trim().length<20){setState(()=>_feedback='Ajoute le contenu du cours pour créer une quête secrète liée à cette leçon.');return;}
    setState(()=>_busy=true);
    try{
      final raw=await _callAi('secret_quest');
      final cleaned=raw.replaceFirst(RegExp(r'^\s*\x60\x60\x60(?:json)?\s*'),'').replaceFirst(RegExp(r'\s*\x60\x60\x60\s*$'),'').trim();
      final decoded=jsonDecode(cleaned);
      if(decoded is! Map)throw Exception('Format de quête invalide.');
      if(mounted)setState(()=>_quest=Map<String,dynamic>.from(decoded));
    }catch(error){if(mounted)setState(()=>_feedback='Création impossible : $error');}
    finally{if(mounted)setState(()=>_busy=false);}
  }

  Future<void> _verify() async {
    if(_busy||_answer.text.trim().length<12||_quest==null)return;
    setState(()=>_busy=true);
    try{
      final verdict=await _callAi('quest_validation',answer:'TITRE : ${_quest!['title']}\nOBJECTIF : ${_quest!['description']}\nQUESTION : ${_quest!['question']}\nRÉPONSE DE L’ÉLÈVE : ${_answer.text.trim()}');
      final valid=_hasPositiveAiVerdict(verdict);
      if(!mounted)return;
      setState(()=>_feedback=verdict);
      if(valid&&!_done){setState(()=>_done=true);widget.onCompleted();}
    }catch(error){if(mounted)setState(()=>_feedback='Vérification impossible : $error');}
    finally{if(mounted)setState(()=>_busy=false);}
  }

  @override
  void dispose(){_answer.dispose();super.dispose();}

  @override
  Widget build(BuildContext context)=>Scaffold(
    appBar:AppBar(title:KText('QUÊTE SECRÈTE • ${widget.course.name}')),
    body:ListView(padding:const EdgeInsets.all(18),children:[
      _panel(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
        const KText('DÉFI PERSONNALISÉ',style:TextStyle(color:systemBlue,fontWeight:FontWeight.bold,letterSpacing:1)),
        const SizedBox(height:10),
        if(_busy&&_quest==null)const LinearProgressIndicator(),
        if(_done)const KText('Cette quête secrète est déjà accomplie. Les PR ont été attribués une seule fois.',style:TextStyle(color:systemBlue)),
        if(_quest!=null)...[
          KText(_quest!['title']?.toString()??'Défi secret',style:const TextStyle(fontSize:18,fontWeight:FontWeight.bold)),
          const SizedBox(height:8),
          KText(_quest!['description']?.toString()??''),
          const SizedBox(height:14),
          KText(_quest!['question']?.toString()??'',style:const TextStyle(height:1.4)),
          const SizedBox(height:12),
          TextField(controller:_answer,enabled:!_done&&!_busy,maxLines:5,decoration:InputDecoration(border:OutlineInputBorder(),hintText: _uiText('Rédige ta réponse…'))),
          const SizedBox(height:12),
          FilledButton.icon(onPressed:_done||_busy?null:_verify,icon:const Icon(Icons.verified_outlined),label:const KText('Vérifier ma réponse')),
        ],
        if(_feedback.isNotEmpty)Padding(padding:const EdgeInsets.only(top:12),child:KText(_feedback,style:TextStyle(color:_done?systemBlue:Colors.orangeAccent))),
      ])),
    ]),
  );
}


class ProfilePhotoEditor extends StatefulWidget {
  const ProfilePhotoEditor({super.key});
  @override
  State<ProfilePhotoEditor> createState() => _ProfilePhotoEditorState();
}

class _ProfilePhotoEditorState extends State<ProfilePhotoEditor> {
  String? _photoUrl;
  String? _photoData;
  ImageProvider<Object>? get _profileImage => _photoData != null ? MemoryImage(base64Decode(_photoData!)) as ImageProvider<Object> : (_photoUrl == null ? null : NetworkImage(_photoUrl!) as ImageProvider<Object>);
  String _gender = 'Je préfère ne pas répondre';
  bool _busy = false;

  DocumentReference<Map<String, dynamic>>? get _profileRef {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return null;
    return FirebaseFirestore.instance.collection('users').doc(uid).collection('profile').doc('main');
  }

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  Future<void> _loadProfile() async {
    try {
      final snapshot = await _profileRef?.get();
      final user = FirebaseAuth.instance.currentUser;
      final legacy = user == null ? null : await FirebaseFirestore.instance.collection('users').doc(user.uid).get();
      final data = snapshot?.data() ?? legacy?.data() ?? <String, dynamic>{};
      if (!mounted) return;
      setState(() {
        _photoUrl = data['photoUrl']?.toString();
        _photoData = data['photoData']?.toString();
        _gender = data['gender']?.toString() ?? _gender;
      });
    } catch (_) {}
  }

  Future<void> _pickPhoto(ImageSource source) async {
    if (_busy) return;
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;
    try {
      final picked = await ImagePicker().pickImage(source: source, imageQuality: 60, maxWidth: 512, maxHeight: 512);
      if (picked == null) return;
      setState(() => _busy = true);
      final bytes = await picked.readAsBytes();
      if (bytes.isEmpty || bytes.length > 400 * 1024) throw Exception('La photo compressée doit faire moins de 400 Ko.');
      // Firebase Storage requires Blaze; keep compressed profile photos in Firestore for Spark users.
      final photoData = base64Encode(bytes);
      await _profileRef!.set({
        'photoData': photoData,
        'photoUrl': FieldValue.delete(),
        'photoPath': FieldValue.delete(),
        'updatedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));
      if (mounted) setState(() { _photoUrl = null; _photoData = photoData; });
    } catch (error) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: KText('Photo non enregistrée : $error')));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _deletePhoto() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null || _busy) return;
    setState(() => _busy = true);
    try {
      await _profileRef!.set({'photoData': FieldValue.delete(), 'photoUrl': FieldValue.delete(), 'photoPath': FieldValue.delete(), 'updatedAt': FieldValue.serverTimestamp()}, SetOptions(merge: true));
      if (mounted) setState(() { _photoUrl = null; _photoData = null; });
    } catch (error) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: KText('Suppression impossible : $error')));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _editPseudo() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;
    final controller = TextEditingController(text: user.displayName ?? '');
    final value = await showDialog<String>(context: context, builder: (ctx) => AlertDialog(
      title: const KText('Modifier le pseudo'),
      content: TextField(controller: controller, maxLength: 24, decoration: InputDecoration(labelText: _uiText('Pseudo (3 à 24 caractères)'))),
      actions: [
        TextButton(onPressed: () => Navigator.pop(ctx), child: const KText('Annuler')),
        FilledButton(onPressed: () => Navigator.pop(ctx, controller.text.trim()), child: const KText('Enregistrer')),
      ],
    ));
    controller.dispose();
    if (value == null) return;
    if (value.length < 3 || value.length > 24) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: KText('Le pseudo doit contenir de 3 à 24 caractères.')));
      return;
    }
    try {
      await user.updateDisplayName(value);
      await _profileRef!.set({'pseudo': value, 'updatedAt': FieldValue.serverTimestamp()}, SetOptions(merge: true));
      if (mounted) setState(() {});
    } catch (error) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: KText('Modification impossible : $error')));
    }
  }

  Future<void> _saveGender(String value) async {
    if (_busy) return;
    try {
      await _profileRef?.set({'gender': value, 'updatedAt': FieldValue.serverTimestamp()}, SetOptions(merge: true));
      if (mounted) setState(() => _gender = value);
    } catch (error) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: KText('Préférence non enregistrée : $error')));
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    return _panel(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Row(children: [
        CircleAvatar(radius: 34, backgroundColor: panelBlue,
          backgroundImage: _profileImage,
          child: _profileImage == null ? const Icon(Icons.person, color: systemBlue, size: 38) : null),
        const SizedBox(width: 12),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          KText(user?.displayName ?? 'Ton pseudo', style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 17)),
          KText(user?.email ?? '', style: const TextStyle(color: Colors.white60, fontSize: 11)),
        ])),
        IconButton(onPressed: _editPseudo, icon: const Icon(Icons.edit_outlined, color: systemBlue), tooltip: _uiText('Modifier le pseudo')),
      ]),
      const SizedBox(height: 10),
      Wrap(spacing: 8, runSpacing: 8, children: [
        OutlinedButton.icon(onPressed: _busy ? null : () => _pickPhoto(ImageSource.gallery), icon: const Icon(Icons.photo_library_outlined), label: const KText('Galerie')),
        OutlinedButton.icon(onPressed: _busy ? null : () => _pickPhoto(ImageSource.camera), icon: const Icon(Icons.photo_camera_outlined), label: const KText('Caméra')),
        if (_photoUrl != null || _photoData != null) TextButton.icon(onPressed: _busy ? null : _deletePhoto, icon: const Icon(Icons.delete_outline), label: const KText('Supprimer')),
      ]),
      if (_busy) const LinearProgressIndicator(),
      const SizedBox(height: 8),
      DropdownButtonFormField<String>(value: _gender,
        decoration: InputDecoration(labelText: _uiText('Genre (facultatif)'), border: OutlineInputBorder()),
        items: const ['Je préfère ne pas répondre','Femme','Homme','Autre'].map((v) => DropdownMenuItem(value: v, child: KText(v))).toList(),
        onChanged: (v) { if (v != null) _saveGender(v); }),
    ]));
  }
}

class _ProfilePage extends StatelessWidget {
  const _ProfilePage({
    required this.points,
    required this.isFounder,
    required this.isPremium,
    required this.onFounderPremiumChanged,
    required this.rank,
    required this.assistantName,
    required this.assistantStyle,
    required this.assistantIdentity,
    required this.onAssistantChanged,
    required this.language,
    required this.onLanguageChanged,
    required this.conversationMode,
    required this.onConversationModeChanged,
  });

  final int points;
  final bool isFounder;
  final bool isPremium;
  final Future<void> Function(bool) onFounderPremiumChanged;
  final String rank;
  final String assistantName;
  final String assistantStyle;
  final String assistantIdentity;
  final void Function(String, String, [String?]) onAssistantChanged;
  final String language;
  final ValueChanged<String> onLanguageChanged;
  final String conversationMode;
  final ValueChanged<String> onConversationModeChanged;

  @override
  Widget build(BuildContext context) => ListView(
        padding: const EdgeInsets.all(18),
        children: [
          _pageHeader('PROFIL DU CHASSEUR', 'Tes statistiques et préférences'),
          const SizedBox(height: 10),
          OutlinedButton.icon(onPressed: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => WelcomeGuidePage(onFinish: () async { Navigator.of(context).pop(); }))), icon: const Icon(Icons.help_outline), label: const KText('Revoir le guide')),
          const SizedBox(height: 14),
          const ProfilePhotoEditor(),
          const SizedBox(height: 12),
          _panel(
            child: Row(
              children: [
                CircleAvatar(
                  radius: 30,
                  backgroundColor: const Color(0xFF123B58),
                  child: const Icon(Icons.person, color: systemBlue, size: 34),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      KText(
                        'CHASSEUR DE RANG $rank',
                        style: const TextStyle(
                          color: systemBlue,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      KText(FirebaseAuth.instance.currentUser?.displayName ?? 'Ton profil'),
                      KText(FirebaseAuth.instance.currentUser?.email ?? '', style: const TextStyle(color: Colors.white60, fontSize: 11)),
                      KText('$points points de réussite'),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Card(child: Padding(padding: const EdgeInsets.all(16), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [const Icon(Icons.workspace_premium, color: kavelyntGold), const SizedBox(width: 8), const Expanded(child: KText('KAVELYNT PREMIUM', style: TextStyle(fontWeight: FontWeight.w900, color: kavelyntGold))), Text(isPremium ? 'ACTIF' : 'FREE', style: const TextStyle(fontWeight: FontWeight.w900, color: Colors.white70))]),
            const SizedBox(height: 8),
            const KText('Mode Premium de test : aperçu des avantages prévus. Les quotas Premium complets et les paiements réels ne sont pas encore activés dans cette compilation.', style: TextStyle(color: Colors.white70, fontSize: 12)),
            if (isFounder) SwitchListTile(contentPadding: EdgeInsets.zero, title: const KText('Mode de test fondateur'), subtitle: const KText('Basculer gratuitement entre Free et Premium sur ton compte.'), value: isPremium, onChanged: (value) async { try { await onFounderPremiumChanged(value); } catch (error) { ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Modification impossible : $error'))); } }),
          ]))),
          const SizedBox(height: 12),
          StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
            stream: FirebaseAuth.instance.currentUser == null ? null : FirebaseFirestore.instance
                .collection('users').doc(FirebaseAuth.instance.currentUser!.uid)
                .collection('systemIdentity').doc('main').snapshots(),
            builder: (context, snapshot) {
              final data = snapshot.data?.data() ?? {};
              final mascot = data['mascotName']?.toString() ?? 'À choisir';
              final isFounder = FirebaseAuth.instance.currentUser?.uid == _kavelyntFounderUid;
              return StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
                stream: FirebaseAuth.instance.currentUser == null ? null : FirebaseFirestore.instance
                    .collection('users').doc(FirebaseAuth.instance.currentUser!.uid)
                    .collection('guardianState').doc('main').snapshots(),
                builder: (context, guardianSnapshot) {
                  final guardianData = guardianSnapshot.data?.data() ?? {};
                  final guardian = guardianData['species']?.toString()
                      ?? data['guardian']?.toString() ?? 'À invoquer';
                  final elements = (guardianData['elements'] as List?)?.map((e) => _uiText(e.toString())).join(' + ') ?? '';
                  return Card(child: ListTile(
                    leading: const Icon(Icons.shield_moon_outlined, color: kavelyntGold, size: 30),
                    title: KText('Mascotte : $mascot'),
                    subtitle: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [KText('Gardien : ${_uiText(guardian)}'), if (elements.isNotEmpty) KText(elements), KText(isFounder ? 'Pouvoir du fondateur actif' : 'Attribution définitive')]),
                    trailing: isFounder ? const Icon(Icons.edit_outlined, color: systemBlue) : null,
                    onTap: isFounder ? () => _founderMascotDialog(context, mascot) : null,
                  ));
                },
              );
            },
          ),
          const SizedBox(height: 12),
          Card(child: Padding(padding: const EdgeInsets.all(16), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const KText('MODE DE CONVERSATION', style: TextStyle(color: systemBlue, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            DropdownButtonFormField<String>(value: conversationMode, decoration: InputDecoration(border: OutlineInputBorder()),
              items: const ['Études','Conversation libre'].map((v) => DropdownMenuItem(value: v, child: KText(v))).toList(),
              onChanged: (v) { if (v != null) onConversationModeChanged(v); }),
            const SizedBox(height: 6),
            const KText('En conversation libre, l’IA suit le sujet de discussion sans ramener automatiquement aux cours.', style: TextStyle(color: Colors.white60, fontSize: 12)),
          ]))),
          const SizedBox(height: 12),
          Card(child: Padding(padding: const EdgeInsets.all(16), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const KText('LANGUE DE RÉPONSE', style: TextStyle(color: systemBlue, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            DropdownButtonFormField<String>(
              value: language,
              decoration: InputDecoration(border: OutlineInputBorder(), labelText: _uiText('Langue de l’application et de l’IA')),
              items: const ['Français','English','Lingala','Swahili','العربية','Português','Español','日本語','Deutsch','한국어','Русский','中文','Lietuvių','Polski','हिन्दी','Ελληνικά','Türkçe'].map((item) => DropdownMenuItem(value: item, child: KText(item))).toList(),
              onChanged: (value) { if (value != null) onLanguageChanged(value); },
            ),
          ]))),
          const SizedBox(height: 12),
          Card(
            child: ListTile(
              leading: const Icon(
                Icons.smart_toy_outlined,
                color: systemBlue,
              ),
              title: const KText('Personnaliser mon assistant'),
              subtitle: KText('$assistantName • $assistantStyle'),
              onTap: () => _assistantDialog(
                context,
                assistantIdentity,
                assistantStyle,
                assistantName,
                onAssistantChanged,
              ),
            ),
          ),
          const SizedBox(height: 12),
          _panel(
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                KText(
                  'RANGS DU SYSTÈME',
                  style: TextStyle(
                    color: systemBlue,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: 10),
                KText(
                  'E — 0 PR\n'
                  'D — 50 PR\n'
                  'C — 150 PR\n'
                  'B — 350 PR\n'
                  'A — 750 PR\n'
                  'S — 1 500 PR\n'
                  'SS — 3 000 PR\n'
                  'SSS — 5 000 PR',
                  style: TextStyle(height: 1.7),
                ),
              ],
            ),
          ),
        ],
      );
}

Future<void> _founderMascotDialog(BuildContext context, String currentMascot) async {
  const names = ['NEXAR', 'KAIROS', 'VYRAK', 'KIKO', 'MOKI', 'NYXO', 'KAYN', 'NOVA', 'LYNX'];
  String selected = names.contains(currentMascot) ? currentMascot : names.first;
  await showDialog<void>(
    context: context,
    builder: (ctx) => StatefulBuilder(builder: (ctx, setLocal) => AlertDialog(
      title: const KText('Pouvoir du fondateur • Mascotte'),
      content: DropdownButtonFormField<String>(
        value: selected,
        decoration: InputDecoration(labelText: _uiText('Nouvelle mascotte')),
        items: names.map((name) => DropdownMenuItem(value: name, child: KText(name))).toList(),
        onChanged: (value) { if (value != null) setLocal(() => selected = value); },
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(ctx), child: const KText('Annuler')),
        FilledButton(onPressed: () async {
          try {
            final user = FirebaseAuth.instance.currentUser;
            if (user == null || user.uid != _kavelyntFounderUid) throw Exception('Action réservée au fondateur.');
            await FirebaseFirestore.instance.collection('users').doc(user.uid).collection('systemIdentity').doc('main').update({'mascotName': selected});
            if (ctx.mounted) Navigator.pop(ctx);
            ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: KText('Mascotte modifiée : $selected')));
          } catch (error) {
            if (ctx.mounted) ScaffoldMessenger.of(ctx).showSnackBar(SnackBar(content: KText('Modification refusée : $error')));
          }
        }, child: const KText('Enregistrer')),
      ],
    )),
  );
}

void _assistantDialog(
  BuildContext context,
  String currentIdentity,
  String currentStyle,
  String currentName,
  void Function(String, String, [String?]) onSave,
) {
  String identity = currentIdentity;
  String style = currentStyle;
  final customNameController = TextEditingController(text: currentIdentity == 'PERSONNALISÉ' ? currentName : '');

  showDialog(
    context: context,
    builder: (ctx) => StatefulBuilder(
      builder: (ctx, setLocal) => AlertDialog(
        title: const KText('Personnaliser l’assistant'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            DropdownButtonFormField<String>(
              value: identity,
              decoration: InputDecoration(labelText: _uiText('Choix')),
              items: const [
                DropdownMenuItem(value: 'KING', child: KText('KING')),
                DropdownMenuItem(value: 'QUEEN', child: KText('QUEEN')),
                DropdownMenuItem(value: 'PERSONNALISÉ', child: KText('Personnalisé')),
              ],
              onChanged: (value) {
                if (value != null) setLocal(() => identity = value);
              },
            ),            if (identity == 'PERSONNALISÉ') ...[
              const SizedBox(height: 12),
              TextField(controller: customNameController, decoration: InputDecoration(labelText: _uiText('Nom de l’assistant'))),
            ],
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              value: style,
              decoration: InputDecoration(labelText: _uiText('Personnalité')),
              items: ['Mentor', 'Professeur', 'Rival', 'Génie', 'Meilleur ami']
                  .map(
                    (item) => DropdownMenuItem(
                      value: item,
                      child: KText(item),
                    ),
                  )
                  .toList(),
              onChanged: (value) {
                if (value != null) setLocal(() => style = value);
              },
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () { customNameController.dispose(); Navigator.pop(ctx); },
            child: const KText('Annuler'),
          ),
          FilledButton(
            onPressed: () {
              onSave(identity, style, customNameController.text);
              customNameController.dispose();
              Navigator.pop(ctx);
            },
            child: const KText('Enregistrer'),
          ),
        ],
      ),
    ),
  );
}

Widget _panel({required Widget child}) => Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: panelBlue,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: systemBlue.withOpacity(.35)),
      ),
      child: child,
    );

Widget _tag(String text) => Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
      decoration: BoxDecoration(
        color: systemBlue.withOpacity(.12),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: systemBlue.withOpacity(.5)),
      ),
      child: KText(
        text,
        style: const TextStyle(
          color: systemBlue,
          fontSize: 9,
          fontWeight: FontWeight.bold,
          letterSpacing: 1,
        ),
      ),
    );

Widget _sectionTitle(String text) => Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: KText(
        text,
        style: const TextStyle(
          color: systemBlue,
          fontWeight: FontWeight.bold,
          letterSpacing: 1.3,
          fontSize: 12,
        ),
      ),
    );

Widget _pageHeader(String title, String subtitle) => Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        KText(
          title,
          style: const TextStyle(
            fontSize: 21,
            fontWeight: FontWeight.w900,
            letterSpacing: 1,
          ),
        ),
        const SizedBox(height: 4),
        KText(subtitle, style: const TextStyle(color: Colors.white60)),
      ],
    );

Widget _actionCard(IconData icon, String label, VoidCallback onTap) =>
    InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: _panel(
        child: Column(
          children: [
            Icon(icon, color: systemBlue, size: 28),
            const SizedBox(height: 8),
            KText(label, style: const TextStyle(fontWeight: FontWeight.bold)),
          ],
        ),
      ),
    );

Widget _questCard(
  String type,
  String title,
  String description,
  String reward,
  IconData icon,
  VoidCallback onTap,
) =>
    Card(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(icon, color: systemBlue),
                  const SizedBox(width: 8),
                  Expanded(
                    child: KText(
                      type,
                      style: const TextStyle(
                        color: systemBlue,
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 1,
                      ),
                    ),
                  ),
                  KText(
                    reward,
                    style: const TextStyle(
                      color: systemBlue,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              KText(
                title,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 17,
                ),
              ),
              const SizedBox(height: 5),
              KText(
                description,
                style: const TextStyle(color: Colors.white70, height: 1.35),
              ),
              const SizedBox(height: 12),
              Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  onPressed: onTap,
                  child: const KText('Consulter la quête'),
                ),
              ),
            ],
          ),
        ),
      ),
    );

void _comingSoon(BuildContext context, String feature) {
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(content: KText('$feature : prévu dans une prochaine version.')),
  );
}



class CompanionSetupGate extends StatelessWidget {
  const CompanionSetupGate({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return child;
    final identityRef = FirebaseFirestore.instance
        .collection('users').doc(user.uid)
        .collection('systemIdentity').doc('main');
    return StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
      stream: identityRef.snapshots(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(body: Center(child: CircularProgressIndicator(color: systemBlue)));
        }
        if (snapshot.hasData && snapshot.data!.exists) return WelcomeGuideGate(child: child);
        if (snapshot.hasError) {
          return Scaffold(body: Center(child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              const Icon(Icons.cloud_off, color: Colors.orangeAccent, size: 42),
              const SizedBox(height: 12),
              const KText('Impossible de charger ton identité KAVELYNT. Vérifie ta connexion.'),
              const SizedBox(height: 12),
              FilledButton(onPressed: () => (context as Element).markNeedsBuild(), child: const KText('Réessayer')),
            ]),
          )));
        }
        return const CompanionSetupPage();
      },
    );
  }
}

class CompanionSetupPage extends StatefulWidget {
  const CompanionSetupPage({super.key});
  @override
  State<CompanionSetupPage> createState() => _CompanionSetupPageState();
}

class _CompanionSetupPageState extends State<CompanionSetupPage> {
  static const names = ['NEXAR', 'KAIROS', 'VYRAK', 'KIKO', 'MOKI', 'NYXO', 'KAYN', 'NOVA', 'LYNX'];
  static const guardians = ['Phénix', 'Dragon', 'Griffon'];
  String _mascotName = 'NOVA';
  bool _spinning = false;
  String? _error;

  Future<void> _invokeGuardian() async {
    if (_spinning) return;
    setState(() { _spinning = true; _error = null; });
    await Future.delayed(const Duration(milliseconds: 2600));
    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user == null) throw Exception('Reconnecte-toi à ton compte.');
      final identityRef = FirebaseFirestore.instance
          .collection('users').doc(user.uid)
          .collection('systemIdentity').doc('main');
      final guardian = guardians[math.Random.secure().nextInt(guardians.length)];
      await FirebaseFirestore.instance.runTransaction((transaction) async {
        final existing = await transaction.get(identityRef);
        if (existing.exists) {
          throw Exception('Ton identité KAVELYNT est déjà attribuée. Reconnecte-toi pour la charger.');
        }
        transaction.set(identityRef, {
          'mascotName': _mascotName,
          'guardian': guardian,
          'assignedAt': FieldValue.serverTimestamp(),
          'schemaVersion': 1,
        });
      });
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: KText('Ton Gardien est le $guardian.')),
      );
    } catch (error) {
      if (mounted) setState(() {
        _error = 'Attribution impossible : $error';
      });
    } finally {
      if (mounted) setState(() => _spinning = false);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(child: Center(child: SingleChildScrollView(
      padding: const EdgeInsets.all(22),
      child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 520), child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Icon(Icons.auto_awesome, color: kavelyntGold, size: 48),
          const SizedBox(height: 14),
          const KText('BIENVENUE DANS KAVELYNT', textAlign: TextAlign.center,
            style: TextStyle(fontSize: 23, fontWeight: FontWeight.w900, letterSpacing: 1.4)),
          const SizedBox(height: 8),
          const KText('Choisis le nom de ton compagnon, puis invoque ton Gardien.',
            textAlign: TextAlign.center, style: TextStyle(color: Colors.white70)),
          const SizedBox(height: 24),
          _panel(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const KText('1. NOM DE TA MASCOTTE', style: TextStyle(color: systemBlue, fontWeight: FontWeight.w900)),
            const SizedBox(height: 10),
            DropdownButtonFormField<String>(
              value: _mascotName,
              decoration: InputDecoration(border: OutlineInputBorder(), labelText: _uiText('Nom définitif')),
              items: names.map((name) => DropdownMenuItem(value: name, child: KText(name))).toList(),
              onChanged: _spinning ? null : (value) { if (value != null) setState(() => _mascotName = value); },
            ),
            const SizedBox(height: 6),
            const KText('Ce nom sera définitif. Seul le fondateur pourra exceptionnellement le modifier.',
              style: TextStyle(color: Colors.white60, fontSize: 12)),
          ])),
          const SizedBox(height: 16),
          _panel(child: Column(children: [
            const KText('2. INVOQUE TON GARDIEN', style: TextStyle(color: systemBlue, fontWeight: FontWeight.w900)),
            const SizedBox(height: 14),
            AnimatedRotation(
              turns: _spinning ? 7 : 0,
              duration: const Duration(milliseconds: 2500),
              curve: Curves.easeOutCubic,
              child: Container(width: 150, height: 150,
                decoration: BoxDecoration(shape: BoxShape.circle,
                  gradient: const SweepGradient(colors: [kavelyntGold, kavelyntPurple, systemBlue, kavelyntGold]),
                  boxShadow: [BoxShadow(color: kavelyntPurple.withOpacity(.35), blurRadius: 28)]),
                child: const Center(child: Icon(Icons.auto_awesome, color: Colors.white, size: 64))),
            ),
            const SizedBox(height: 12),
            const KText('Phénix • Dragon • Griffon', style: TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 6),
            const KText('La roulette attribue un Gardien au hasard. Ton choix sera définitif.',
              textAlign: TextAlign.center, style: TextStyle(color: Colors.white60, fontSize: 12)),
            const SizedBox(height: 16),
            if (_error != null) KText(_error!, style: const TextStyle(color: Colors.redAccent)),
            SizedBox(width: double.infinity, child: FilledButton.icon(
              onPressed: _spinning ? null : _invokeGuardian,
              icon: _spinning ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2)) : const Icon(Icons.casino),
              label: KText(_spinning ? 'La roulette tourne…' : 'Invoquer mon Gardien'),
            )),
          ])),
        ],
      )),
    ))),
  );
}

 
class WelcomeGuideGate extends StatelessWidget {
  const WelcomeGuideGate({super.key, required this.child});
  final Widget child;
  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return child;
    final guideState = FirebaseFirestore.instance
        .collection('users').doc(user.uid)
        .collection('appState').doc('guide');
    return StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
      stream: guideState.snapshots(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(body: Center(child: CircularProgressIndicator(color: systemBlue)));
        }
        if (snapshot.data?.data()?['guideCompleted'] == true) return child;
        return WelcomeGuidePage(onFinish: () async {
          await guideState.set({
            'guideCompleted': true,
            'guideCompletedAt': FieldValue.serverTimestamp(),
          }, SetOptions(merge: true));
        });
      },
    );
  }
}

class WelcomeGuidePage extends StatelessWidget {
  const WelcomeGuidePage({super.key, required this.onFinish});
  final Future<void> Function() onFinish;
  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(child: Center(child: SingleChildScrollView(
      padding: const EdgeInsets.all(22),
      child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 520), child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Icon(Icons.auto_awesome, color: kavelyntGold, size: 48),
          const SizedBox(height: 12),
          const KText('GUIDE DE DÉPART', textAlign: TextAlign.center,
            style: TextStyle(fontSize: 24, fontWeight: FontWeight.w900, letterSpacing: 1.3)),
          const SizedBox(height: 18),
          _guideStep(Icons.account_tree_outlined, 'Organise tes cours', 'Crée tes espaces de cours, puis ajoute les contenus à réviser.'),
          _guideStep(Icons.auto_awesome, 'Travaille avec l’IA', 'Demande des explications, des fiches et des exercices adaptés à tes documents.'),
          _guideStep(Icons.assignment_turned_in_outlined, 'Progresse avec les quêtes', 'Termine tes exercices et tes quêtes pour gagner des PR et monter en rang.'),
          _guideStep(Icons.shield_outlined, 'Ton Gardien t’accompagne', 'Ton Gardien et le nom de ta mascotte sont enregistrés sur ton compte.'),
          const SizedBox(height: 18),
          FilledButton(onPressed: () async {
            try { await onFinish(); } catch (_) {
              ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: KText('Impossible d’enregistrer le guide. Réessaie.')));
            }
          }, child: const KText('Commencer KAVELYNT')),
        ],
      )),
    ))),
  );
}

Widget _guideStep(IconData icon, String title, String detail) => Padding(
  padding: const EdgeInsets.only(bottom: 10),
  child: _panel(child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
    Icon(icon, color: kavelyntGold, size: 28),
    const SizedBox(width: 12),
    Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      KText(title, style: const TextStyle(fontWeight: FontWeight.w900)),
      const SizedBox(height: 4),
      KText(detail, style: const TextStyle(color: Colors.white70)),
    ])),
  ])),
);

class AuthGate extends StatelessWidget {
  const AuthGate({super.key, required this.child, required this.onAuthenticated});
  final Widget child;
  final VoidCallback onAuthenticated;
  @override
  Widget build(BuildContext context) => StreamBuilder<User?>(
    stream: FirebaseAuth.instance.authStateChanges(),
    builder: (context, snapshot) {
      if (snapshot.connectionState == ConnectionState.waiting) {
        return const Scaffold(body: Center(child: CircularProgressIndicator()));
      }
      if (snapshot.data == null) return const FirebaseLoginPage();
      onAuthenticated();
      return child;
    },
  );
}

class FirebaseLoginPage extends StatefulWidget {
  const FirebaseLoginPage({super.key});
  @override
  State<FirebaseLoginPage> createState() => _FirebaseLoginPageState();
}

class _FirebaseLoginPageState extends State<FirebaseLoginPage> {
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _pseudo = TextEditingController();
  String _gender = 'Je préfère ne pas répondre';
  bool _register = false;
  bool _showPassword = false;
  bool _busy = false;
  String? _error;
  Future<void> _submit() async {
    setState(() { _busy = true; _error = null; });
    try {
      final email = _email.text.trim();
      if (_register) {
        final pseudo = _pseudo.text.trim();
        if (pseudo.length < 3 || pseudo.length > 24) throw Exception('Choisis un pseudo de 3 à 24 caractères.');
        final credential = await FirebaseAuth.instance.createUserWithEmailAndPassword(email: email, password: _password.text);
        await credential.user?.updateDisplayName(pseudo);
        if (credential.user != null) {
          await FirebaseFirestore.instance.collection('users').doc(credential.user!.uid).collection('profile').doc('main').set({
            'pseudo': pseudo, 'gender': _gender, 'updatedAt': FieldValue.serverTimestamp(),
          });
        }
      } else {
        await FirebaseAuth.instance.signInWithEmailAndPassword(email: email, password: _password.text);
      }
    } on FirebaseAuthException catch (e) {
      setState(() => _error = e.message ?? e.code);
    } catch (error) { setState(() => _error = error.toString().replaceFirst('Exception: ', '')); }
    if (mounted) setState(() => _busy = false);
  }
  @override
  void dispose() { _email.dispose(); _password.dispose(); _pseudo.dispose(); super.dispose(); }
  @override
  Widget build(BuildContext context) => Scaffold(
    body: Center(child: SingleChildScrollView(padding: const EdgeInsets.all(24), child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 420), child: Column(
      mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        const Icon(Icons.auto_awesome, color: systemBlue, size: 54),
        const SizedBox(height: 16), const KText('KAVELYNT', textAlign: TextAlign.center, style: TextStyle(fontSize: 28, fontWeight: FontWeight.w900, letterSpacing: 3)),
        const SizedBox(height: 8), KText(_register ? 'Créer ton compte' : 'Connexion Firebase', textAlign: TextAlign.center, style: const TextStyle(color: Colors.white70)),
        const SizedBox(height: 24),
        if (_register) ...[
          TextField(controller: _pseudo, textCapitalization: TextCapitalization.none, decoration: InputDecoration(labelText: _uiText('Pseudo (3 à 24 caractères)'), border: OutlineInputBorder())),
          const SizedBox(height: 12),
          DropdownButtonFormField<String>(value: _gender, decoration: InputDecoration(labelText: _uiText('Genre (facultatif)')), items: const ['Je préfère ne pas répondre','Femme','Homme','Autre'].map((v) => DropdownMenuItem(value: v, child: KText(v))).toList(), onChanged: (v) { if (v != null) setState(() => _gender = v); }),
          const SizedBox(height: 12),
        ],
        TextField(controller: _email, keyboardType: TextInputType.emailAddress, decoration: InputDecoration(labelText: _uiText('Adresse e-mail'), border: OutlineInputBorder())),
        const SizedBox(height: 12), TextField(controller: _password, obscureText: !_showPassword, decoration: InputDecoration(labelText: _uiText('Mot de passe'), border: const OutlineInputBorder(), suffixIcon: IconButton(tooltip: _showPassword ? 'Masquer le mot de passe' : 'Afficher le mot de passe', icon: Icon(_showPassword ? Icons.visibility_off : Icons.visibility), onPressed: () => setState(() => _showPassword = !_showPassword)))),
        if (_error != null) Padding(padding: const EdgeInsets.only(top: 12), child: KText(_error!, style: const TextStyle(color: Colors.redAccent))),
        const SizedBox(height: 18), FilledButton(onPressed: _busy ? null : _submit, child: _busy ? const CircularProgressIndicator() : KText(_register ? 'Créer le compte' : 'Se connecter')),
        TextButton(onPressed: _busy ? null : () => setState(() { _register = !_register; _error = null; }), child: KText(_register ? 'J’ai déjà un compte' : 'Créer un compte')),
      ],
    )))),
  );
}

class AssistantChatPage extends StatefulWidget {
  const AssistantChatPage({super.key, required this.mode, required this.style, required this.course, this.courseContext = '', this.assistantName = 'KING', this.language = 'Français', this.conversationMode = 'Études'});
  final String mode;
  final String style;
  final String course;
  final String courseContext;
  final String assistantName;
  final String language;
  final String conversationMode;
  @override
  State<AssistantChatPage> createState() => _AssistantChatPageState();
}

class _AssistantChatPageState extends State<AssistantChatPage> {
  static const String workerUrl = 'https://studymind-assistant-2026.kayumbagradel05.workers.dev';
  final _controller = TextEditingController();
  final List<Map<String, String>> _messages = [];
  bool _sending = false;
  bool _loadingHistory = true;
  String? _error;
  String _userPseudo = 'Moi';
  String? _userPhotoUrl;
  String? _userPhotoData;
  ImageProvider<Object>? get _userImage => _userPhotoData != null ? MemoryImage(base64Decode(_userPhotoData!)) as ImageProvider<Object> : (_userPhotoUrl == null ? null : NetworkImage(_userPhotoUrl!) as ImageProvider<Object>);

  CollectionReference<Map<String, dynamic>>? get _chatMessages {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return null;
    return FirebaseFirestore.instance.collection('users').doc(uid).collection('assistantChats').doc('main').collection('messages');
  }

  @override
  void initState() {
    super.initState();
    _loadHistory();
    _loadUserProfile();
  }

  Future<void> _loadUserProfile() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;
    try {
      final snapshot = await FirebaseFirestore.instance.collection('users').doc(user.uid).get();
      final profile = await FirebaseFirestore.instance.collection('users').doc(user.uid).collection('profile').doc('main').get();
      if (!mounted) return;
      setState(() {
        _userPseudo = user.displayName ?? profile.data()?['pseudo']?.toString() ?? snapshot.data()?['pseudo']?.toString() ?? 'Moi';
        _userPhotoUrl = profile.data()?['photoUrl']?.toString() ?? snapshot.data()?['photoUrl']?.toString();
        _userPhotoData = profile.data()?['photoData']?.toString();
      });
    } catch (_) {
      if (mounted) setState(() => _userPseudo = user.displayName ?? 'Moi');
    }
  }

  String? get _localChatKey {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    return uid == null ? null : 'assistantChatHistory_$uid';
  }

  Future<void> _writeLocalHistory(List<Map<String, String>> messages) async {
    final key = _localChatKey;
    if (key == null) return;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(key, jsonEncode(messages));
  }

  Future<void> _loadHistory() async {
    try {
      final key = _localChatKey;
      if (key != null) {
        final prefs = await SharedPreferences.getInstance();
        final cached = prefs.getString(key);
        if (cached != null) {
          final decoded = jsonDecode(cached);
          if (decoded is List) {
            final localMessages = decoded.whereType<Map>().map((item) => {
              'role': item['role']?.toString() ?? 'assistant',
              'text': item['text']?.toString() ?? '',
            }).toList();
            if (mounted && localMessages.isNotEmpty) setState(() { _messages..clear()..addAll(localMessages); });
          }
        }
      }
      final ref = _chatMessages;
      if (ref == null) return;
      final snapshot = await ref.orderBy('createdAt').get();
      if (!mounted) return;
      if (snapshot.docs.isNotEmpty) {
        final cloudMessages = snapshot.docs.map((doc) => {
          'role': doc.data()['role']?.toString() ?? 'assistant',
          'text': doc.data()['text']?.toString() ?? '',
        }).toList();
        final merged = _messages.map((item) => Map<String, String>.from(item)).toList();
        final localCounts = <String, int>{};
        final cloudCounts = <String, int>{};
        String messageKey(Map<String, String> item) => '${item['role']}::${item['text']}';
        for (final item in _messages) {
          final key = messageKey(item);
          localCounts[key] = (localCounts[key] ?? 0) + 1;
        }
        for (final item in cloudMessages) {
          final key = messageKey(item);
          cloudCounts[key] = (cloudCounts[key] ?? 0) + 1;
          if (cloudCounts[key]! > (localCounts[key] ?? 0)) merged.add(item);
        }
        setState(() { _messages..clear()..addAll(merged); });
        await _writeLocalHistory(merged);
      }
    } catch (error) {
      debugPrint('Kavelynt chat history load failed: $error');
      if (mounted && _messages.isEmpty) setState(() => _error = 'Historique non chargé depuis le cloud. Vérifie ta connexion ; une copie locale sera utilisée si elle existe.');
    } finally {
      if (mounted) setState(() => _loadingHistory = false);
    }
  }

  Future<void> _saveChatMessage(String role, String text) async {
    final local = _messages.map((item) => Map<String, String>.from(item)).toList();
    await _writeLocalHistory(local);
    final ref = _chatMessages;
    if (ref == null) throw Exception('Connecte-toi pour synchroniser cette conversation. Une copie locale est conservée.');
    try {
      await ref.add({'role': role, 'text': text, 'createdAt': FieldValue.serverTimestamp()});
    } catch (error) {
      debugPrint('Kavelynt cloud chat save failed; local copy retained: $error');
      if (mounted) setState(() => _error = 'Conversation conservée sur cet appareil ; synchronisation cloud à réessayer.');
    }
  }

  Future<void> _send() async {
    final question = _controller.text.trim();
    if (question.isEmpty || _sending) return;
    _controller.clear();
    setState(() { _messages.add({'role':'user','text':question}); _sending = true; _error = null; });
    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user == null) throw Exception('Connecte-toi à ton compte Firebase.');
      try {
        await _saveChatMessage('user', question);
      } catch (error) {
        debugPrint('Kavelynt user chat message not saved to cloud: $error');
      }
      final token = await user.getIdToken(true);
      final response = await http.post(Uri.parse('$workerUrl/api/chat'),
        headers: {'Content-Type':'application/json','Authorization':'Bearer $token'},
        body: jsonEncode({'message':question,'mode':widget.mode,'style':widget.style,'course':widget.course,'assistantName':widget.assistantName,'context':widget.courseContext,'language':widget.language,'conversationMode':widget.conversationMode})).timeout(const Duration(seconds: 70));
      Map<String, dynamic> data;
      try {
        final decoded = jsonDecode(response.body);
        data = decoded is Map<String, dynamic> ? decoded : <String, dynamic>{};
      } catch (_) {
        throw Exception('Réponse du serveur illisible (HTTP ${response.statusCode}).');
      }
      if (response.statusCode < 200 || response.statusCode >= 300) {
        final code = data['code']?.toString() ?? '';
        if (code == 'AI_QUOTA_EXCEEDED') {
          throw Exception('KING a atteint temporairement la limite de requêtes IA. Tes messages sont conservés. Réessaie plus tard.');
        }
        if (code == 'AI_PROVIDER_UNAVAILABLE') {
          throw Exception('Le service IA est momentanément indisponible. Réessaie dans quelques instants.');
        }
        throw Exception('Impossible de contacter l’assistant pour le moment. Vérifie ta connexion puis réessaie.');
      }
      final answer = data['answer']?.toString() ?? '';
      if (answer.isEmpty) throw Exception('Gemini a renvoyé une réponse vide.');
      try {
        await _saveChatMessage('assistant', answer);
      } catch (error) {
        debugPrint('Kavelynt assistant chat message not saved to cloud: $error');
      }
      if (mounted) setState(() => _messages.add({'role':'assistant','text':answer}));
    } catch (e) { if (mounted) setState(() => _error = e.toString().replaceFirst('Exception: ','')); }
    if (mounted) setState(() => _sending = false);
  }
  @override
  void dispose() { _controller.dispose(); super.dispose(); }
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      automaticallyImplyLeading: false,
      leading: IconButton(
        tooltip: _uiText('Retour'),
        icon: const Icon(Icons.arrow_back),
        onPressed: () {
          final navigator = Navigator.of(context);
          if (navigator.canPop()) navigator.pop();
        },
      ),
      title: KText('Kavelynt • ${widget.assistantName}'),
      actions: const [],
    ),
    body: Column(children:[
      if (_loadingHistory) const LinearProgressIndicator(),
      Expanded(child: _messages.isEmpty ? Center(child: KText('Pose une question à ${widget.assistantName}. Le contenu de ta matière sera transmis si disponible.')) : ListView.builder(padding:const EdgeInsets.all(16), itemCount:_messages.length, itemBuilder:(context,index){ final m=_messages[index]; final mine=m['role']=='user'; return Align(alignment:mine?Alignment.centerRight:Alignment.centerLeft, child: Container(margin:const EdgeInsets.symmetric(vertical:6), padding:const EdgeInsets.all(12), constraints:const BoxConstraints(maxWidth:340), decoration:BoxDecoration(color:mine?const Color(0xFF124A68):panelBlue,borderRadius:BorderRadius.circular(14)), child: mine ? Row(mainAxisSize:MainAxisSize.min, crossAxisAlignment:CrossAxisAlignment.start, children:[CircleAvatar(radius:13,backgroundImage:_userImage,child:_userImage == null ? const Icon(Icons.person,size:15) : null),const SizedBox(width:8),Flexible(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[KText(_userPseudo,style:const TextStyle(fontSize:10,fontWeight:FontWeight.bold,color:Colors.white70)),const SizedBox(height:3),KText(m['text']??'')]))]) : KText(m['text']??'')));})),
      if (_error != null) Padding(padding:const EdgeInsets.symmetric(horizontal:12), child:KText(_error!,style:const TextStyle(color:Colors.redAccent))),
      if (_sending) const LinearProgressIndicator(),
      SafeArea(top:false, child:Padding(padding:const EdgeInsets.all(12), child:Row(children:[Expanded(child:TextField(controller:_controller,minLines:1,maxLines:4,enabled:!_sending,onSubmitted:(_)=>_send(),decoration:InputDecoration(hintText: _uiText('Écris ta question…'),border:OutlineInputBorder()))),const SizedBox(width:8),IconButton.filled(onPressed:_sending?null:_send,icon:const Icon(Icons.send))]))),
    ]),
  );
},
    multiLine: true,
    caseSensitive: false,
  ).allMatches(output).toList();
  return matches.length == 1 &&
      matches.single.group(1)?.toUpperCase() == 'BONNE';
}

// Kavelynt — application éducative personnalisée.
// Founder access, Guardian state and shared UI locale corrections are covered by PR #14 regression checks.
class KavelyntApp extends StatefulWidget {
  const KavelyntApp({super.key});

  @override
  State<KavelyntApp> createState() => _KavelyntAppState();
}

class _KavelyntAppState extends State<KavelyntApp> {
  final GlobalKey<NavigatorState> _navigatorKey = GlobalKey<NavigatorState>();
  final GlobalKey<ScaffoldMessengerState> _messengerKey = GlobalKey<ScaffoldMessengerState>();
  int _points = 0;
  int _tab = 0;
  Set<String> _completedSecretCourseNames = {};
  int _questGenerationsThisWeek = 0;
  String _questGenerationWeek = '';
  bool _dailyQuestDone = false;
  String _dailyQuestDate = '';
  bool _loading = true;
  bool _isPremium = false;
  bool _localDataLoaded = false;
  String? _cloudUid;

  Set<String> _completedExercises = {};
  String _assistantName = 'KING';
  String _assistantStyle = 'Mentor';
  String _assistantIdentity = 'KING';
  String _customAssistantName = 'Mon assistant';
  String _language = 'Français';
  String _conversationMode = 'Études';

  List<Course> _courses = [];
  List<Map<String, String>> _aiQuests = [];
  Set<String> _completedQuestIds = {};
  String _questCycle = '';
  bool _questsLoading = false;

  bool get _isFounder => FirebaseAuth.instance.currentUser?.uid == _kavelyntFounderUid;

  @override
  void initState() {
    super.initState();
    _loadData();
    if (kIsWeb && Uri.base.queryParameters['openNotifications'] == '1') {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _navigatorKey.currentState?.push(MaterialPageRoute(builder: (_) => const KavelyntNotificationsPage()));
      });
    }
    FirebaseAuth.instance.authStateChanges().listen((user) {
      if (user != null) {
        PushNotifications.initialize(onNotificationTap: () {
          _navigatorKey.currentState?.push(MaterialPageRoute(builder: (_) => const KavelyntNotificationsPage()));
        });
      }
    });
  }

  Future<void> _loadData() async {
    final prefs = await SharedPreferences.getInstance();

    final now = DateTime.now();
    final todayKey = '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
    final savedDailyDate = prefs.getString('dailyQuestDate') ?? '';

    final savedCourses = prefs.getString('courses');
    List<Course> loadedCourses = _courses;

    if (savedCourses != null) {
      try {
        final decoded = jsonDecode(savedCourses) as List<dynamic>;
        loadedCourses = decoded.map((item) => Course.fromJson(item as Map<String, dynamic>)).where((course) => !{'Comptabilité générale','Mathématiques','Histoire'}.contains(course.name.trim())).toList();
      } catch (_) {
        loadedCourses = _courses;
      }
    }

    if (!mounted) return;
    setState(() {
      _points = prefs.getInt('points') ?? 0;
      _tab = (prefs.getInt('tab') ?? 0).clamp(0, 4).toInt();
      _completedSecretCourseNames = (prefs.getStringList('completedSecretCourseNames') ?? <String>[]).toSet();
      _questGenerationWeek = prefs.getString('questGenerationWeek') ?? _weekKey(DateTime.now());
      _questGenerationsThisWeek = _questGenerationWeek == _weekKey(DateTime.now()) ? (prefs.getInt('questGenerationsThisWeek') ?? 0) : 0;
      _dailyQuestDone = savedDailyDate == todayKey ? (prefs.getBool('dailyQuestDone') ?? false) : false;
      _dailyQuestDate = todayKey;
      _completedExercises =
          (prefs.getStringList('completedExercises') ?? <String>[]).toSet();
      final storedIdentity = prefs.getString('assistantIdentity') ?? 'KING';
      final legacyBestFriend = storedIdentity == 'MEILLEUR AMI';
      _assistantIdentity = storedIdentity == 'Garçon' || legacyBestFriend ? 'KING' : storedIdentity == 'Fille' ? 'QUEEN' : storedIdentity;
      _customAssistantName = prefs.getString('customAssistantName') ?? 'Mon assistant';
      _language = prefs.getString('appLanguage') ?? 'Français';
      _conversationMode = prefs.getString('conversationMode') ?? 'Études';
      _assistantName = prefs.getString('assistantName') ??
          (_assistantIdentity == 'QUEEN' ? 'QUEEN' : _assistantIdentity == 'PERSONNALISÉ' ? _customAssistantName : 'KING');
      _assistantStyle = legacyBestFriend ? 'Meilleur ami' : (prefs.getString('assistantStyle') ?? 'Mentor');
      _courses = loadedCourses;
      _aiQuests = prefs.getString('aiQuests') == null ? <Map<String,String>>[] : (jsonDecode(prefs.getString('aiQuests')!) as List).whereType<Map>().map((e) => Map<String,String>.from(e)).toList();
      _completedQuestIds = (prefs.getStringList('completedQuestIds') ?? <String>[]).toSet();
      _questCycle = prefs.getString('questCycle') ?? '';
      _loading = false;
    });
    _localDataLoaded = true;
    if (_language != 'Français') _loadUiTranslations(_language);
    await prefs.setString('dailyQuestDate', todayKey);
    if (savedDailyDate != todayKey) await prefs.setBool('dailyQuestDone', false);
  }

  Future<void> _syncCloudCourses() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null || !_localDataLoaded || _cloudUid == user.uid) return;
    _loadUiTranslations(_language);
    _cloudUid = user.uid;
    try {
      final ref = FirebaseFirestore.instance.collection('users').doc(user.uid).collection('appData').doc('main');
      final snapshot = await ref.get();
      final cloudData = snapshot.data() ?? {};
      final cloudCourses = cloudData['courses'];
      if (cloudCourses is List && cloudCourses.isNotEmpty) {
        final restored = cloudCourses
            .whereType<Map>()
            .map((item) => Course.fromJson(Map<String, dynamic>.from(item)))
            .toList();
        // Keep courses created locally while the first cloud sync was still running.
        final merged = <String, Course>{
          for (final course in restored) course.name.trim().toLowerCase(): course,
          for (final course in _courses) course.name.trim().toLowerCase(): course,
        }.values.toList();
        if (mounted) {
          setState(() {
            _courses = merged;
            _points = (cloudData['points'] as num?)?.toInt() ?? _points;
            _completedExercises = cloudData['completedExercises'] is List ? (cloudData['completedExercises'] as List).map((e)=>e.toString()).toSet() : _completedExercises;
            _dailyQuestDone = cloudData['dailyQuestDone'] as bool? ?? _dailyQuestDone;
            _dailyQuestDate = cloudData['dailyQuestDate']?.toString() ?? _dailyQuestDate;
            _completedSecretCourseNames = cloudData['completedSecretCourseNames'] is List ? (cloudData['completedSecretCourseNames'] as List).map((e)=>e.toString()).toSet() : _completedSecretCourseNames;
            final cloudWeek = cloudData['questGenerationWeek']?.toString() ?? _questGenerationWeek;
            _questGenerationWeek = cloudWeek;
            _questGenerationsThisWeek = cloudWeek == _weekKey(DateTime.now()) ? ((cloudData['questGenerationsThisWeek'] as num?)?.toInt() ?? _questGenerationsThisWeek) : 0;
            final cloudIdentity = cloudData['assistantIdentity']?.toString() ?? _assistantIdentity;
            final legacyBestFriend = cloudIdentity == 'MEILLEUR AMI';
            _assistantIdentity = legacyBestFriend ? 'KING' : cloudIdentity;
            _assistantName = cloudData['assistantName']?.toString() ?? (legacyBestFriend ? 'KING' : _assistantName);
            _assistantStyle = legacyBestFriend ? 'Meilleur ami' : (cloudData['assistantStyle']?.toString() ?? _assistantStyle);
            _customAssistantName = cloudData['customAssistantName']?.toString() ?? _customAssistantName;
            _language = cloudData['appLanguage']?.toString() ?? _language;
            _conversationMode = cloudData['conversationMode']?.toString() ?? _conversationMode;
            _aiQuests = cloudData['aiQuests'] is List ? (cloudData['aiQuests'] as List).whereType<Map>().map((e) => Map<String,String>.from(e)).toList() : _aiQuests;
            _completedQuestIds = cloudData['completedQuestIds'] is List ? (cloudData['completedQuestIds'] as List).map((e)=>e.toString()).toSet() : _completedQuestIds;
            _questCycle = cloudData['questCycle']?.toString() ?? _questCycle;
          });
          if (_language != 'Français') await _loadUiTranslations(_language);
          final prefs = await SharedPreferences.getInstance();
          await prefs.setString('courses', jsonEncode(_courses.map((c) => c.toJson()).toList()));
          await ref.set(_cloudState(), SetOptions(merge: true));
        }
      } else {
        await ref.set(_cloudState(), SetOptions(merge: true));
      }
      final premiumSnapshot = await FirebaseFirestore.instance.collection('users').doc(user.uid).collection('premiumState').doc('main').get();
      if (mounted) setState(() => _isPremium = premiumSnapshot.data()?['tier'] == 'premium');
      await _ensureAiQuests();
    } catch (error) { _cloudUid = null; debugPrint('Kavelynt cloud sync failed: $error'); }
  }

  Map<String, dynamic> _cloudState() => {
    'courses': _courses.map((course) => course.toJson()).toList(), 'points': _points,
    'completedExercises': _completedExercises.toList(), 'dailyQuestDone': _dailyQuestDone,
    'dailyQuestDate': _dailyQuestDate, 'completedSecretCourseNames': _completedSecretCourseNames.toList(),
    'aiQuests': _aiQuests, 'completedQuestIds': _completedQuestIds.toList(), 'questCycle': _questCycle,
    'questGenerationsThisWeek': _questGenerationsThisWeek, 'questGenerationWeek': _questGenerationWeek,
    'assistantIdentity': _assistantIdentity, 'assistantName': _assistantName,
    'assistantStyle': _assistantStyle, 'customAssistantName': _customAssistantName, 'appLanguage': _language, 'conversationMode': _conversationMode,
    'updatedAt': FieldValue.serverTimestamp(),
  };

  Future<void> _saveStudyArtifact(String type, Course course, String content) async {
    final prefs = await SharedPreferences.getInstance();
    List<dynamic> saved = [];
    try {
      final raw = prefs.getString('studyArtifacts');
      if (raw != null) saved = jsonDecode(raw) as List<dynamic>;
    } catch (_) {}
    final artifactId = 'artifact-${DateTime.now().microsecondsSinceEpoch}';
    saved.insert(0, {
      'id': artifactId,
      'type': type, 'course': course.name, 'content': content,
      'createdAt': DateTime.now().toIso8601String(),
    });
    if (!_isFounder && saved.length > 100) saved = saved.take(100).toList();
    await prefs.setString('studyArtifacts', jsonEncode(saved));

    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;
    try {
      await FirebaseFirestore.instance.collection('users').doc(user.uid).collection('studyArtifacts').doc(artifactId).set({
        'id': artifactId, 'type': type, 'course': course.name, 'content': content, 'createdAt': FieldValue.serverTimestamp(),
      });
    } catch (error) {
      debugPrint('Kavelynt archive cloud save failed; local copy kept: $error');
    }
  }
  Future<String> _generateStudyContent({required String task, required Course course, String answer = '', String difficulty = 'Moyen', int questionCount = 10, List<String> courseNames = const []}) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) throw Exception('Connecte-toi à ton compte Firebase.');
    if (course.content.trim().length < 20) throw Exception('Ajoute le contenu du cours avant de générer une fiche ou un exercice.');
    final token = await user.getIdToken(true);
    final response = await http.post(Uri.parse('https://studymind-assistant-2026.kayumbagradel05.workers.dev/api/generate'),
      headers: {'Content-Type': 'application/json', 'Authorization': 'Bearer $token'},
      body: jsonEncode({'task': task, 'course': course.name, 'text': course.content, 'answer': answer, 'difficulty': difficulty, 'questionCount': questionCount, 'courseNames': courseNames, 'language': _language}),
    ).timeout(const Duration(seconds: 100));
    Map<String, dynamic> data;
    try {
      final decoded = jsonDecode(response.body);
      data = decoded is Map<String, dynamic> ? decoded : <String, dynamic>{};
    } catch (_) {
      throw Exception('Le serveur IA a renvoyé une réponse illisible (HTTP ${response.statusCode}).');
    }
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw Exception(data['error']?.toString() ?? 'Service IA indisponible (HTTP ${response.statusCode}).');
    }
    final content = data['content']?.toString() ?? '';
    if (content.isEmpty) throw Exception('L’IA n’a renvoyé aucun contenu.');
    return content;
  }
  Future<void> _saveData() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('points', _points);
    await prefs.setInt('tab', _tab);
    await prefs.setStringList('completedSecretCourseNames', _completedSecretCourseNames.toList());
    await prefs.setInt('questGenerationsThisWeek', _questGenerationsThisWeek);
    await prefs.setString('questGenerationWeek', _questGenerationWeek);
    await prefs.setBool('dailyQuestDone', _dailyQuestDone);
    await prefs.setString('dailyQuestDate', _dailyQuestDate);
    await prefs.setStringList('completedExercises', _completedExercises.toList());
    await prefs.setString('assistantIdentity', _assistantIdentity);
    await prefs.setString('customAssistantName', _customAssistantName);
    await prefs.setString('assistantName', _assistantName);
    await prefs.setString('assistantStyle', _assistantStyle);
    await prefs.setString('appLanguage', _language);
    await prefs.setString('conversationMode', _conversationMode);
    await prefs.setString(
      'courses',
      jsonEncode(_courses.map((course) => course.toJson()).toList()),
    );
    await prefs.setString('aiQuests', jsonEncode(_aiQuests));
    await prefs.setStringList('completedQuestIds', _completedQuestIds.toList());
    await prefs.setString('questCycle', _questCycle);
    final user = FirebaseAuth.instance.currentUser;
    if (user != null) {
      try {
        await FirebaseFirestore.instance.collection('users').doc(user.uid).collection('appData').doc('main').set({
          ..._cloudState(),
        }, SetOptions(merge: true));
      } catch (error) { debugPrint('Kavelynt cloud save failed: $error'); }
    }
  }

  String get _rank {
    if (_points >= 5000) return 'SSS';
    if (_points >= 3000) return 'SS';
    if (_points >= 1500) return 'S';
    if (_points >= 750) return 'A';
    if (_points >= 350) return 'B';
    if (_points >= 150) return 'C';
    if (_points >= 50) return 'D';
    return 'E';
  }

  int get _nextRankAt {
    if (_points < 50) return 50;
    if (_points < 150) return 150;
    if (_points < 350) return 350;
    if (_points < 750) return 750;
    if (_points < 1500) return 1500;
    if (_points < 3000) return 3000;
    if (_points < 5000) return 5000;
    return 5000;
  }

  void _award(int points, String label) {
    if (points <= 0) return;
    final previousRank = _rank;
    setState(() => _points += points);
    final promotedRank = _rank;
    _saveData();
    if (promotedRank != previousRank) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        final context = _navigatorKey.currentContext;
        if (context == null) return;
        showGeneralDialog<void>(
          context: context,
          barrierDismissible: true,
          barrierLabel: 'Promotion de rang',
          barrierColor: Colors.black.withValues(alpha: 0.82),
          transitionDuration: const Duration(milliseconds: 420),
          pageBuilder: (dialogContext, animation, secondaryAnimation) =>
              _RankPromotionDialog(previousRank: previousRank, rank: promotedRank),
          transitionBuilder: (context, animation, secondaryAnimation, child) {
            final curved = CurvedAnimation(parent: animation, curve: Curves.easeOutBack);
            return FadeTransition(
              opacity: animation,
              child: ScaleTransition(scale: curved, child: child),
            );
          },
        );
      });
    } else {
      _messengerKey.currentState?.showSnackBar(
        SnackBar(
          content: KText('$label : +$points PR'),
          backgroundColor: const Color(0xFF126B91),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid != null && _cloudUid != uid) { Future.microtask(_syncCloudCourses); }
    final scheme = ColorScheme.fromSeed(
      seedColor: kavelyntPurple,
      brightness: Brightness.dark,
      surface: deepBlue,
    );

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Kavelynt',
      locale: _localeForLanguage(_language),
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: const [Locale('ar'), Locale('de'), Locale('el'), Locale('en'), Locale('es'), Locale('fr'), Locale('hi'), Locale('ja'), Locale('ko'), Locale('ln'), Locale('lt'), Locale('pl'), Locale('pt'), Locale('ru'), Locale('sw'), Locale('tr'), Locale('zh')],
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: scheme,
        scaffoldBackgroundColor:
            deepBlue,
        appBarTheme: AppBarTheme(
          backgroundColor: deepBlue,
          elevation: 0,
        ),
      ),
      navigatorKey: _navigatorKey,
      scaffoldMessengerKey: _messengerKey,
      home: AuthGate(onAuthenticated: _syncCloudCourses, child: CompanionSetupGate(child: Scaffold(
        body: SafeArea(
          child: _loading
              ? const Center(
                  child: CircularProgressIndicator(color: systemBlue),
                )
              : IndexedStack(
                  index: _tab,
                  children: [
                    _Dashboard(
                      points: _points,
                      rank: _rank,
                      nextRankAt: _nextRankAt,
                      courses: _courses,
                      onOpenCourses: () => _changeTab(1),
                      onOpenQuests: () => _changeTab(2),
                    ),
                    _CoursesPage(
                      isFounder: _isFounder,
                      courses: _courses,
                      onAdd: _addCourse,
                      onExercise: _openExercise,
                      onImport: _importCourse,
                      onTakePhoto: _takeCoursePhoto,
                      onWorksheet: _generateExerciseWorksheet,
                      onSummary: _showSummary,
                      onFlashcards: _openFlashcards,
                      isPremium: _isPremium,
                      onSecretQuest: _openCourseSecretQuest,
                      onDeleteCourses: _deleteCourses,
                      onAddChapter: _addChapter,
                      onAddSubPoint: _addSubPoint,
                      onToggleChapterComplete: _toggleChapterComplete,
                      onToggleSubPointComplete: _toggleSubPointComplete,
                      onNodeRevision: _showNodeRevision,
                      onNodeExercise: _openNodeExercise,
                      onNodeWorksheet: _generateNodeWorksheet,
                      onArchive: () => _navigatorKey.currentState!.push(MaterialPageRoute(builder: (_) => const StudyArtifactArchivePage())),
                    ),
                    _QuestsPage(
                      dailyDone: _dailyQuestDone, quests: _aiQuests,
                      completedQuestIds: _completedQuestIds, loading: _questsLoading,
                      generationsUsed: _questGenerationsThisWeek, isFounder: _isFounder,
                      onRefresh: _generateAiQuests, onVerifyQuest: _verifyAiQuest,
                    ),
                    const GuardianHubPage(),
                    _ProfilePage(
                      points: _points,
                      isFounder: _isFounder,
                      isPremium: _isPremium,
                      onFounderPremiumChanged: _setFounderPremium,
                      rank: _rank,
                      assistantName: _assistantName,
                      assistantStyle: _assistantStyle,
                      assistantIdentity: _assistantIdentity,
                      onAssistantChanged: _changeAssistant,
                      language: _language,
                      onLanguageChanged: _changeLanguage,
                      conversationMode: _conversationMode,
                      onConversationModeChanged: _changeConversationMode,
                    ),
                  ],
                ),
        ),
        floatingActionButton: _loading ? null : FloatingActionButton.extended(
          onPressed: () => _navigatorKey.currentState!.push(MaterialPageRoute(builder: (_) => AssistantChatPage(mode: _assistantIdentity, style: _assistantStyle, course: _courses.isNotEmpty ? _courses.first.name : '', courseContext: _courses.isNotEmpty ? _courses.first.content : '', assistantName: _assistantName, language: _language, conversationMode: _conversationMode))),
          icon: const Icon(Icons.auto_awesome), label: const KText('IA'),
        ),
        bottomNavigationBar: _loading
            ? null
            : NavigationBar(
                selectedIndex: _tab,
                onDestinationSelected: _changeTab,
                destinations: [
                  NavigationDestination(
                    icon: Icon(Icons.grid_view_rounded),
                    label: _uiText('Système'),
                  ),
                  NavigationDestination(
                    icon: Icon(Icons.menu_book_rounded),
                    label: _uiText('Cours'),
                  ),
                  NavigationDestination(
                    icon: Icon(Icons.assignment_turned_in_outlined),
                    label: _uiText('Quêtes'),
                  ),
                  NavigationDestination(
                    icon: Icon(Icons.shield_moon_outlined),
                    label: _uiText('Gardien'),
                  ),
                  NavigationDestination(
                    icon: Icon(Icons.person_outline),
                    label: _uiText('Profil'),
                  ),
                ],
              ),
      ))),
    );
  }

  Future<void> _setFounderPremium(bool enabled) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null || !_isFounder) throw Exception('Action réservée au fondateur.');
    final userRef = FirebaseFirestore.instance.collection('users').doc(user.uid);
    final batch = FirebaseFirestore.instance.batch();
    batch.set(userRef.collection('premiumState').doc('main'), {
      'tier': enabled ? 'premium' : 'free',
      'updatedAt': FieldValue.serverTimestamp(),
      'updatedBy': user.uid,
    });
    batch.set(userRef.collection('premiumAudit').doc(), {
      'tier': enabled ? 'premium' : 'free',
      'actorUid': user.uid,
      'createdAt': FieldValue.serverTimestamp(),
    });
    await batch.commit();
    if (mounted) setState(() => _isPremium = enabled);
  }

  void _openFlashcards(Course course) {
    final sourceParts = <String>[course.content];
    for (final chapter in course.chapters) {
      sourceParts.add(chapter.name);
      sourceParts.add(chapter.content);
      for (final point in chapter.subPoints) {
        sourceParts.add(point.name);
        sourceParts.add(point.content);
      }
    }
    final source = sourceParts.where((part) => part.trim().isNotEmpty).join('\n\n');
    _navigatorKey.currentState?.push(MaterialPageRoute(builder: (_) => FlashcardsPage(
      course: course.name, courseContent: source, language: _language,
    )));
  }

  void _changeTab(int index) {
    setState(() => _tab = index);
    _saveData();
  }

  void _changeConversationMode(String mode) {
    setState(() => _conversationMode = mode);
    _saveData();
  }

  void _changeLanguage(String language) {
    setState(() {
      _language = language;
      setKavelyntUiTranslations({});
    });
    _saveData();
    _loadUiTranslations(language);
  }

  Future<void> _loadUiTranslations(String language) async {
    if (language == 'Français') {
      if (mounted) setState(() => setKavelyntUiTranslations({}));
      return;
    }
    final prefs = await SharedPreferences.getInstance();
    final cacheKey = 'uiTranslations_$language';
    final cached = prefs.getString(cacheKey);
    if (cached != null) {
      try {
        final decoded = jsonDecode(cached);
        if (decoded is Map) {
          final map = decoded.map((key, value) => MapEntry(key.toString(), value.toString()));
          final cacheComplete = _uiTranslationCatalog.every((key) =>
              map[key] != null && map[key]!.trim().isNotEmpty);
          if (cacheComplete) {
            if (mounted && _language == language) {
              setState(() => setKavelyntUiTranslations(Map<String, String>.from(map)));
            }
            return;
          }
        }
      } catch (_) {}
    }
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;
    try {
      final token = await user.getIdToken(true);
      final response = await http.post(
        Uri.parse('https://studymind-assistant-2026.kayumbagradel05.workers.dev/api/translate-ui'),
        headers: {'Content-Type': 'application/json', 'Authorization': 'Bearer $token'},
        body: jsonEncode({'language': language, 'strings': _uiTranslationCatalog}),
      ).timeout(const Duration(seconds: 110));
      Map<String, dynamic> data;
      try {
        final decoded = jsonDecode(response.body);
        data = decoded is Map<String, dynamic> ? decoded : <String, dynamic>{};
      } catch (_) {
        throw Exception('Réponse de traduction illisible.');
      }
      if (response.statusCode < 200 || response.statusCode >= 300) {
        throw Exception(data['error']?.toString() ?? 'Service de traduction indisponible.');
      }
      final translated = data['translations'];
      if (translated is! List || translated.length != _uiTranslationCatalog.length) {
        throw Exception('Le catalogue de traduction est incomplet.');
      }
      final map = <String, String>{};
      for (var i = 0; i < _uiTranslationCatalog.length; i++) {
        final value = translated[i]?.toString().trim() ?? '';
        if (value.isEmpty) throw Exception('Une traduction est manquante.');
        map[_uiTranslationCatalog[i]] = value;
      }
      await prefs.setString(cacheKey, jsonEncode(map));
      if (mounted && _language == language) setState(() => setKavelyntUiTranslations(map));
    } catch (error) {
      debugPrint('Kavelynt UI translation failed: $error');
      if (mounted && _language == language) {
        _messengerKey.currentState?.showSnackBar(SnackBar(content: KText('Traduction de l’interface impossible pour le moment : $error')));
      }
    }
  }

  void _changeAssistant(String identity, String style, [String? customName]) {
    setState(() {
      _assistantIdentity = identity;
      if (customName != null && customName.trim().isNotEmpty) _customAssistantName = customName.trim();
      _assistantName = identity == 'QUEEN' ? 'QUEEN' : identity == 'PERSONNALISÉ' ? _customAssistantName : 'KING';
      _assistantStyle = style;
    });
    _saveData();
  }


  String _weekKey(DateTime date) {
    final thursday = date.add(Duration(days: 4 - date.weekday));
    final year = thursday.year;
    final januaryFourth = DateTime(year, 1, 4);
    final firstMonday = januaryFourth.subtract(Duration(days: januaryFourth.weekday - 1));
    final week = thursday.difference(firstMonday).inDays ~/ 7 + 1;
    return '$year-W${week.toString().padLeft(2, '0')}';
  }

  Future<void> _generateAiQuests() async {
    if (_questsLoading || _courses.isEmpty) return;
    final currentWeek = _weekKey(DateTime.now());
    if (_questGenerationWeek != currentWeek) {
      _questGenerationWeek = currentWeek;
      _questGenerationsThisWeek = 0;
    }
    if (!_isFounder && _questGenerationsThisWeek >= 3) {
      _messengerKey.currentState?.showSnackBar(const SnackBar(content: KText('Limite atteinte : 3 générations de quêtes IA par semaine.')));
      await _saveData();
      return;
    }
    final eligibleCourses = _courses.where((course) => course.content.trim().length >= 20).toList();
    final source = eligibleCourses
        .map((course) => 'MATIÈRE EXACTE: ${course.name}\nCONTENU DU COURS:\n${course.content}')
        .join('\n\n---\n\n')
        .trim();
    if (source.length < 20) {
      _messengerKey.currentState?.showSnackBar(const SnackBar(content: KText('Ajoute le contenu de tes cours pour générer des quêtes.')));
      return;
    }
    setState(() => _questsLoading = true);
    try {
      final raw = await _generateStudyContent(
        task: 'quests',
        course: Course(name: 'Quêtes liées aux matières', detail: 'Quêtes Kavelynt', icon: Icons.assignment, content: source),
        courseNames: eligibleCourses.map((course) => course.name).toList(),
      );
      final cleaned = raw.replaceFirst(RegExp(r'^\s*\x60\x60\x60(?:json)?\s*'), '').replaceFirst(RegExp(r'\s*\x60\x60\x60\s*$'), '').trim();
      final decoded = jsonDecode(cleaned);
      final dynamic quests = decoded is Map<String, dynamic> ? decoded['quests'] : decoded;
      if (quests is! List) throw Exception('Format de quêtes invalide.');
      final generationId = DateTime.now().microsecondsSinceEpoch;
      final items = <Map<String,String>>[];
      for (final quest in quests.whereType<Map>()) {
        final title = quest['title']?.toString() ?? 'Mission Kavelynt';
        final parsedReward = int.tryParse(quest['reward']?.toString() ?? '') ?? 5;
        final requestedCourse = quest['course']?.toString().trim() ?? '';
        final matchingCourse = eligibleCourses.where((item) => item.name.trim().toLowerCase() == requestedCourse.toLowerCase());
        if (matchingCourse.isEmpty) continue;
        items.add({
          'id': 'quest-$generationId-${items.length}',
          'title': title,
          'description': quest['description']?.toString() ?? '',
          'course': matchingCourse.first.name,
          'type': quest['type']?.toString() ?? 'Principale',
          'reward': parsedReward.clamp(1, 20).toString(),
        });
      }
      if (items.length < 2) throw Exception('Le modèle a renvoyé trop peu de quêtes.');
      if (!mounted) return;
      setState(() {
        _aiQuests = items;
        _questCycle = DateTime.now().toUtc().toIso8601String();
        _completedQuestIds = <String>{};
        _questGenerationWeek = currentWeek;
        if (!_isFounder) _questGenerationsThisWeek += 1;
      });
      await _saveData();
    } catch (error) {
      if (mounted) _messengerKey.currentState?.showSnackBar(SnackBar(content: KText('Quêtes IA : $error')));
    } finally {
      if (mounted) setState(() => _questsLoading = false);
    }
  }

  Future<void> _ensureAiQuests() async {
    final date = DateTime.tryParse(_questCycle);
    final expired = date == null || DateTime.now().toUtc().difference(date).inDays >= 14;
    if ((_aiQuests.isEmpty || expired) && (_isFounder || _questGenerationsThisWeek < 3)) {
      await _generateAiQuests();
    }
  }

  Future<void> _verifyAiQuest(Map<String, String> quest) async {
    final id = quest['id'] ?? '';
    if (id.isEmpty || _completedQuestIds.contains(id) || _courses.isEmpty) return;
    final answerController = TextEditingController();
    bool checking = false;
    String feedback = '';
    await showDialog<void>(
      context: _navigatorKey.currentContext!,
      builder: (dialogContext) => StatefulBuilder(
        builder: (dialogContext, setDialogState) => AlertDialog(
          title: KText(quest['title'] ?? 'Quête IA'),
          content: SingleChildScrollView(child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
            KText(quest['description'] ?? ''),
            const SizedBox(height: 10),
            KText('Matière : ${quest['course'] ?? 'Cours'}', style: const TextStyle(color: systemBlue)),
            const SizedBox(height: 12),
            TextField(controller: answerController, maxLines: 5, enabled: !checking, onChanged: (_) => setDialogState(() {}), decoration: InputDecoration(border: OutlineInputBorder(), hintText: _uiText('Explique ce que tu as fait ou réponds à la consigne…'))),
            if (feedback.isNotEmpty) ...[const SizedBox(height: 10), KText(feedback, style: const TextStyle(color: Colors.orangeAccent))],
            if (checking) const Padding(padding: EdgeInsets.only(top: 10), child: LinearProgressIndicator()),
          ])),
          actions: [
            TextButton(onPressed: checking ? null : () => Navigator.pop(dialogContext), child: const KText('Fermer')),
            FilledButton(
              onPressed: checking || answerController.text.trim().length < 12 ? null : () async {
                setDialogState(() { checking = true; feedback = 'KING vérifie ta réalisation…'; });
                try {
                  final courseName = (quest['course'] ?? '').trim().toLowerCase();
                  final matching = _courses.where((c) => c.name.trim().toLowerCase() == courseName);
                  if (matching.isEmpty) {
                    throw Exception('La matière associée à cette quête est introuvable. Actualise les quêtes puis réessaie.');
                  }
                  final sourceCourse = matching.first;
                  // A quest can refer to material stored in chapters or sub-points,
                  // not only to the top-level course text.
                  final courseParts = <String>[sourceCourse.content];
                  for (final chapter in sourceCourse.chapters) {
                    courseParts.add('CHAPITRE : ${chapter.name}');
                    courseParts.add(chapter.content);
                    for (final point in chapter.subPoints) {
                      courseParts.add('SOUS-POINT : ${point.name}');
                      courseParts.add(point.content);
                    }
                  }
                  final completeCourseContent = courseParts
                      .where((part) => part.trim().isNotEmpty)
                      .join('\\n\\n');
                  if (completeCourseContent.trim().length < 20) {
                    throw Exception('Ajoute le contenu du cours ou de ses chapitres avant de soumettre cette quête.');
                  }
                  final course = Course(
                    name: sourceCourse.name,
                    detail: sourceCourse.detail,
                    icon: sourceCourse.icon,
                    content: completeCourseContent,
                    chapters: sourceCourse.chapters,
                  );
                  final verdict = await _generateStudyContent(
                    task: 'quest_validation',
                    course: course,
                    answer: 'TYPE DE QUÊTE : ${quest['type'] ?? 'Quête'}\\nTITRE DE LA QUÊTE : ${quest['title']}\\nOBJECTIF : ${quest['description']}\\nRÉPONSE / PREUVE FOURNIE PAR L’ÉLÈVE : ${answerController.text.trim()}',
                  );
                  final valid = _hasPositiveAiVerdict(verdict);
                  if (!valid) {
                    setDialogState(() { checking = false; feedback = verdict; });
                    return;
                  }
                  if (mounted && !_completedQuestIds.contains(id)) {
                    setState(() => _completedQuestIds.add(id));
                    await _saveData();
                    _award(int.tryParse(quest['reward'] ?? '5') ?? 5, 'Quête accomplie');
                  }
                  if (dialogContext.mounted) Navigator.pop(dialogContext);
                } catch (error) {
                  setDialogState(() { checking = false; feedback = 'Validation impossible : $error'; });
                }
              },
              child: const KText('Soumettre pour vérification'),
            ),
          ],
        ),
      ),
    );
    answerController.dispose();
  }

  Future<void> _openCourseSecretQuest(Course course) async {
    final alreadyDone = _completedSecretCourseNames.contains(course.name);
    await _navigatorKey.currentState!.push(MaterialPageRoute(
      builder: (_) => CourseSecretQuestPage(
        course: course,
        alreadyCompleted: alreadyDone,
        onCompleted: () {
          if (_completedSecretCourseNames.contains(course.name)) return;
          setState(() => _completedSecretCourseNames.add(course.name));
          _saveData();
          _award(2, 'Quête secrète de ${course.name} terminée');
        },
      ),
    ));
  }

  Future<void> _deleteCourses(List<Course> selected) async {
    if (selected.isEmpty) return;
    final names = selected.map((c) => c.name).toSet();
    setState(() {
      _courses.removeWhere((c) => names.contains(c.name));
      _completedSecretCourseNames.removeAll(names);
    });
    await _saveData();
    if (mounted) _messengerKey.currentState?.showSnackBar(SnackBar(content: KText('${names.length} matière(s) supprimée(s).')));
  }


  void _addCourse() {
    final nameController = TextEditingController();
    final contentController = TextEditingController();
    showDialog(
      context: _navigatorKey.currentContext!,
      builder: (ctx) => AlertDialog(
        title: const KText('Créer une matière'),
        content: SizedBox(width: double.maxFinite, child: SingleChildScrollView(child: Column(mainAxisSize: MainAxisSize.min, children: [
          TextField(controller: nameController, autofocus: true, decoration: InputDecoration(labelText: _uiText('Nom de la matière'), hintText: _uiText('Ex. : Comptabilité générale'))),
          const SizedBox(height: 12),
          TextField(controller: contentController, minLines: 3, maxLines: 7, decoration: InputDecoration(labelText: _uiText('Contenu du cours (facultatif)'), hintText: _uiText('Colle ici ton cours pour permettre à KING de créer des fiches et exercices IA.'), border: OutlineInputBorder())),
        ]))),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const KText('Annuler')),
          FilledButton(
            onPressed: () async {
              final name = nameController.text.trim();              if (name.isEmpty) {
                ScaffoldMessenger.of(ctx).showSnackBar(
                  const SnackBar(content: KText('Donne un nom à cette matière.')),
                );
                return;
              }
              final normalized = name.toLowerCase();
              if (_courses.any((course) => course.name.trim().toLowerCase() == normalized)) {
                ScaffoldMessenger.of(ctx).showSnackBar(
                  const SnackBar(content: KText('Cette matière existe déjà.')),
                );
                return;
              }
              final content = contentController.text.trim();
              final course = Course(
                name: name,
                detail: content.isEmpty
                    ? 'Nouvel espace de cours'
                    : 'Cours ajouté • ${content.length} caractères',
                icon: Icons.auto_stories,
                content: content,
              );
              setState(() => _courses.add(course));
              Navigator.pop(ctx);
              try {
                await _saveData();
                if (mounted) {
                  _messengerKey.currentState!.showSnackBar(
                    SnackBar(content: KText('Matière « $name » créée et enregistrée.')),
                  );
                }
              } catch (error) {
                if (mounted) {
                  _messengerKey.currentState!.showSnackBar(
                    SnackBar(content: KText('Matière créée sur cet appareil ; synchronisation à réessayer : $error')),
                  );
                }
              }
            },
            child: const KText('Créer'),
          ),
        ],
      ),
    ).then((_) { nameController.dispose(); contentController.dispose(); });
  }
  Future<void> _takeCoursePhoto() async {
    try {
      final source = await showModalBottomSheet<ImageSource>(
        context: _navigatorKey.currentContext!,
        builder: (ctx) => SafeArea(child: Column(mainAxisSize: MainAxisSize.min, children: [
          ListTile(leading: const Icon(Icons.photo_library_outlined), title: const KText('Choisir plusieurs photos dans la galerie'), onTap: () => Navigator.pop(ctx, ImageSource.gallery)),
          ListTile(leading: const Icon(Icons.camera_alt_outlined), title: const KText('Photographier plusieurs pages'), onTap: () => Navigator.pop(ctx, ImageSource.camera)),
        ])),
      );
      if (source == null) return;
      final picker = ImagePicker();
      final List<XFile> photos = [];
      if (source == ImageSource.gallery) {
        photos.addAll(await picker.pickMultiImage(imageQuality: 82, maxWidth: 2200));
      } else {
        while (photos.length < 12) {
          final photo = await picker.pickImage(source: ImageSource.camera, imageQuality: 82, maxWidth: 2200);
          if (photo == null) break;
          photos.add(photo);
          if (photos.length >= 12) break;
          final addAnother = await showDialog<bool>(
            context: _navigatorKey.currentContext!,
            builder: (ctx) => AlertDialog(
              title: KText('Page ${photos.length} ajoutée'),
              content: const KText('Veux-tu photographier une autre page du même cours ?'),
              actions: [
                TextButton(onPressed: () => Navigator.pop(ctx, false), child: const KText('Terminer')),
                FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const KText('Ajouter une page')),
              ],
            ),
          );
          if (addAnother != true) break;
        }
      }
      if (photos.isEmpty) return;
      if (photos.length > 12) throw Exception('Sélectionne au maximum 12 pages à la fois.');
      final user = FirebaseAuth.instance.currentUser;
      if (user == null) throw Exception('Connecte-toi à ton compte Firebase.');
      final token = await user.getIdToken(true);
      final extractedPages = <String>[];
      String title = 'Cours photographié';
      for (var index = 0; index < photos.length; index++) {
        final photo = photos[index];
        final bytes = await photo.readAsBytes();
        if (bytes.isEmpty || bytes.length > 8 * 1024 * 1024) {
          throw Exception('La photo ${index + 1} doit faire moins de 8 Mo. Réduis sa résolution puis réessaie.');
        }
        final response = await http.post(
          Uri.parse('https://studymind-assistant-2026.kayumbagradel05.workers.dev/api/generate'),
          headers: {'Content-Type': 'application/json', 'Authorization': 'Bearer $token'},
          body: jsonEncode({'task': 'extract_course', 'course': 'Cours photographié', 'imageBase64': base64Encode(bytes), 'mimeType': photo.mimeType ?? 'image/jpeg'}),
        ).timeout(const Duration(seconds: 100));
        Map<String, dynamic> data;
        try {
          final decoded = jsonDecode(response.body);
          data = decoded is Map<String, dynamic> ? decoded : <String, dynamic>{};
        } catch (_) {
          throw Exception('La page ${index + 1} a renvoyé une réponse illisible.');
        }
        if (response.statusCode < 200 || response.statusCode >= 300) {
          throw Exception(data['error']?.toString() ?? 'Extraction de la page ${index + 1} impossible (HTTP ${response.statusCode}).');
        }
        final extracted = data['content']?.toString().trim() ?? '';
        if (extracted.length < 20) throw Exception('La page ${index + 1} est trop floue ou illisible. Reprends-la avec une bonne lumière.');
        final lines = extracted.split('\n');
        if (index == 0) {
          final firstLine = lines.isNotEmpty ? lines.first.trim() : '';
          if (firstLine.toUpperCase().startsWith('TITRE:')) title = firstLine.substring(6).trim();
          extractedPages.add(index == 0 && title != 'Cours photographié' ? lines.skip(1).join('\n').trim() : extracted);
        } else {
          extractedPages.add('PAGE ${index + 1}\n$extracted');
        }
      }
      if (title.trim().isEmpty) title = 'Cours photographié';
      if (_courses.any((c) => c.name.trim().toLowerCase() == title.toLowerCase())) {
        throw Exception('Une matière portant ce nom existe déjà.');
      }
      final content = extractedPages.where((page) => page.trim().isNotEmpty).join('\n\n');
      if (content.length < 30) throw Exception('Le texte extrait est trop court pour créer une matière.');
      final course = Course(name: title, detail: '${photos.length} page(s) photographiée(s) • ${content.length} caractères', icon: Icons.camera_alt_outlined, content: content);
      setState(() => _courses.add(course));
      await _saveData();
      if (!mounted) return;
      _messengerKey.currentState?.showSnackBar(SnackBar(content: KText('Matière « $title » créée à partir de ${photos.length} page(s).')));
      _showSummary(course);
    } catch (error) {
      if (!mounted) return;
      _messengerKey.currentState?.showSnackBar(SnackBar(content: KText('Import des photos impossible : $error')));
    }
  }

  Future<Map<String, String>> _generateWorksheetData({required Course course, required String difficulty, required int questionCount}) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) throw Exception('Connecte-toi à ton compte Firebase.');
    if (course.content.trim().length < 20) throw Exception('Ajoute le contenu du chapitre avant de créer une feuille PDF.');
    final token = await user.getIdToken(true);
    final response = await http.post(
      Uri.parse('https://studymind-assistant-2026.kayumbagradel05.workers.dev/api/generate'),
      headers: {'Content-Type': 'application/json', 'Authorization': 'Bearer $token'},
      body: jsonEncode({'task': 'worksheet', 'course': course.name, 'text': course.content, 'difficulty': difficulty, 'questionCount': questionCount, 'language': _language}),
    ).timeout(const Duration(seconds: 120));
    Map<String, dynamic> data;
    try {
      final decoded = jsonDecode(response.body);
      data = decoded is Map<String, dynamic> ? decoded : <String, dynamic>{};
    } catch (_) {
      throw Exception('Réponse IA illisible (HTTP ${response.statusCode}).');
    }
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw Exception(data['error']?.toString() ?? 'Service IA indisponible (HTTP ${response.statusCode}).');
    }
    final questions = data['content']?.toString().trim() ?? '';
    final answerKey = data['answerKey']?.toString().trim() ?? '';
    if (questions.length < 30 || answerKey.length < 10) {
      throw Exception('Les questions et le corrigé n’ont pas été séparés correctement. Réessaie.');
    }
    return {'content': questions, 'answerKey': answerKey};
  }

  Future<String> _saveWorksheetAnswerKey(Course course, String answerKey) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) throw Exception('Connexion requise pour enregistrer le corrigé privé.');
    final id = 'worksheet-${DateTime.now().microsecondsSinceEpoch}';
    await FirebaseFirestore.instance.collection('users').doc(user.uid).collection('worksheetAnswerKeys').doc(id).set({
      'course': course.name,
      'answerKey': answerKey,
      'createdAt': FieldValue.serverTimestamp(),
    });
    return id;
  }

  Future<void> _generateExerciseWorksheet(Course course) async {
    if (course.content.trim().length < 20) {
      _messengerKey.currentState?.showSnackBar(const SnackBar(content: KText('Ajoute le contenu du cours avant de créer une feuille d’exercices.')));
      return;
    }
    String difficulty = 'Moyen';
    int questionCount = 10;
    final options = await showDialog<bool>(
      context: _navigatorKey.currentContext!,
      builder: (ctx) => StatefulBuilder(builder: (ctx, setDialogState) => AlertDialog(
        title: const KText('Personnaliser la feuille PDF'),
        content: Column(mainAxisSize: MainAxisSize.min, children: [
          DropdownButtonFormField<String>(
            value: difficulty,
            decoration: InputDecoration(labelText: _uiText('Niveau de difficulté')),
            items: const ['Facile', 'Moyen', 'Difficile', 'Progressif'].map((v) => DropdownMenuItem(value: v, child: KText(v))).toList(),
            onChanged: (v) { if (v != null) setDialogState(() => difficulty = v); },
          ),
          const SizedBox(height: 12),
          DropdownButtonFormField<int>(
            value: questionCount,
            decoration: InputDecoration(labelText: _uiText('Nombre de questions')),
            items: const [5, 10, 15, 20].map((v) => DropdownMenuItem(value: v, child: KText('$v questions'))).toList(),
            onChanged: (v) { if (v != null) setDialogState(() => questionCount = v); },
          ),
        ]),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const KText('Annuler')),
          FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const KText('Générer')),
        ],
      )),
    );
    if (options != true) return;
    showDialog(context: _navigatorKey.currentContext!, barrierDismissible: false, builder: (_) => const AlertDialog(content: Row(children: [CircularProgressIndicator(), SizedBox(width: 14), Expanded(child: KText('KING prépare ta feuille d’exercices…'))])));
    try {
      final worksheet = await _generateWorksheetData(course: course, difficulty: difficulty, questionCount: questionCount);
      final content = worksheet['content']!;
      await _saveWorksheetAnswerKey(course, worksheet['answerKey']!);
      try { await _saveStudyArtifact('worksheet', course, content); } catch (e) { debugPrint('Worksheet archive failed: $e'); }
      if (!mounted) return;
      _navigatorKey.currentState?.pop();
      final document = PdfDocument();
      try {
        final page = document.pages.add();
        final printable = 'Kavelynt • ${course.name}\nFEUILLE D’EXERCICES\nDifficulté : $difficulty • $questionCount questions\n\n$content\n\nNom : __________________________    Date : ______________';
        PdfTextElement(text: printable, font: PdfStandardFont(PdfFontFamily.helvetica, 11)).draw(
          page: page,
          bounds: Rect.fromLTWH(36, 36, page.getClientSize().width - 72, page.getClientSize().height - 72),
          format: PdfLayoutFormat(layoutType: PdfLayoutType.paginate),
        );
        final bytes = Uint8List.fromList(await document.save());
        final safeName = course.name.replaceAll(RegExp(r'[^a-zA-Z0-9_-]+'), '_');
        if (!mounted) return;
        showDialog<void>(
          context: _navigatorKey.currentContext!,
          builder: (ctx) => AlertDialog(
            title: const KText('Ta feuille PDF est prête'),
            content: KText('$questionCount questions • $difficulty\nTu peux enregistrer le PDF sur ton appareil ou l’imprimer.'),
            actions: [
              TextButton(onPressed: () {
                Navigator.pop(ctx);
                _navigatorKey.currentState?.push(MaterialPageRoute(builder: (_) => WorksheetSubmissionPage(
                  course: course,
                  answerKey: worksheet['answerKey']!,
                  language: _language,
                )));
              }, child: const KText('Corriger mes réponses en photos')),
              TextButton(onPressed: () async {
                try {
                  await FileSaver.instance.saveAs(name: 'Kavelynt-$safeName', bytes: bytes, ext: 'pdf', mimeType: MimeType.pdf);
                  _messengerKey.currentState?.showSnackBar(const SnackBar(content: KText('PDF enregistré. Tu peux ensuite envoyer tes réponses en photos ou vidéo depuis cette fenêtre.')));
                } catch (error) {
                  if (ctx.mounted) ScaffoldMessenger.of(ctx).showSnackBar(SnackBar(content: KText('Téléchargement impossible : $error')));
                }
              }, child: const KText('Télécharger PDF')),
              FilledButton(onPressed: () async {
                await Printing.layoutPdf(name: 'Kavelynt-$safeName.pdf', onLayout: (_) async => bytes);
              }, child: const KText('Imprimer')),
            ],
          ),
        );
      } finally {
        document.dispose();
      }
    } catch (error) {
      if (!mounted) return;
      _navigatorKey.currentState?.pop();
      _messengerKey.currentState?.showSnackBar(SnackBar(content: KText('Feuille d’exercices impossible : $error')));
    }
  }

  void _toggleChapterComplete(Course course, StudyChapter chapter) {
    setState(() {
      chapter.completed = !chapter.completed;
      for (final point in chapter.subPoints) { point.completed = chapter.completed; }
    });
    _saveData();
  }

  void _toggleSubPointComplete(Course course, StudyChapter chapter, StudySubPoint point) {
    setState(() {
      point.completed = !point.completed;
      chapter.completed = chapter.subPoints.isNotEmpty && chapter.subPoints.every((item) => item.completed);
    });
    _saveData();
  }

  Future<void> _addChapter(Course course) async {
    if (!_isFounder && course.chapters.length >= 5) {
      _messengerKey.currentState?.showSnackBar(const SnackBar(content: KText('Limite atteinte : 5 chapitres maximum par matière.')));
      return;
    }
    final name = TextEditingController();
    final content = TextEditingController();
    final result = await showDialog<bool>(context: _navigatorKey.currentContext!, builder: (ctx) => AlertDialog(
      title: KText('Ajouter un chapitre • ${course.name}'),
      content: SizedBox(width: double.maxFinite, child: Column(mainAxisSize: MainAxisSize.min, children: [
        TextField(controller: name, decoration: InputDecoration(labelText: _uiText('Nom du chapitre'))),
        const SizedBox(height: 10),
        TextField(controller: content, minLines: 2, maxLines: 5, decoration: InputDecoration(labelText: _uiText('Contenu du chapitre (facultatif)'))),
      ])),
      actions: [
        TextButton(onPressed: () => Navigator.pop(ctx, false), child: const KText('Annuler')),
        FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const KText('Ajouter')),
      ],
    ));
    if (result == true && name.text.trim().isNotEmpty) {
      setState(() => course.chapters.add(StudyChapter(name: name.text.trim(), content: content.text.trim())));
      await _saveData();
    }
    name.dispose(); content.dispose();
  }

  Future<void> _addSubPoint(Course course, StudyChapter chapter) async {
    if (!_isFounder && chapter.subPoints.length >= 7) {
      _messengerKey.currentState?.showSnackBar(const SnackBar(content: KText('Limite atteinte : 7 sous-points maximum par chapitre.')));
      return;
    }
    final name = TextEditingController();
    final content = TextEditingController();
    final result = await showDialog<bool>(context: _navigatorKey.currentContext!, builder: (ctx) => AlertDialog(
      title: KText('Ajouter un sous-point • ${chapter.name}'),
      content: SizedBox(width: double.maxFinite, child: Column(mainAxisSize: MainAxisSize.min, children: [
        TextField(controller: name, decoration: InputDecoration(labelText: _uiText('Nom du sous-point'))),
        const SizedBox(height: 10),
        TextField(controller: content, minLines: 2, maxLines: 5, decoration: InputDecoration(labelText: _uiText('Contenu du sous-point (facultatif)'))),
      ])),
      actions: [
        TextButton(onPressed: () => Navigator.pop(ctx, false), child: const KText('Annuler')),
        FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const KText('Ajouter')),
      ],
    ));
    if (result == true && name.text.trim().isNotEmpty) {
      setState(() => chapter.subPoints.add(StudySubPoint(name: name.text.trim(), content: content.text.trim())));
      await _saveData();
    }
    name.dispose(); content.dispose();
  }

  Future<void> _importCourse() async {
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['pdf', 'txt', 'md'],
        withData: true,
      );
      if (result == null || result.files.isEmpty) return;
      final file = result.files.single;
      final bytes = file.bytes ?? (file.path != null ? await readLocalFileBytes(file.path!) : null);
      if (bytes == null) throw Exception('Fichier inaccessible.');
      String extracted;
      final extension = (file.extension ?? '').toLowerCase();
      if (extension == 'pdf') {
        final document = PdfDocument(inputBytes: bytes);
        try {
          extracted = PdfTextExtractor(document).extractText();
        } finally {
          document.dispose();
        }
      } else {
        extracted = utf8.decode(bytes, allowMalformed: true);
      }
      if (extracted.trim().isEmpty) {
        throw Exception('Aucun texte détecté. Pour un PDF scanné ou une photo, une fonction OCR sera nécessaire.');
      }
      final title = file.name.replaceAll(RegExp(r'\.(pdf|txt|md)$', caseSensitive: false), '');
      final course = Course(
        name: title.isEmpty ? 'Cours importé' : title,
        detail: 'Document importé • ${extracted.length} caractères',
        icon: Icons.description_outlined,
        content: extracted,
      );
      setState(() => _courses.add(course));
      await _saveData();
      if (!mounted) return;
      _messengerKey.currentState!.showSnackBar(const SnackBar(content: KText('Cours importé et enregistré sur cet appareil.')));
      _showSummary(course);
    } catch (error) {
      if (!mounted) return;
      _messengerKey.currentState!.showSnackBar(SnackBar(content: KText('Import impossible : $error')));
    }
  }

  Future<void> _showSummary(Course course) async {
    if (course.content.trim().length < 20) {
      _comingSoon(_navigatorKey.currentContext!, 'Ajoute le contenu de cette matière avec Importer un cours pour créer une fiche IA.');
      return;
    }
    showDialog(context: _navigatorKey.currentContext!, barrierDismissible: false, builder: (ctx) => const AlertDialog(content: Row(children: [CircularProgressIndicator(), SizedBox(width: 16), Expanded(child: KText('KING prépare ta fiche de révision…'))])));
    try {
      final generated = await _generateStudyContent(task: 'revision', course: course);
      // L'affichage ne dépend pas des règles Firestore : conserver la fiche même
      // si son archivage cloud échoue.
      try { await _saveStudyArtifact('revision', course, generated); }
      catch (saveError) { debugPrint('Kavelynt fiche non archivée : $saveError'); }
      if (!mounted) return;
      _navigatorKey.currentState?.pop();
      showDialog(context: _navigatorKey.currentContext!, builder: (ctx) => AlertDialog(title: KText('Fiche IA • ${course.name}'), content: SizedBox(width: double.maxFinite, child: SingleChildScrollView(child: SelectableText(generated))), actions: [TextButton(onPressed: () { Navigator.pop(ctx); _navigatorKey.currentState?.push(MaterialPageRoute(builder: (_) => const StudyArtifactArchivePage())); }, child: const KText('Mes documents')), TextButton(onPressed: () => Navigator.pop(ctx), child: const KText('Fermer'))]));
    } catch (error) {
      if (!mounted) return;
      _navigatorKey.currentState?.pop();
      _messengerKey.currentState!.showSnackBar(SnackBar(content: KText('Création de fiche impossible : $error')));
    }
  }
  Course _makeNodeCourse(Course parent, String nodeName, String content) => Course(
    name: '${parent.name} • $nodeName',
    detail: 'Contenu ciblé : $nodeName',
    icon: parent.icon,
    content: content.trim(),
  );

  void _showNodeRevision(Course parent, String nodeName, String content) {
    if (content.trim().length < 20) {
      _messengerKey.currentState?.showSnackBar(const SnackBar(content: KText('Ajoute le contenu de ce chapitre ou sous-point avant de générer sa fiche.')));
      return;
    }
    _showSummary(_makeNodeCourse(parent, nodeName, content));
  }

  void _openNodeExercise(Course parent, String nodeName, String content) {
    if (content.trim().length < 20) {
      _messengerKey.currentState?.showSnackBar(const SnackBar(content: KText('Ajoute le contenu de ce chapitre ou sous-point avant de générer un exercice.')));
      return;
    }
    _openExercise(_makeNodeCourse(parent, nodeName, content));
  }

  void _generateNodeWorksheet(Course parent, String nodeName, String content) {
    if (content.trim().length < 20) {
      _messengerKey.currentState?.showSnackBar(const SnackBar(content: KText('Ajoute le contenu de ce chapitre ou sous-point avant de créer un PDF.')));
      return;
    }
    _generateExerciseWorksheet(_makeNodeCourse(parent, nodeName, content));
  }

  void _openExercise(Course course) {
    final exerciseId = course.name;
    Navigator.push(
      _navigatorKey.currentContext!,
      MaterialPageRoute(
        builder: (_) => ExercisePage(
          course: course,
          language: _language,
          alreadySubmitted: _completedExercises.contains(exerciseId),
          onAward: _award,
          onSubmitted: () {
            if (_completedExercises.contains(exerciseId)) return;
            setState(() => _completedExercises.add(exerciseId));
            _saveData();

            if (!_dailyQuestDone) {
              setState(() => _dailyQuestDone = true);
              _saveData();
              _award(1, 'Mission quotidienne terminée');
            }
          },
        ),
      ),
    );
  }
}


class StudySubPoint {
  StudySubPoint({required this.name, this.content = '', this.revisionSheetsCreated = 0, this.completed = false, List<String>? photoUrls})
      : photoUrls = photoUrls ?? [];
  final String name;
  final String content;
  int revisionSheetsCreated;
  bool completed;
  final List<String> photoUrls;
  Map<String, dynamic> toJson() => {'name': name, 'content': content, 'revisionSheetsCreated': revisionSheetsCreated, 'completed': completed, 'photoUrls': photoUrls};
  factory StudySubPoint.fromJson(Map<String, dynamic> json) => StudySubPoint(
    name: json['name']?.toString() ?? 'Sous-point',
    content: json['content']?.toString() ?? '',
    revisionSheetsCreated: (json['revisionSheetsCreated'] as num?)?.toInt() ?? 0,
    completed: json['completed'] as bool? ?? false,
    photoUrls: (json['photoUrls'] as List?)?.map((e) => e.toString()).toList(),
  );
}

class StudyChapter {
  StudyChapter({required this.name, this.content = '', List<StudySubPoint>? subPoints,
    this.revisionSheetsCreated = 0, this.exerciseGenerations = 0, this.pdfDownloads = 0, this.completed = false, List<String>? photoUrls})
      : subPoints = subPoints ?? [], photoUrls = photoUrls ?? [];
  final String name;
  final String content;
  final List<StudySubPoint> subPoints;
  int revisionSheetsCreated;
  int exerciseGenerations;
  int pdfDownloads;
  bool completed;
  double get progress => subPoints.isEmpty ? (completed ? 1.0 : 0.0) : subPoints.where((point) => point.completed).length / subPoints.length;
  final List<String> photoUrls;
  Map<String, dynamic> toJson() => {
    'name': name, 'content': content, 'subPoints': subPoints.map((e) => e.toJson()).toList(),
    'revisionSheetsCreated': revisionSheetsCreated, 'exerciseGenerations': exerciseGenerations,
    'pdfDownloads': pdfDownloads, 'completed': completed, 'photoUrls': photoUrls,
  };
  factory StudyChapter.fromJson(Map<String, dynamic> json) => StudyChapter(
    name: json['name']?.toString() ?? 'Chapitre',
    content: json['content']?.toString() ?? '',
    subPoints: (json['subPoints'] as List?)?.whereType<Map>().map((e) => StudySubPoint.fromJson(Map<String, dynamic>.from(e))).toList(),
    revisionSheetsCreated: (json['revisionSheetsCreated'] as num?)?.toInt() ?? 0,
    exerciseGenerations: (json['exerciseGenerations'] as num?)?.toInt() ?? 0,
    pdfDownloads: (json['pdfDownloads'] as num?)?.toInt() ?? 0,
    completed: json['completed'] as bool? ?? false,
    photoUrls: (json['photoUrls'] as List?)?.map((e) => e.toString()).toList(),
  );
}

class Course {
  Course({required this.name, required this.detail, required this.icon, this.content = '', List<StudyChapter>? chapters})
      : chapters = chapters ?? [];

  final String name;
  final String detail;
  final IconData icon;
  final String content;
  final List<StudyChapter> chapters;
  double get progress => chapters.isEmpty ? 0.0 : chapters.map((chapter) => chapter.progress).fold<double>(0.0, (sum, value) => sum + value) / chapters.length;

  Map<String, dynamic> toJson() => {
    'name': name, 'detail': detail, 'iconCodePoint': icon.codePoint,
    'fontFamily': icon.fontFamily, 'fontPackage': icon.fontPackage, 'content': content,
    'chapters': chapters.map((e) => e.toJson()).toList(),
  };

  factory Course.fromJson(Map<String, dynamic> json) => Course(
    name: json['name'] as String? ?? 'Matière',
    detail: json['detail'] as String? ?? '',
    content: json['content'] as String? ?? '',
    chapters: (json['chapters'] as List?)?.whereType<Map>().map((e) => StudyChapter.fromJson(Map<String, dynamic>.from(e))).toList(),
    icon: IconData(json['iconCodePoint'] as int? ?? Icons.auto_stories.codePoint,
      fontFamily: json['fontFamily'] as String? ?? 'MaterialIcons',
      fontPackage: json['fontPackage'] as String?),
  );
}

class _ProgressTreeIcon extends StatelessWidget {
  const _ProgressTreeIcon({required this.icon, required this.progress});
  final IconData icon;
  final double progress;

  @override
  Widget build(BuildContext context) {
    final value = progress.clamp(0.0, 1.0).toDouble();
    final percent = (value * 100).round();
    return SizedBox(width: 48, height: 48, child: Stack(alignment: Alignment.center, children: [
      SizedBox.expand(child: CircularProgressIndicator(value: value, strokeWidth: 3, backgroundColor: Colors.white12, valueColor: const AlwaysStoppedAnimation<Color>(systemBlue))),
      Column(mainAxisSize: MainAxisSize.min, children: [Icon(icon, size: 17, color: kavelyntGold), KText('${percent}%', style: const TextStyle(fontSize: 9, fontWeight: FontWeight.w900))]),
    ]));
  }
}

class _RankPromotionDialog extends StatefulWidget {
  const _RankPromotionDialog({required this.previousRank, required this.rank});

  final String previousRank;
  final String rank;

  @override
  State<_RankPromotionDialog> createState() => _RankPromotionDialogState();
}

class _RankPromotionDialogState extends State<_RankPromotionDialog>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1500),
  )..forward();

  Color get _accent {
    switch (widget.rank) {
      case 'SSS': return const Color(0xFFFFD76A);
      case 'SS': return const Color(0xFFCF9BFF);
      case 'S': return const Color(0xFFFFB65C);
      case 'A': return const Color(0xFF69D8FF);
      case 'B': return const Color(0xFF70E0B0);
      case 'C': return const Color(0xFF8DB7FF);
      case 'D': return const Color(0xFFB5C7D8);
      default: return const Color(0xFF72CFFF);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 24),
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, child) {
          final pulse = 0.88 + (_controller.value * 0.12);
          return Transform.scale(
            scale: pulse,
            child: Container(
              padding: const EdgeInsets.fromLTRB(24, 30, 24, 24),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(28),
                gradient: const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [Color(0xFF142C48), Color(0xFF071321), Color(0xFF102B45)],
                ),
                border: Border.all(color: _accent.withValues(alpha: 0.8), width: 1.8),
                boxShadow: [
                  BoxShadow(color: _accent.withValues(alpha: 0.32 * _controller.value), blurRadius: 38, spreadRadius: 5),
                ],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Opacity(
                    opacity: Curves.easeOut.transform(_controller.value.clamp(0.0, 1.0)),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        Icon(Icons.auto_awesome, color: _accent, size: 25),
                        Icon(Icons.stars_rounded, color: _accent, size: 38),
                        Icon(Icons.auto_awesome, color: _accent, size: 25),
                      ],
                    ),
                  ),
                  const SizedBox(height: 18),
                  KText('PROMOTION !', style: TextStyle(color: _accent, fontSize: 17, fontWeight: FontWeight.w900, letterSpacing: 3)),
                  const SizedBox(height: 8),
                  const KText('NOUVEAU RANG DÉBLOQUÉ', textAlign: TextAlign.center, style: TextStyle(color: Colors.white70, fontSize: 12, letterSpacing: 1.4, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 18),
                  KText(
                    widget.rank,
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 76,
                      height: 1,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 4,
                      shadows: [Shadow(color: _accent.withValues(alpha: 0.9), blurRadius: 28)],
                    ),
                  ),
                  const SizedBox(height: 12),
                  KText('Rang ${widget.previousRank}  →  ${widget.rank}', style: const TextStyle(color: Colors.white70, fontSize: 15, fontWeight: FontWeight.w600)),
                  const SizedBox(height: 22),
                  KText('Ton travail porte ses fruits.', textAlign: TextAlign.center, style: TextStyle(color: _accent, fontSize: 15, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 24),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton(
                      style: FilledButton.styleFrom(backgroundColor: _accent, foregroundColor: const Color(0xFF071321), padding: const EdgeInsets.symmetric(vertical: 14)),
                      onPressed: () => Navigator.of(context).pop(),
                      child: const KText('CONTINUER', style: TextStyle(fontWeight: FontWeight.w900, letterSpacing: 1)),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class _Dashboard extends StatelessWidget {
  const _Dashboard({required this.points, required this.rank, required this.nextRankAt, required this.courses, required this.onOpenCourses, required this.onOpenQuests});
  final int points, nextRankAt;
  final String rank;
  final List<Course> courses;
  final VoidCallback onOpenCourses, onOpenQuests;

  @override
  Widget build(BuildContext context) {
    final previous = _previousThreshold(points);
    final progress = points >= 5000 ? 1.0 : ((points - previous) / (nextRankAt - previous)).clamp(0.0, 1.0);
    final remaining = points >= 5000 ? 0 : nextRankAt - points;
    return Container(
      decoration: const BoxDecoration(gradient: LinearGradient(begin: Alignment.topCenter,end: Alignment.bottomCenter,colors:[Color(0xFF100522),Color(0xFF070311),Color(0xFF030109)])),
      child: Stack(children:[
        Positioned(top:20,right:-60,child:_orb(200,kavelyntPurple)),
        Positioned(top:360,left:-70,child:_orb(190,const Color(0xFF5B16D6))),
        ListView(padding:const EdgeInsets.fromLTRB(18,14,18,30),children:[
          Row(children:[
            Container(width:48,height:48,decoration:BoxDecoration(borderRadius:BorderRadius.circular(15),gradient:const LinearGradient(colors:[Color(0xFF4A00C8),Color(0xFFB000FF)]),boxShadow:[BoxShadow(color:kavelyntPurple.withOpacity(.5),blurRadius:20)]),child:const Icon(Icons.auto_awesome,color:Colors.white,size:29)),
            const SizedBox(width:12),
            const Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[KText('Kavelynt',style:TextStyle(fontSize:22,fontWeight:FontWeight.w900,color:Colors.white)),KText('Apprendre • Réviser • Réussir',style:TextStyle(color:Color(0xFFB98BFF),fontSize:11,fontWeight:FontWeight.w600))])),
            _pill(Icons.workspace_premium,'Rang $rank',kavelyntPurple),
            const SizedBox(width:6),
            _pill(Icons.star_rounded,'$points XP',kavelyntGold),
          ]),
          const SizedBox(height:22),
          Container(padding:const EdgeInsets.all(20),decoration:BoxDecoration(borderRadius:BorderRadius.circular(28),gradient:const LinearGradient(begin:Alignment.topLeft,end:Alignment.bottomRight,colors:[Color(0xFF241044),Color(0xFF10051F),Color(0xFF090313)]),border:Border.all(color:kavelyntPurple.withOpacity(.8)),boxShadow:[BoxShadow(color:kavelyntPurple.withOpacity(.22),blurRadius:28),BoxShadow(color:kavelyntGold.withOpacity(.08),blurRadius:35)]),
            child:Column(children:[
              Row(children:[
                Container(width:62,height:62,decoration:BoxDecoration(shape:BoxShape.circle,color:kavelyntPurple.withOpacity(.18),border:Border.all(color:kavelyntGold,width:1.5)),child:const Icon(Icons.workspace_premium,color:kavelyntGold,size:36)),
                const SizedBox(width:14),
                Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
                  const KText('TON RANG ACTUEL',style:TextStyle(color:Color(0xFFC49AFF),fontSize:11,letterSpacing:1.5,fontWeight:FontWeight.bold)),
                  KText('Rang $rank',style:const TextStyle(color:Colors.white,fontSize:23,fontWeight:FontWeight.w900)),
                  KText(points>=5000?'Rang maximal atteint':'Encore $remaining XP pour progresser',style:const TextStyle(color:Color(0xFFBDA8D7),fontSize:11)),
                ])),
                const Icon(Icons.auto_awesome,color:kavelyntGold,size:30),
              ]),
              const SizedBox(height:20),
              Container(width:116,height:116,decoration:BoxDecoration(shape:BoxShape.circle,gradient:const LinearGradient(colors:[Color(0xFFFFE28A),Color(0xFFFFA900),Color(0xFFB95B00)]),border:Border.all(color:const Color(0xFFFFF0B8),width:2),boxShadow:[BoxShadow(color:kavelyntGold.withOpacity(.65),blurRadius:28,spreadRadius:3),BoxShadow(color:kavelyntPurple.withOpacity(.7),blurRadius:35,spreadRadius:8)]),child:Center(child:KText(rank,style:const TextStyle(color:Color(0xFF35104F),fontSize:58,fontWeight:FontWeight.w900,shadows:[Shadow(color:Colors.white54,blurRadius:8)])))),
              const SizedBox(height:12),
              const KText('TON RANG • TON ASCENSION',style:TextStyle(color:kavelyntGold,fontSize:12,fontWeight:FontWeight.w900,letterSpacing:1.8)),
              const SizedBox(height:18),
              ClipRRect(borderRadius:BorderRadius.circular(30),child:Stack(children:[
                Container(height:13,color:Colors.white.withOpacity(.09)),
                FractionallySizedBox(widthFactor:progress,child:Container(height:13,decoration:const BoxDecoration(gradient:LinearGradient(colors:[Color(0xFF8B2CFF),Color(0xFFE04DFF),Color(0xFFFFC83D)])))),
              ])),
              const SizedBox(height:8),
              Row(mainAxisAlignment:MainAxisAlignment.spaceBetween,children:[KText('$points XP',style:const TextStyle(color:Color(0xFFE6D5FF),fontSize:12,fontWeight:FontWeight.bold)),KText(points>=5000?'MAX':'$nextRankAt XP',style:const TextStyle(color:kavelyntGold,fontSize:12,fontWeight:FontWeight.bold))]),
              const SizedBox(height:17),
              Container(padding:const EdgeInsets.symmetric(horizontal:14,vertical:11),decoration:BoxDecoration(color:const Color(0xFF170A2B),borderRadius:BorderRadius.circular(16),border:Border.all(color:kavelyntGold.withOpacity(.8))),child:Row(mainAxisAlignment:MainAxisAlignment.center,children:[const Icon(Icons.bolt,color:kavelyntGold,size:20),const SizedBox(width:7),KText(points>=5000?'RANG SUPRÊME ATTEINT':'PROCHAIN OBJECTIF : $nextRankAt XP',style:const TextStyle(color:kavelyntGold,fontSize:11,fontWeight:FontWeight.w900,letterSpacing:.6))])),
            ]),
          ),
          const SizedBox(height:18),
          Row(children:[
            Expanded(child:_stat(Icons.menu_book_rounded,'${courses.length}','Matières',const Color(0xFFB76BFF))),
            const SizedBox(width:9),
            Expanded(child:_stat(Icons.star_rounded,'$points','XP gagnés',kavelyntGold)),
            const SizedBox(width:9),
            Expanded(child:_stat(Icons.local_fire_department_rounded,'∞','Progression',const Color(0xFFFF8B5B))),
          ]),
          const SizedBox(height:22),
          const KText('TON PARCOURS',style:TextStyle(color:Color(0xFFC49AFF),fontSize:12,fontWeight:FontWeight.w900,letterSpacing:1.8)),
          const SizedBox(height:12),
          Row(children:[
            Expanded(child:_feature(Icons.menu_book_rounded,'Mes cours','Apprendre et réviser',onOpenCourses)),
            const SizedBox(width:12),
            Expanded(child:_feature(Icons.flag_rounded,'Quêtes','Défis et récompenses',onOpenQuests)),
          ]),
          const SizedBox(height:20),
          Row(mainAxisAlignment:MainAxisAlignment.spaceBetween,children:[const KText('MES MATIÈRES',style:TextStyle(color:Color(0xFFC49AFF),fontSize:12,fontWeight:FontWeight.w900,letterSpacing:1.8)),TextButton(onPressed:onOpenCourses,child:const KText('Tout voir',style:TextStyle(color:kavelyntGold)))]),
          if(courses.isEmpty)_feature(Icons.add_circle_outline,'Ajouter une matière','Commence ton parcours',onOpenCourses)
          else ...courses.take(3).map((course)=>Container(margin:const EdgeInsets.only(bottom:9),decoration:BoxDecoration(color:const Color(0xFF120822),borderRadius:BorderRadius.circular(17),border:Border.all(color:kavelyntPurple.withOpacity(.35))),child:ListTile(leading:Icon(course.icon,color:const Color(0xFFC18AFF)),title:KText(course.name,style:const TextStyle(color:Colors.white,fontWeight:FontWeight.bold)),subtitle:KText(course.detail,style:const TextStyle(color:Color(0xFFB6A5C9))),trailing:const Icon(Icons.chevron_right,color:kavelyntGold),onTap:onOpenCourses))),
        ]),
      ]),
    );
  }

  Widget _pill(IconData icon,String label,Color color)=>Container(padding:const EdgeInsets.symmetric(horizontal:8,vertical:8),decoration:BoxDecoration(color:color.withOpacity(.13),borderRadius:BorderRadius.circular(24),border:Border.all(color:color.withOpacity(.65))),child:Row(mainAxisSize:MainAxisSize.min,children:[Icon(icon,size:14,color:color),const SizedBox(width:4),KText(label,style:TextStyle(color:color,fontSize:10,fontWeight:FontWeight.w900))]));
  Widget _stat(IconData icon,String value,String label,Color color)=>Container(padding:const EdgeInsets.symmetric(vertical:14,horizontal:5),decoration:BoxDecoration(color:const Color(0xFF120822),borderRadius:BorderRadius.circular(16),border:Border.all(color:color.withOpacity(.35))),child:Column(children:[Icon(icon,color:color,size:22),const SizedBox(height:6),KText(value,style:const TextStyle(color:Colors.white,fontWeight:FontWeight.w900,fontSize:16)),KText(label,textAlign:TextAlign.center,style:const TextStyle(color:Color(0xFFB6A5C9),fontSize:10))]));
  Widget _feature(IconData icon,String title,String subtitle,VoidCallback action)=>InkWell(onTap:action,borderRadius:BorderRadius.circular(18),child:Container(padding:const EdgeInsets.all(15),decoration:BoxDecoration(color:const Color(0xFF16092A),borderRadius:BorderRadius.circular(18),border:Border.all(color:kavelyntPurple.withOpacity(.55)),boxShadow:[BoxShadow(color:kavelyntPurple.withOpacity(.10),blurRadius:16)]),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Icon(icon,color:kavelyntGold,size:25),const SizedBox(height:12),KText(title,style:const TextStyle(color:Colors.white,fontWeight:FontWeight.w900,fontSize:14)),const SizedBox(height:4),KText(subtitle,style:const TextStyle(color:Color(0xFFB6A5C9),fontSize:11))])));
  Widget _orb(double size,Color color)=>IgnorePointer(child:Container(width:size,height:size,decoration:BoxDecoration(shape:BoxShape.circle,gradient:RadialGradient(colors:[color.withOpacity(.18),color.withOpacity(.04),Colors.transparent]))));
}

int _previousThreshold(int points) {
  if (points >= 5000) return 5000;
  if (points >= 3000) return 3000;
  if (points >= 1500) return 1500;
  if (points >= 750) return 750;
  if (points >= 350) return 350;
  if (points >= 150) return 150;
  if (points >= 50) return 50;
  return 0;
}


class _CoursesPage extends StatefulWidget {
  const _CoursesPage({
    required this.isFounder, required this.courses, required this.onAdd, required this.onExercise,
    required this.onImport, required this.onTakePhoto, required this.onWorksheet,
    required this.onSummary, required this.onFlashcards, required this.isPremium, required this.onSecretQuest,
    required this.onDeleteCourses, required this.onAddChapter, required this.onAddSubPoint, required this.onToggleChapterComplete, required this.onToggleSubPointComplete,
    required this.onNodeRevision, required this.onNodeExercise, required this.onNodeWorksheet, required this.onArchive,
  });
  final bool isFounder;
  final List<Course> courses;
  final VoidCallback onAdd;
  final void Function(Course) onExercise;
  final VoidCallback onImport;
  final VoidCallback onTakePhoto;
  final void Function(Course) onWorksheet;
  final void Function(Course) onSummary;
  final void Function(Course) onFlashcards;
  final bool isPremium;
  final void Function(Course) onSecretQuest;
  final void Function(List<Course>) onDeleteCourses;
  final void Function(Course) onAddChapter;
  final void Function(Course, StudyChapter) onAddSubPoint;
  final void Function(Course, StudyChapter) onToggleChapterComplete;
  final void Function(Course, StudyChapter, StudySubPoint) onToggleSubPointComplete;
  final void Function(Course, String, String) onNodeRevision;
  final void Function(Course, String, String) onNodeExercise;
  final void Function(Course, String, String) onNodeWorksheet;
  final VoidCallback onArchive;
  @override
  State<_CoursesPage> createState() => _CoursesPageState();
}

class _CoursesPageState extends State<_CoursesPage> {
  final Set<String> _selected = {};

  Future<void> _confirmDelete() async {
    final chosen = widget.courses.where((c) => _selected.contains(c.name)).toList();
    if (chosen.isEmpty) return;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const KText('Supprimer les matières ?'),
        content: KText('Supprimer ${chosen.length} matière(s) sélectionnée(s) ? Cette action ne peut pas être annulée.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const KText('Annuler')),
          FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const KText('Supprimer')),
        ],
      ),
    );
    if (confirmed == true) {
      widget.onDeleteCourses(chosen);
      setState(() => _selected.clear());
    }
  }

  @override
  Widget build(BuildContext context) => ListView(
    padding: const EdgeInsets.all(18),
    children: [
      _pageHeader('BIBLIOTHÈQUE', 'Tes espaces de connaissances'),
      if (widget.isPremium) const Padding(padding: EdgeInsets.only(top: 6), child: KText('MODE PREMIUM ACTIF • FONDATEUR', style: TextStyle(color: kavelyntGold, fontWeight: FontWeight.w900, fontSize: 11))),
      const SizedBox(height: 14),
      Row(children: [
        Expanded(child: FilledButton.icon(onPressed: widget.onAdd, icon: const Icon(Icons.add), label: const KText('Créer une matière'))),
        const SizedBox(width: 8),
        IconButton(
          tooltip: _uiText(_selected.isEmpty ? 'Tout sélectionner' : 'Supprimer les matières sélectionnées'),
          onPressed: _selected.isEmpty ? () => setState(() => _selected.addAll(widget.courses.map((c) => c.name))) : _confirmDelete,
          icon: Icon(_selected.isEmpty ? Icons.checklist : Icons.delete_outline, color: _selected.isEmpty ? systemBlue : Colors.redAccent),
        ),
        if (_selected.isNotEmpty) IconButton(tooltip: _uiText('Annuler la sélection'), onPressed: () => setState(() => _selected.clear()), icon: const Icon(Icons.close)),
      ]),
      if (_selected.isNotEmpty) Padding(padding: const EdgeInsets.only(top: 4), child: KText('${_selected.length} matière(s) sélectionnée(s)', style: const TextStyle(color: systemBlue))),
      const SizedBox(height: 12),
      OutlinedButton.icon(onPressed: widget.onImport, icon: const Icon(Icons.upload_file), label: const KText('Importer un cours (PDF, TXT, MD)')),
      const SizedBox(height: 8),
      OutlinedButton.icon(onPressed: widget.onTakePhoto, icon: const Icon(Icons.photo_camera_outlined), label: const KText('Photographier un cours et créer une matière')),
      const SizedBox(height: 8),
      OutlinedButton.icon(onPressed: widget.onArchive, icon: const Icon(Icons.inventory_2_outlined), label: const KText('Mes fiches et exercices enregistrés')),
      const SizedBox(height: 14),
      ...widget.courses.map((course) => Card(
        child: Padding(
          padding: const EdgeInsets.all(8),
          child: Column(children: [
            ListTile(
              leading: Checkbox(value: _selected.contains(course.name), onChanged: (value) => setState(() { if (value == true) { _selected.add(course.name); } else { _selected.remove(course.name); } })),
              title: Row(children: [
                _ProgressTreeIcon(icon: Icons.account_tree_rounded, progress: course.progress),
                const SizedBox(width: 10),
                Expanded(child: KText(course.name, style: const TextStyle(fontWeight: FontWeight.bold))),
              ]),
              subtitle: KText(course.detail),
            ),
            ExpansionTile(
              tilePadding: const EdgeInsets.symmetric(horizontal: 8),
              title: KText(widget.isFounder ? 'Chapitres : ${course.chapters.length}' : 'Chapitres (${course.chapters.length}/5)', style: const TextStyle(fontWeight: FontWeight.bold)),
              subtitle: const KText('Développe cette matière en chapitres et sous-points'),
              children: [
                if (widget.isFounder || course.chapters.length < 5)
                  ListTile(leading: const Icon(Icons.add_circle_outline, color: systemBlue),
                    title: const KText('Ajouter un chapitre'),
                    trailing: widget.isFounder ? const KText('Illimité') : KText('${5-course.chapters.length} restant(s)', style: const TextStyle(color: Colors.white60, fontSize: 11)),
                    onTap: () => widget.onAddChapter(course)),
                ...course.chapters.map((chapter) => ExpansionTile(
                  tilePadding: const EdgeInsets.only(left: 16, right: 8),
                  leading: _ProgressTreeIcon(icon: Icons.call_split_rounded, progress: chapter.progress),
                  title: KText(chapter.name),
                  subtitle: KText(widget.isFounder
                      ? 'Sous-points ${chapter.subPoints.length} • Fiches ${chapter.revisionSheetsCreated} • Exercices ${chapter.exerciseGenerations} • PDF ${chapter.pdfDownloads}'
                      : 'Sous-points ${chapter.subPoints.length}/7 • Fiches ${chapter.revisionSheetsCreated}/3 • Exercices ${chapter.exerciseGenerations}/3 • PDF ${chapter.pdfDownloads}/3'),
                  children: [
                    ListTile(
                      leading: Icon(chapter.completed ? Icons.check_circle : Icons.radio_button_unchecked, color: systemBlue),
                      title: KText(chapter.completed ? 'Marquer le chapitre comme non terminé' : 'Marquer le chapitre comme terminé'),
                      onTap: () => widget.onToggleChapterComplete(course, chapter),
                    ),
                    if (widget.isFounder || chapter.subPoints.length < 7)
                      ListTile(leading: const Icon(Icons.add, color: systemBlue),
                        title: const KText('Ajouter un sous-point'),
                        trailing: widget.isFounder ? const KText('Illimité') : KText('${7-chapter.subPoints.length} restant(s)', style: const TextStyle(color: Colors.white60, fontSize: 11)),
                        onTap: () => widget.onAddSubPoint(course, chapter)),
                    Wrap(spacing: 4, children: [
                      TextButton.icon(onPressed: () => widget.onNodeRevision(course, chapter.name, [chapter.content, ...chapter.subPoints.map((p) => '${p.name}\n${p.content}')].where((s) => s.trim().isNotEmpty).join('\n\n')), icon: const Icon(Icons.menu_book_outlined), label: const KText('Fiche du chapitre')),
                      TextButton.icon(onPressed: () => widget.onNodeExercise(course, chapter.name, [chapter.content, ...chapter.subPoints.map((p) => '${p.name}\n${p.content}')].where((s) => s.trim().isNotEmpty).join('\n\n')), icon: const Icon(Icons.quiz_outlined), label: const KText('Exercice du chapitre')),
                      TextButton.icon(onPressed: () => widget.onNodeWorksheet(course, chapter.name, [chapter.content, ...chapter.subPoints.map((p) => '${p.name}\n${p.content}')].where((s) => s.trim().isNotEmpty).join('\n\n')), icon: const Icon(Icons.picture_as_pdf_outlined), label: const KText('PDF du chapitre')),
                    ]),
                    ...chapter.subPoints.map((point) => Column(children: [
                      ListTile(
                        leading: _ProgressTreeIcon(icon: Icons.eco_outlined, progress: point.completed ? 1.0 : 0.0),
                        title: KText(point.name),
                        subtitle: KText(widget.isFounder ? 'Fiches ${point.revisionSheetsCreated} • Photos ${point.photoUrls.length}' : 'Fiches ${point.revisionSheetsCreated}/2 • Photos ${point.photoUrls.length}'),
                        trailing: Icon(point.completed ? Icons.check_circle : Icons.circle_outlined, color: point.completed ? Colors.green : Colors.white54),
                        onTap: () => widget.onToggleSubPointComplete(course, chapter, point),
                      ),
                      Wrap(spacing: 4, children: [
                        TextButton.icon(onPressed: () => widget.onNodeRevision(course, point.name, point.content), icon: const Icon(Icons.menu_book_outlined), label: const KText('Fiche')),
                        TextButton.icon(onPressed: () => widget.onNodeExercise(course, point.name, point.content), icon: const Icon(Icons.quiz_outlined), label: const KText('Exercice')),
                        TextButton.icon(onPressed: () => widget.onNodeWorksheet(course, point.name, point.content), icon: const Icon(Icons.picture_as_pdf_outlined), label: const KText('PDF')),
                      ]),
                    ])),
                  ],
                )),
              ],
            ),
            Wrap(spacing: 4, runSpacing: 4, children: [
              TextButton.icon(onPressed: () => widget.onSummary(course), icon: const Icon(Icons.summarize_outlined), label: const KText('Fiche')),
              TextButton.icon(onPressed: () => widget.onFlashcards(course), icon: const Icon(Icons.style_outlined), label: const KText('Flashcards')),
              TextButton.icon(onPressed: () => widget.onSecretQuest(course), icon: const Icon(Icons.visibility_off_outlined), label: const KText('Quête secrète')),
              FilledButton.tonalIcon(onPressed: () => widget.onExercise(course), icon: const Icon(Icons.play_arrow), label: const KText('Exercices')),
            ]),
            Align(alignment: Alignment.centerRight, child: TextButton.icon(onPressed: () => widget.onWorksheet(course), icon: const Icon(Icons.picture_as_pdf_outlined), label: const KText('Créer une feuille PDF à imprimer'))),
          ]),
        ),
      )),
      const SizedBox(height: 12),
      const KText('Astuce : crée une matière pour organiser tes révisions par cours.', style: TextStyle(color: Colors.white60)),
    ],
  );
}


class StudyArtifactArchivePage extends StatefulWidget {
  const StudyArtifactArchivePage({super.key});
  @override
  State<StudyArtifactArchivePage> createState() => _StudyArtifactArchivePageState();
}

class _StudyArtifactArchivePageState extends State<StudyArtifactArchivePage> {
  List<Map<String, dynamic>> _localArtifacts = [];
  List<Map<String, dynamic>> _visibleDocs = [];
  final Set<String> _selected = {};
  bool _selectionMode = false;

  @override
  void initState() { super.initState(); _loadLocalArtifacts(); }

  Future<void> _loadLocalArtifacts() async {
    final prefs = await SharedPreferences.getInstance();
    try {
      final raw = prefs.getString('studyArtifacts');
      final decoded = raw == null ? <dynamic>[] : jsonDecode(raw) as List<dynamic>;
      if (mounted) setState(() => _localArtifacts = decoded.whereType<Map>().map((item) => Map<String, dynamic>.from(item)).toList());
    } catch (error) { debugPrint('Kavelynt local archive load failed: $error'); }
  }

  Future<void> _deleteOne(Map<String, dynamic> document) async {
    final key = document['_key']?.toString();
    if (key == null || key.isEmpty) return;
    setState(() {
      _selectionMode = true;
      _selected
        ..clear()
        ..add(key);
    });
    await _deleteSelected();
  }

  Future<void> _deleteSelected() async {
    final chosen = _visibleDocs.where((d) => _selected.contains(d['_key']?.toString())).toList();
    if (chosen.isEmpty) return;
    final confirmed = await showDialog<bool>(context: context, builder: (ctx) => AlertDialog(
      title: const KText('Supprimer les documents ?'),
      content: KText('Supprimer ${chosen.length} document(s) sélectionné(s) ?'),
      actions: [
        TextButton(onPressed: () => Navigator.pop(ctx, false), child: const KText('Annuler')),
        FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const KText('Supprimer')),
      ],
    ));
    if (confirmed != true) return;
    final user = FirebaseAuth.instance.currentUser;
    final cloudIds = chosen.where((d) => d['_cloudId'] != null).map((d) => d['_cloudId'].toString()).toSet();
    final localKeys = chosen.where((d) => d['_localKey'] != null).map((d) => d['_localKey'].toString()).toSet();
    if (user != null) {
      final collection = FirebaseFirestore.instance.collection('users').doc(user.uid).collection('studyArtifacts');
      for (final id in cloudIds) { try { await collection.doc(id).delete(); } catch (e) { debugPrint('Artifact cloud delete failed: $e'); } }
    }
    final updated = _localArtifacts.where((item) {
      final id = item['id']?.toString();
      final fallback = 'local:${item['type']}:${item['course']}:${item['createdAt']}:${item['content']}';
      return !(id != null && localKeys.contains(id)) && !localKeys.contains(fallback);
    }).toList();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('studyArtifacts', jsonEncode(updated));
    if (mounted) setState(() { _localArtifacts = updated; _selected.clear(); _selectionMode = false; });
  }

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    final stream = user == null ? null : FirebaseFirestore.instance.collection('users').doc(user.uid).collection('studyArtifacts').orderBy('createdAt', descending: true).snapshots();
    return Scaffold(
      appBar: AppBar(
        title: const KText('MES DOCUMENTS ENREGISTRÉS'),
        actions: [
          IconButton(tooltip: _uiText(_selectionMode ? 'Annuler la sélection' : 'Sélectionner plusieurs documents'), onPressed: () => setState(() { _selectionMode = !_selectionMode; _selected.clear(); }), icon: Icon(_selectionMode ? Icons.close : Icons.checklist)),
          if (_selectionMode) IconButton(tooltip: _uiText('Supprimer la sélection'), onPressed: _selected.isEmpty ? null : _deleteSelected, icon: const Icon(Icons.delete_outline, color: Colors.redAccent)),
        ],
      ),
      body: user == null ? _buildLocalArtifactList() : StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        stream: stream,
        builder: (context, snapshot) {
          final cloud = snapshot.hasData ? snapshot.data!.docs.map((doc) => <String,dynamic>{...doc.data(), '_cloudId':doc.id}).toList() : <Map<String,dynamic>>[];
          final combined = _buildCombined(cloud);
          _visibleDocs = combined;
          if (snapshot.hasError && combined.isEmpty) return const Center(child: KText('Impossible de charger les documents. Réessaie plus tard.'));
          if (!snapshot.hasData && _localArtifacts.isEmpty) return const Center(child: CircularProgressIndicator());
          return _buildArtifactList(combined);
        },
      ),
    );
  }

  Widget _buildLocalArtifactList() {
    final combined = _buildCombined(const []);
    _visibleDocs = combined;
    return _buildArtifactList(combined);
  }

  List<Map<String,dynamic>> _buildCombined(List<Map<String,dynamic>> cloud) {
    final combined = <Map<String,dynamic>>[...cloud];
    for (final local in _localArtifacts) {
      final id = local['id']?.toString();
      final localKey = id ?? 'local:${local['type']}:${local['course']}:${local['createdAt']}:${local['content']}';
      final duplicateIndex = combined.indexWhere((c) => c['type']==local['type'] && c['course']==local['course'] && c['content']==local['content']);
      if (duplicateIndex >= 0) {
        combined[duplicateIndex]['_localKey'] = localKey;
      } else {
        combined.add({...local, '_localKey':localKey, '_key':'local:$localKey'});
      }
    }
    for (var i=0;i<combined.length;i++) {
      combined[i]['_key'] ??= 'cloud:${combined[i]['_cloudId'] ?? combined[i]['id'] ?? i}';
    }
    return combined;
  }

  Widget _buildArtifactList(List<Map<String, dynamic>> docs) {
    if (docs.isEmpty) return const Center(child: KText('Aucune fiche ou aucun exercice enregistré pour le moment.'));
    return ListView.builder(
      padding: const EdgeInsets.all(16), itemCount: docs.length,
      itemBuilder: (context,index) {
        final data=docs[index];
        final revision=data['type']=='revision';
        final title='${revision ? 'Fiche de révision' : 'Exercice'} • ${data['course'] ?? 'Cours'}';
        final createdAt=data['createdAt'];
        final dateLabel=createdAt is Timestamp ? createdAt.toDate().toLocal().toString().substring(0,16) : createdAt is String ? (DateTime.tryParse(createdAt)?.toLocal().toString().substring(0,16) ?? 'Enregistré') : 'Enregistré';
        return Card(child: ListTile(
          leading: _selectionMode ? Checkbox(value:_selected.contains(data['_key']),onChanged:(v)=>setState(()=>v==true?_selected.add(data['_key'].toString()):_selected.remove(data['_key'].toString()))) : Icon(revision?Icons.summarize_outlined:Icons.assignment_outlined,color:systemBlue),
          title:KText(title),subtitle:KText(dateLabel),trailing:_selectionMode?null:IconButton(tooltip: _uiText('Supprimer ce document'),onPressed:()=>_deleteOne(data),icon:const Icon(Icons.delete_outline,color:Colors.redAccent)),
          onTap: _selectionMode ? ()=>setState(()=>_selected.contains(data['_key'])?_selected.remove(data['_key']):_selected.add(data['_key'].toString())) : ()=>showDialog(context:context,builder:(dialogContext)=>AlertDialog(
            title:KText(title),content:SizedBox(width:double.maxFinite,child:SingleChildScrollView(child:SelectableText(data['content']?.toString()??'Contenu indisponible.'))),
            actions:[TextButton(onPressed:()=>Navigator.pop(dialogContext),child:const KText('Fermer'))],
          )),
        ));
      },
    );
  }
}

class ExercisePage extends StatefulWidget {
  const ExercisePage({
    super.key,
    required this.course,
    required this.language,
    required this.onAward,
    required this.alreadySubmitted,
    required this.onSubmitted,
  });

  final Course course;
  final String language;
  final void Function(int, String) onAward;
  final bool alreadySubmitted;
  final VoidCallback onSubmitted;

  @override
  State<ExercisePage> createState() => _ExercisePageState();
}

class _ExercisePageState extends State<ExercisePage> {
  String _difficulty = 'Facile';
  // Une ancienne réussite ne doit pas empêcher de générer un nouvel exercice.
  // Les PR restent protégés contre les doublons dans le parent.
  bool _submitted = false;
  bool _rewardClaimed = false;
  final TextEditingController _answer = TextEditingController();
  String _feedback = '';
  String? _generatedQuestion;
  bool _aiBusy = false;

  @override
  void initState() {
    super.initState();    _rewardClaimed = widget.alreadySubmitted;
    if (widget.course.content.trim().length >= 20) _generateAiExercise();
  }

  Future<String> _callStudyAi(String task, {String answer = ''}) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) throw Exception('Connexion Firebase requise.');
    final token = await user.getIdToken(true);
    final response = await http.post(
      Uri.parse('https://studymind-assistant-2026.kayumbagradel05.workers.dev/api/generate'),
      headers: {'Content-Type': 'application/json', 'Authorization': 'Bearer $token'},
      body: jsonEncode({'task': task, 'course': widget.course.name, 'text': widget.course.content, 'answer': answer, 'difficulty': _difficulty, 'language': widget.language}),
    ).timeout(const Duration(seconds: 100));
    Map<String, dynamic> data;
    try {
      final decoded = jsonDecode(response.body);
      data = decoded is Map<String, dynamic> ? decoded : <String, dynamic>{};
    } catch (_) {
      throw Exception('Réponse IA illisible (HTTP ${response.statusCode}).');
    }
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw Exception(data['error']?.toString() ?? 'Service IA indisponible (HTTP ${response.statusCode}).');
    }
    final content = data['content']?.toString() ?? '';
    if (content.trim().isEmpty) throw Exception('Le service IA n’a renvoyé aucun exercice.');
    return content;
  }

  Future<void> _saveGeneratedExercise(String content) async {
    final prefs = await SharedPreferences.getInstance();
    List<dynamic> saved = [];
    try {
      final raw = prefs.getString('studyArtifacts');
      if (raw != null) saved = jsonDecode(raw) as List<dynamic>;
    } catch (_) {}
    final artifactId = 'artifact-${DateTime.now().microsecondsSinceEpoch}';
    saved.insert(0, {
      'id': artifactId,
      'type': 'exercise', 'course': widget.course.name, 'content': content,
      'difficulty': _difficulty, 'createdAt': DateTime.now().toIso8601String(),
    });
    if (FirebaseAuth.instance.currentUser?.uid != _kavelyntFounderUid && saved.length > 100) saved = saved.take(100).toList();
    await prefs.setString('studyArtifacts', jsonEncode(saved));

    final user = FirebaseAuth.instance.currentUser;
    if (user != null) {
      try {
        await FirebaseFirestore.instance.collection('users').doc(user.uid).collection('studyArtifacts').doc(artifactId).set({
          'id': artifactId, 'type': 'exercise', 'course': widget.course.name, 'content': content, 'difficulty': _difficulty, 'createdAt': FieldValue.serverTimestamp(),
        });
      } catch (error) {
        debugPrint('Kavelynt exercise cloud archive failed; local copy kept: $error');
      }
    }
  }
  Future<void> _generateAiExercise() async {
    if (_aiBusy) return;
    if (widget.course.content.trim().length < 20) {
      setState(() => _feedback = 'Ajoute le contenu du cours pour générer un exercice personnalisé.');
      return;
    }
    setState(() {
      _aiBusy = true;
      _feedback = 'KING prépare un nouvel exercice…';
      _generatedQuestion = null;
      _answer.clear();
      _submitted = false;
    });
    try {
      final generated = await _callStudyAi('exercise');
      // Ne pas perdre l'exercice généré si l'archivage Firestore échoue.
      try { await _saveGeneratedExercise(generated); }
      catch (saveError) { debugPrint('Kavelynt exercice non archivé : $saveError'); }
      final marker = RegExp(r'^\s*(?:#+\s*)?CORRECTION(?:\s+DÉTAILLÉE)?\s*:?', multiLine: true, caseSensitive: false).firstMatch(generated);
      final question = marker == null ? generated : generated.substring(0, marker.start).trim();
      if (mounted && question.isNotEmpty) setState(() { _generatedQuestion = question; });
    } catch (error) {
      if (mounted) setState(() => _feedback = 'Exercice IA indisponible : $error');
    } finally { if (mounted) setState(() => _aiBusy = false); }
  }

  int get _reward =>
      _difficulty == 'Facile' ? 1 : _difficulty == 'Moyen' ? 2 : 5;

  String get _question {
    final name = widget.course.name.toLowerCase();
    if (name.contains('comptabil')) {
      return 'Une entreprise achète des marchandises pour 100 000 FC à crédit. Quels éléments faut-il débiter et créditer dans l’écriture ?';
    }
    if (name.contains('math')) {
      final lesson = widget.course.content.toLowerCase();
      if ((lesson.contains('addition') || lesson.contains('somme')) &&
          (lesson.contains('nombre rond') || lesson.contains('nombres ronds') || lesson.contains('centaine') || lesson.contains('dizaine'))) {
        return 'Calcule 300 + 400, puis explique comment tu as additionné ces nombres ronds.';
      }
      return 'À partir de la leçon fournie, résous un calcul portant uniquement sur la notion étudiée et explique brièvement ta méthode.';
    }
    if (name.contains('histoire')) {
      return 'Cite une cause majeure de la Première Guerre mondiale et explique brièvement son rôle.';
    }
    return 'Présente une notion importante de cette matière, donne sa définition et ajoute un exemple concret.';
  }

  bool _isCorrect(String rawAnswer) {
    final answer = _normalize(rawAnswer);
    final name = widget.course.name.toLowerCase();

    if (name.contains('comptabil')) {
      final hasDebit = answer.contains('debit');
      final hasCredit = answer.contains('credit');
      final hasSupplier = answer.contains('fournisseur');
      final hasPurchase =
          answer.contains('achat') || answer.contains('marchandise');
      return hasDebit && hasCredit && hasSupplier && hasPurchase;
    }

    if (name.contains('math')) {
      final lesson = widget.course.content.toLowerCase();
      if ((lesson.contains('addition') || lesson.contains('somme')) &&
          (lesson.contains('nombre rond') || lesson.contains('nombres ronds') || lesson.contains('centaine') || lesson.contains('dizaine'))) {
        return answer.contains('700') || answer.contains('sept cents') || answer.contains('sept cent');
      }
      return answer.isNotEmpty;
    }

    if (name.contains('histoire')) {
      return answer.contains('assassinat') ||
          answer.contains('nationalisme') ||
          answer.contains('alliance') ||
          answer.contains('imperialisme') ||
          answer.contains('rivalite');
    }

    return answer.length >= 80 && answer.contains('exemple');
  }

  String _normalize(String value) {
    return value
        .toLowerCase()
        .replaceAll('é', 'e')
        .replaceAll('è', 'e')
        .replaceAll('ê', 'e')
        .replaceAll('ë', 'e')
        .replaceAll('à', 'a')
        .replaceAll('â', 'a')
        .replaceAll('î', 'i')
        .replaceAll('ï', 'i')
        .replaceAll('ô', 'o')
        .replaceAll('ù', 'u')
        .replaceAll('û', 'u')
        .replaceAll('ç', 'c')
        .trim();
  }

  @override
  void dispose() {
    _answer.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const KText('ENTRAÎNEMENT')),
        body: ListView(
          padding: const EdgeInsets.all(18),
          children: [
            KText(
              widget.course.name,
              style: const TextStyle(
                color: systemBlue,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            _panel(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const KText(
                    'CHOISIS TA DIFFICULTÉ',
                    style: TextStyle(
                      color: systemBlue,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 1,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    children: ['Facile', 'Moyen', 'Difficile']
                        .map(
                          (difficulty) => ChoiceChip(
                            label: KText(difficulty),
                            selected: _difficulty == difficulty,
                            onSelected: _submitted
                                ? null
                                : (_) => setState(() {
                                      _difficulty = difficulty;
                                      _feedback = '';
                                    }),
                          ),
                        )
                        .toList(),
                  ),
                  const SizedBox(height: 10),
                  KText(
                    'Récompense : +$_reward PR',
                    style: const TextStyle(
                      color: systemBlue,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            _panel(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const KText(
                    'EXERCICE',
                    style: TextStyle(
                      color: systemBlue,
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 10),
                  KText(
                    _generatedQuestion ?? _question,
                    style: const TextStyle(fontSize: 16, height: 1.4),
                  ),
                  const SizedBox(height: 14),
                  if (_aiBusy) const LinearProgressIndicator(),
                  if (widget.course.content.trim().length >= 20)
                    Align(alignment: Alignment.centerRight, child: TextButton.icon(
                      onPressed: _aiBusy ? null : () {
                        setState(() {
                          _submitted = false;
                          _answer.clear();
                          _feedback = '';
                          _generatedQuestion = null;
                        });
                        _generateAiExercise();
                      },
                      icon: const Icon(Icons.auto_awesome),
                      label: const KText('Générer un nouvel exercice'),
                    )),
                  TextField(
                    controller: _answer,
                    enabled: !_submitted,
                    maxLines: 5,
                    decoration: InputDecoration(
                      border: OutlineInputBorder(),
                      hintText: _uiText('Écris ta réponse ici…'),
                    ),
                    onChanged: (_) => setState(() => _feedback = ''),
                  ),
                ],
              ),
            ),
            if (_feedback.isNotEmpty) ...[
              const SizedBox(height: 12),
              _panel(
                child: KText(
                  _feedback,
                  style: TextStyle(
                    color: _feedback.startsWith('Bonne')
                        ? systemBlue
                        : Colors.orangeAccent,
                  ),
                ),
              ),
            ],
            const SizedBox(height: 14),
            FilledButton.icon(
              onPressed: _submitted || _aiBusy || _answer.text.trim().isEmpty
                  ? null
                  : _submitAnswer,
              icon: const Icon(Icons.check_circle_outline),
              label: KText(
                _submitted ? 'Exercice déjà soumis' : 'Vérifier ma réponse',
              ),
            ),
            if (_submitted)
              Padding(
                padding: const EdgeInsets.only(top: 12),
                child: _panel(
                  child: const KText(
                    'Réponse validée et enregistrée. Tu ne peux recevoir les PR de cet exercice qu’une seule fois.',
                    style: TextStyle(color: systemBlue),
                  ),
                ),
              ),
            const SizedBox(height: 10),
            KText(
              widget.course.content.trim().length >= 20 ? 'Exercice et correction générés à partir de ton cours par l’IA.' : 'Importe le cours dans cette matière pour générer des exercices personnalisés par l’IA.',
              style: TextStyle(color: Colors.white54, fontSize: 12),
            ),
          ],
        ),
      );

  Future<void> _submitAnswer() async {
    if (_aiBusy || _answer.text.trim().isEmpty) return;
    if (widget.course.content.trim().length >= 20) {
      setState(() { _aiBusy = true; _feedback = 'KING corrige ta réponse…'; });
      try {
        final correction = await _callStudyAi('correction', answer: 'Consigne : ${_generatedQuestion ?? _question}\nRéponse : ${_answer.text}');
        final correct = _hasPositiveAiVerdict(correction);
        if (!mounted) return;
        setState(() { _feedback = correction; _submitted = correct; });
        if (correct) {
          widget.onSubmitted();
          if (!_rewardClaimed) {
            _rewardClaimed = true;
            widget.onAward(_reward, 'Exercice réussi');
          }
        }
      } catch (error) {
        if (mounted) setState(() => _feedback = 'Correction IA indisponible : $error. Réessaie.');
      } finally { if (mounted) setState(() => _aiBusy = false); }
      return;
    }
    if (!_isCorrect(_answer.text)) {
      setState(() { _feedback = 'Réponse non validée. Relis la consigne et essaie encore.'; });
      return;
    }
    setState(() { _submitted = true; _feedback = 'Bonne réponse ! Ton exercice est validé.'; });
    widget.onSubmitted();
    if (!_rewardClaimed) {
      _rewardClaimed = true;
      widget.onAward(_reward, 'Exercice réussi');
    }
  }
}


class WorksheetSubmissionPage extends StatefulWidget {
  const WorksheetSubmissionPage({super.key, required this.course, required this.answerKey, required this.language});
  final Course course;
  final String answerKey;
  final String language;

  @override
  State<WorksheetSubmissionPage> createState() => _WorksheetSubmissionPageState();
}

class _WorksheetSubmissionPageState extends State<WorksheetSubmissionPage> {
  final List<XFile> _photos = [];
  XFile? _video;
  bool _busy = false;
  String _feedback = '';

  Future<void> _pickPhotos() async {
    try {
      final source = await showModalBottomSheet<ImageSource>(
        context: context,
        builder: (ctx) => SafeArea(child: Column(mainAxisSize: MainAxisSize.min, children: [
          ListTile(leading: const Icon(Icons.photo_library_outlined), title: const KText('Choisir dans la galerie'), onTap: () => Navigator.pop(ctx, ImageSource.gallery)),
          ListTile(leading: const Icon(Icons.camera_alt_outlined), title: const KText('Photographier une page'), onTap: () => Navigator.pop(ctx, ImageSource.camera)),
        ])),
      );
      if (source == null) return;
      final picker = ImagePicker();
      List<XFile> selected;
      if (source == ImageSource.gallery) {
        selected = await picker.pickMultiImage(imageQuality: 72, maxWidth: 1800);
      } else {
        final photo = await picker.pickImage(source: ImageSource.camera, imageQuality: 72, maxWidth: 1800);
        selected = photo == null ? <XFile>[] : <XFile>[photo];
      }
      if (!mounted || selected.isEmpty) return;
      if (selected.length + _photos.length > 8) {
        setState(() => _feedback = 'Tu peux envoyer jusqu’à 8 photos par correction.');
        return;
      }
      setState(() {
        _video = null;
        _photos.addAll(selected);
        _feedback = '';
      });
    } catch (error) {
      if (mounted) setState(() => _feedback = 'Sélection impossible : $error');
    }
  }

  Future<void> _pickVideo() async {
    try {
      final source = await showModalBottomSheet<ImageSource>(
        context: context,
        builder: (ctx) => SafeArea(child: Column(mainAxisSize: MainAxisSize.min, children: [
          ListTile(leading: const Icon(Icons.video_library_outlined), title: const KText('Choisir une vidéo'), onTap: () => Navigator.pop(ctx, ImageSource.gallery)),
          ListTile(leading: const Icon(Icons.videocam_outlined), title: const KText('Filmer mes réponses'), onTap: () => Navigator.pop(ctx, ImageSource.camera)),
        ])),
      );
      if (source == null) return;
      final selected = await ImagePicker().pickVideo(
        source: source,
        maxDuration: const Duration(seconds: 90),
        preferredCameraDevice: CameraDevice.rear,
      );
      if (selected == null || !mounted) return;
      setState(() {
        _photos.clear();
        _video = selected;
        _feedback = '';
      });
    } catch (error) {
      if (mounted) setState(() => _feedback = 'Sélection vidéo impossible : $error');
    }
  }

  Future<void> _submit() async {
    if (_busy || (_photos.isEmpty && _video == null)) return;
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      setState(() => _feedback = 'Connecte-toi pour envoyer tes réponses.');
      return;
    }
    setState(() { _busy = true; _feedback = 'KING lit tes pages et corrige tes réponses…'; });
    try {
      final token = await user.getIdToken(true);
      final images = <Map<String, String>>[];
      var totalBytes = 0;
      for (var i = 0; i < _photos.length; i++) {
        final file = _photos[i];
        final bytes = await file.readAsBytes();
        totalBytes += bytes.length;
        if (bytes.isEmpty || bytes.length > 5 * 1024 * 1024 || totalBytes > 12 * 1024 * 1024) {
          throw Exception('Les photos dépassent la limite de taille. Envoie moins de pages ou réduis leur résolution.');
        }
        images.add({'mimeType': file.mimeType ?? 'image/jpeg', 'data': base64Encode(bytes)});
      }
      String? videoBase64;
      String? videoMimeType;
      if (_video != null) {
        final videoBytes = await _video!.readAsBytes();
        if (videoBytes.isEmpty || videoBytes.length > 12 * 1024 * 1024) {
          throw Exception('La vidéo doit faire au maximum 12 Mo. Essaie une vidéo plus courte.');
        }
        videoBase64 = base64Encode(videoBytes);
        final videoName = _video!.name.toLowerCase();
        videoMimeType = videoName.endsWith('.mov') ? 'video/quicktime' : 'video/mp4';
      }
      final response = await http.post(
        Uri.parse('https://studymind-assistant-2026.kayumbagradel05.workers.dev/api/generate'),
        headers: {'Content-Type': 'application/json', 'Authorization': 'Bearer $token'},
        body: jsonEncode({
          'task': 'correction',
          'course': widget.course.name,
          'text': widget.course.content,
          'language': widget.language,
          'answer': 'CORRIGÉ DE RÉFÉRENCE PRIVÉ :\n${widget.answerKey}\n\nL’élève a répondu sur les images ou la vidéo jointe. Corrige chaque question en comparant aux réponses attendues. Signale toute partie illisible.',
          'images': images,
          if (videoBase64 != null) 'videoBase64': videoBase64,
          if (videoMimeType != null) 'videoMimeType': videoMimeType,
        }),
      ).timeout(const Duration(seconds: 180));
      Map<String, dynamic> data;
      try {
        final decoded = jsonDecode(response.body);
        data = decoded is Map<String, dynamic> ? decoded : <String, dynamic>{};
      } catch (_) {
        throw Exception('Réponse IA illisible (HTTP ${response.statusCode}).');
      }
      if (response.statusCode < 200 || response.statusCode >= 300) {
        throw Exception(data['error']?.toString() ?? 'Correction impossible (HTTP ${response.statusCode}).');
      }
      final result = data['content']?.toString().trim() ?? '';
      if (result.isEmpty) throw Exception('Aucune correction n’a été renvoyée.');
      if (mounted) setState(() => _feedback = result);
    } catch (error) {
      if (mounted) setState(() => _feedback = 'Correction non terminée : ${error.toString().replaceFirst('Exception: ', '')}');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const KText('CORRIGER MA FEUILLE')),
    body: ListView(padding: const EdgeInsets.all(18), children: [
      KText(widget.course.name, style: const TextStyle(color: systemBlue, fontWeight: FontWeight.bold)),
      const SizedBox(height: 10),
      const KText('Photographie les pages de ton questionnaire après avoir répondu. Place chaque page bien à plat, avec une bonne lumière et toutes les réponses visibles.'),
      const SizedBox(height: 14),
      OutlinedButton.icon(onPressed: _busy ? null : _pickPhotos, icon: const Icon(Icons.add_a_photo_outlined), label: const KText('Ajouter les photos de mes réponses')),
      const SizedBox(height: 8),
      OutlinedButton.icon(onPressed: _busy ? null : _pickVideo, icon: const Icon(Icons.video_library_outlined), label: const KText('Envoyer une vidéo de mes réponses')),
      const SizedBox(height: 8),
      if (_video != null) ListTile(
        leading: const Icon(Icons.video_file_outlined, color: systemBlue),
        title: Text(_video!.name),
        subtitle: const KText('Vidéo sélectionnée • maximum 90 secondes et 12 Mo'),
        trailing: IconButton(icon: const Icon(Icons.close), onPressed: _busy ? null : () => setState(() => _video = null)),
      ),
      if (_photos.isNotEmpty) ...[
        KText('${_photos.length} page(s) sélectionnée(s)'),
        ..._photos.asMap().entries.map((entry) => ListTile(
          leading: const Icon(Icons.image_outlined),
          title: Text(entry.value.name),
          trailing: IconButton(
            icon: const Icon(Icons.close),
            onPressed: _busy ? null : () => setState(() => _photos.removeAt(entry.key)),
          ),
        )),
        FilledButton.icon(onPressed: _busy ? null : _submit, icon: const Icon(Icons.auto_awesome), label: const KText('Envoyer à KING pour correction')),
      ],
      if (_busy) const Padding(padding: EdgeInsets.only(top: 12), child: LinearProgressIndicator()),
      if (_feedback.isNotEmpty) ...[
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(color: panelBlue, borderRadius: BorderRadius.circular(14), border: Border.all(color: systemBlue.withOpacity(.5))),
          child: SelectableText(_feedback, style: const TextStyle(height: 1.45)),
        ),
      ],
    ]),
  );
}

class _QuestsPage extends StatelessWidget {
  const _QuestsPage({
    required this.dailyDone, required this.quests, required this.completedQuestIds,
    required this.loading, required this.generationsUsed, required this.isFounder, required this.onRefresh,
    required this.onVerifyQuest,
  });
  final bool dailyDone, loading;
  final List<Map<String,String>> quests;
  final Set<String> completedQuestIds;
  final int generationsUsed;
  final bool isFounder;
  final VoidCallback onRefresh;
  final Future<void> Function(Map<String,String>) onVerifyQuest;

  @override
  Widget build(BuildContext context) => ListView(
    padding: const EdgeInsets.all(18),
    children: [
      _pageHeader('JOURNAL DES QUÊTES', 'Missions adaptées à tes cours • renouvellement tous les 14 jours'),
      const SizedBox(height:14),
      _questCard('MISSION QUOTIDIENNE','Échauffement intellectuel',dailyDone?'Mission accomplie.':'Termine correctement un exercice.',dailyDone?'TERMINÉE':'+1 PR',Icons.task_alt,(){if(!dailyDone)ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:KText('Réussis un exercice pour terminer cette mission.')));}),
      const SizedBox(height:18),
      Row(children:[
        const Expanded(child:KText('QUÊTES PERSONNALISÉES PAR IA',style:TextStyle(color:systemBlue,fontWeight:FontWeight.bold))),
        IconButton(onPressed:loading||(!isFounder&&generationsUsed>=3)?null:onRefresh,icon:const Icon(Icons.refresh)),
      ]),
      KText(isFounder ? 'Générations : illimitées' : 'Générations cette semaine : $generationsUsed / 3',style:const TextStyle(color:Colors.white60,fontSize:12)),
      if(loading)const LinearProgressIndicator(),
      if(quests.isEmpty&&!loading)const KText('Ajoute le contenu de tes cours pour générer des quêtes personnalisées.'),
      ...quests.map((q){
        final id=q['id']??'';
        final done=completedQuestIds.contains(id);
        return Card(child:ListTile(
          leading:Icon((q['type']??'').toLowerCase().contains('second')?Icons.bolt:Icons.flag,color:systemBlue),
          title:KText(q['title']??'Mission'),
          subtitle:Column(crossAxisAlignment:CrossAxisAlignment.start,mainAxisSize:MainAxisSize.min,children:[KText(q['type']??'Quête'),KText(q['course']??''),KText(q['description']??'')]),
          isThreeLine:true,
          trailing:done?const Icon(Icons.check_circle,color:Colors.green):TextButton(onPressed:()=>onVerifyQuest(q),child:const KText('Vérifier')),
        ));
      }),
      const SizedBox(height:12),
      _panel(child:KText(isFounder ? 'Mode fondateur : générations de quêtes sans plafond. Chaque quête doit être réellement accomplie puis expliquée et chaque récompense est attribuée une seule fois.' : 'Chaque quête doit être réellement accomplie puis expliquée. KING vérifie ta réponse avant d’attribuer les PR. Tu peux générer au maximum 3 séries de quêtes IA par semaine. Les récompenses ne sont attribuées qu’une seule fois.',style:const TextStyle(color:Colors.white70,height:1.4))),
    ],
  );
}

class CourseSecretQuestPage extends StatefulWidget {
  const CourseSecretQuestPage({super.key,required this.course,required this.alreadyCompleted,required this.onCompleted});
  final Course course;
  final bool alreadyCompleted;
  final VoidCallback onCompleted;
  @override
  State<CourseSecretQuestPage> createState()=>_CourseSecretQuestPageState();
}

class _CourseSecretQuestPageState extends State<CourseSecretQuestPage> {
  static const String _workerUrl='https://studymind-assistant-2026.kayumbagradel05.workers.dev/api/generate';
  final TextEditingController _answer=TextEditingController();
  Map<String,dynamic>? _quest;
  bool _busy=false;
  bool _done=false;
  String _feedback='';

  @override
  void initState(){super.initState();_done=widget.alreadyCompleted;if(!_done)_generate();}

  Future<String> _callAi(String task,{String answer=''}) async {
    final user=FirebaseAuth.instance.currentUser;
    if(user==null)throw Exception('Connexion Firebase requise.');
    final token=await user.getIdToken(true);
    final response=await http.post(Uri.parse(_workerUrl),headers:{'Content-Type':'application/json','Authorization':'Bearer $token'},body:jsonEncode({'task':task,'course':widget.course.name,'text':widget.course.content,'answer':answer})).timeout(const Duration(seconds:90));
    Map<String,dynamic> data;
    try{final decoded=jsonDecode(response.body);data=decoded is Map<String,dynamic>?decoded:<String,dynamic>{};}catch(_){throw Exception('Réponse IA illisible.');}
    if(response.statusCode<200||response.statusCode>=300)throw Exception(data['error']?.toString()??'Service IA indisponible.');
    return data['content']?.toString()??'';
  }

  Future<void> _generate() async {
    if(widget.course.content.trim().length<20){setState(()=>_feedback='Ajoute le contenu du cours pour créer une quête secrète liée à cette leçon.');return;}
    setState(()=>_busy=true);
    try{
      final raw=await _callAi('secret_quest');
      final cleaned=raw.replaceFirst(RegExp(r'^\s*\x60\x60\x60(?:json)?\s*'),'').replaceFirst(RegExp(r'\s*\x60\x60\x60\s*$'),'').trim();
      final decoded=jsonDecode(cleaned);
      if(decoded is! Map)throw Exception('Format de quête invalide.');
      if(mounted)setState(()=>_quest=Map<String,dynamic>.from(decoded));
    }catch(error){if(mounted)setState(()=>_feedback='Création impossible : $error');}
    finally{if(mounted)setState(()=>_busy=false);}
  }

  Future<void> _verify() async {
    if(_busy||_answer.text.trim().length<12||_quest==null)return;
    setState(()=>_busy=true);
    try{
      final verdict=await _callAi('quest_validation',answer:'TITRE : ${_quest!['title']}\nOBJECTIF : ${_quest!['description']}\nQUESTION : ${_quest!['question']}\nRÉPONSE DE L’ÉLÈVE : ${_answer.text.trim()}');
      final valid=_hasPositiveAiVerdict(verdict);
      if(!mounted)return;
      setState(()=>_feedback=verdict);
      if(valid&&!_done){setState(()=>_done=true);widget.onCompleted();}
    }catch(error){if(mounted)setState(()=>_feedback='Vérification impossible : $error');}
    finally{if(mounted)setState(()=>_busy=false);}
  }

  @override
  void dispose(){_answer.dispose();super.dispose();}

  @override
  Widget build(BuildContext context)=>Scaffold(
    appBar:AppBar(title:KText('QUÊTE SECRÈTE • ${widget.course.name}')),
    body:ListView(padding:const EdgeInsets.all(18),children:[
      _panel(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
        const KText('DÉFI PERSONNALISÉ',style:TextStyle(color:systemBlue,fontWeight:FontWeight.bold,letterSpacing:1)),
        const SizedBox(height:10),
        if(_busy&&_quest==null)const LinearProgressIndicator(),
        if(_done)const KText('Cette quête secrète est déjà accomplie. Les PR ont été attribués une seule fois.',style:TextStyle(color:systemBlue)),
        if(_quest!=null)...[
          KText(_quest!['title']?.toString()??'Défi secret',style:const TextStyle(fontSize:18,fontWeight:FontWeight.bold)),
          const SizedBox(height:8),
          KText(_quest!['description']?.toString()??''),
          const SizedBox(height:14),
          KText(_quest!['question']?.toString()??'',style:const TextStyle(height:1.4)),
          const SizedBox(height:12),
          TextField(controller:_answer,enabled:!_done&&!_busy,maxLines:5,decoration:InputDecoration(border:OutlineInputBorder(),hintText: _uiText('Rédige ta réponse…'))),
          const SizedBox(height:12),
          FilledButton.icon(onPressed:_done||_busy?null:_verify,icon:const Icon(Icons.verified_outlined),label:const KText('Vérifier ma réponse')),
        ],
        if(_feedback.isNotEmpty)Padding(padding:const EdgeInsets.only(top:12),child:KText(_feedback,style:TextStyle(color:_done?systemBlue:Colors.orangeAccent))),
      ])),
    ]),
  );
}


class ProfilePhotoEditor extends StatefulWidget {
  const ProfilePhotoEditor({super.key});
  @override
  State<ProfilePhotoEditor> createState() => _ProfilePhotoEditorState();
}

class _ProfilePhotoEditorState extends State<ProfilePhotoEditor> {
  String? _photoUrl;
  String? _photoData;
  ImageProvider<Object>? get _profileImage => _photoData != null ? MemoryImage(base64Decode(_photoData!)) as ImageProvider<Object> : (_photoUrl == null ? null : NetworkImage(_photoUrl!) as ImageProvider<Object>);
  String _gender = 'Je préfère ne pas répondre';
  bool _busy = false;

  DocumentReference<Map<String, dynamic>>? get _profileRef {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return null;
    return FirebaseFirestore.instance.collection('users').doc(uid).collection('profile').doc('main');
  }

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  Future<void> _loadProfile() async {
    try {
      final snapshot = await _profileRef?.get();
      final user = FirebaseAuth.instance.currentUser;
      final legacy = user == null ? null : await FirebaseFirestore.instance.collection('users').doc(user.uid).get();
      final data = snapshot?.data() ?? legacy?.data() ?? <String, dynamic>{};
      if (!mounted) return;
      setState(() {
        _photoUrl = data['photoUrl']?.toString();
        _photoData = data['photoData']?.toString();
        _gender = data['gender']?.toString() ?? _gender;
      });
    } catch (_) {}
  }

  Future<void> _pickPhoto(ImageSource source) async {
    if (_busy) return;
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;
    try {
      final picked = await ImagePicker().pickImage(source: source, imageQuality: 60, maxWidth: 512, maxHeight: 512);
      if (picked == null) return;
      setState(() => _busy = true);
      final bytes = await picked.readAsBytes();
      if (bytes.isEmpty || bytes.length > 400 * 1024) throw Exception('La photo compressée doit faire moins de 400 Ko.');
      // Firebase Storage requires Blaze; keep compressed profile photos in Firestore for Spark users.
      final photoData = base64Encode(bytes);
      await _profileRef!.set({
        'photoData': photoData,
        'photoUrl': FieldValue.delete(),
        'photoPath': FieldValue.delete(),
        'updatedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));
      if (mounted) setState(() { _photoUrl = null; _photoData = photoData; });
    } catch (error) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: KText('Photo non enregistrée : $error')));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _deletePhoto() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null || _busy) return;
    setState(() => _busy = true);
    try {
      await _profileRef!.set({'photoData': FieldValue.delete(), 'photoUrl': FieldValue.delete(), 'photoPath': FieldValue.delete(), 'updatedAt': FieldValue.serverTimestamp()}, SetOptions(merge: true));
      if (mounted) setState(() { _photoUrl = null; _photoData = null; });
    } catch (error) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: KText('Suppression impossible : $error')));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _editPseudo() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;
    final controller = TextEditingController(text: user.displayName ?? '');
    final value = await showDialog<String>(context: context, builder: (ctx) => AlertDialog(
      title: const KText('Modifier le pseudo'),
      content: TextField(controller: controller, maxLength: 24, decoration: InputDecoration(labelText: _uiText('Pseudo (3 à 24 caractères)'))),
      actions: [
        TextButton(onPressed: () => Navigator.pop(ctx), child: const KText('Annuler')),
        FilledButton(onPressed: () => Navigator.pop(ctx, controller.text.trim()), child: const KText('Enregistrer')),
      ],
    ));
    controller.dispose();
    if (value == null) return;
    if (value.length < 3 || value.length > 24) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: KText('Le pseudo doit contenir de 3 à 24 caractères.')));
      return;
    }
    try {
      await user.updateDisplayName(value);
      await _profileRef!.set({'pseudo': value, 'updatedAt': FieldValue.serverTimestamp()}, SetOptions(merge: true));
      if (mounted) setState(() {});
    } catch (error) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: KText('Modification impossible : $error')));
    }
  }

  Future<void> _saveGender(String value) async {
    if (_busy) return;
    try {
      await _profileRef?.set({'gender': value, 'updatedAt': FieldValue.serverTimestamp()}, SetOptions(merge: true));
      if (mounted) setState(() => _gender = value);
    } catch (error) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: KText('Préférence non enregistrée : $error')));
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    return _panel(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Row(children: [
        CircleAvatar(radius: 34, backgroundColor: panelBlue,
          backgroundImage: _profileImage,
          child: _profileImage == null ? const Icon(Icons.person, color: systemBlue, size: 38) : null),
        const SizedBox(width: 12),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          KText(user?.displayName ?? 'Ton pseudo', style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 17)),
          KText(user?.email ?? '', style: const TextStyle(color: Colors.white60, fontSize: 11)),
        ])),
        IconButton(onPressed: _editPseudo, icon: const Icon(Icons.edit_outlined, color: systemBlue), tooltip: _uiText('Modifier le pseudo')),
      ]),
      const SizedBox(height: 10),
      Wrap(spacing: 8, runSpacing: 8, children: [
        OutlinedButton.icon(onPressed: _busy ? null : () => _pickPhoto(ImageSource.gallery), icon: const Icon(Icons.photo_library_outlined), label: const KText('Galerie')),
        OutlinedButton.icon(onPressed: _busy ? null : () => _pickPhoto(ImageSource.camera), icon: const Icon(Icons.photo_camera_outlined), label: const KText('Caméra')),
        if (_photoUrl != null || _photoData != null) TextButton.icon(onPressed: _busy ? null : _deletePhoto, icon: const Icon(Icons.delete_outline), label: const KText('Supprimer')),
      ]),
      if (_busy) const LinearProgressIndicator(),
      const SizedBox(height: 8),
      DropdownButtonFormField<String>(value: _gender,
        decoration: InputDecoration(labelText: _uiText('Genre (facultatif)'), border: OutlineInputBorder()),
        items: const ['Je préfère ne pas répondre','Femme','Homme','Autre'].map((v) => DropdownMenuItem(value: v, child: KText(v))).toList(),
        onChanged: (v) { if (v != null) _saveGender(v); }),
    ]));
  }
}

class _ProfilePage extends StatelessWidget {
  const _ProfilePage({
    required this.points,
    required this.isFounder,
    required this.isPremium,
    required this.onFounderPremiumChanged,
    required this.rank,
    required this.assistantName,
    required this.assistantStyle,
    required this.assistantIdentity,
    required this.onAssistantChanged,
    required this.language,
    required this.onLanguageChanged,
    required this.conversationMode,
    required this.onConversationModeChanged,
  });

  final int points;
  final bool isFounder;
  final bool isPremium;
  final Future<void> Function(bool) onFounderPremiumChanged;
  final String rank;
  final String assistantName;
  final String assistantStyle;
  final String assistantIdentity;
  final void Function(String, String, [String?]) onAssistantChanged;
  final String language;
  final ValueChanged<String> onLanguageChanged;
  final String conversationMode;
  final ValueChanged<String> onConversationModeChanged;

  @override
  Widget build(BuildContext context) => ListView(
        padding: const EdgeInsets.all(18),
        children: [
          _pageHeader('PROFIL DU CHASSEUR', 'Tes statistiques et préférences'),
          const SizedBox(height: 10),
          OutlinedButton.icon(onPressed: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => WelcomeGuidePage(onFinish: () async { Navigator.of(context).pop(); }))), icon: const Icon(Icons.help_outline), label: const KText('Revoir le guide')),
          const SizedBox(height: 14),
          const ProfilePhotoEditor(),
          const SizedBox(height: 12),
          _panel(
            child: Row(
              children: [
                CircleAvatar(
                  radius: 30,
                  backgroundColor: const Color(0xFF123B58),
                  child: const Icon(Icons.person, color: systemBlue, size: 34),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      KText(
                        'CHASSEUR DE RANG $rank',
                        style: const TextStyle(
                          color: systemBlue,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      KText(FirebaseAuth.instance.currentUser?.displayName ?? 'Ton profil'),
                      KText(FirebaseAuth.instance.currentUser?.email ?? '', style: const TextStyle(color: Colors.white60, fontSize: 11)),
                      KText('$points points de réussite'),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Card(child: Padding(padding: const EdgeInsets.all(16), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [const Icon(Icons.workspace_premium, color: kavelyntGold), const SizedBox(width: 8), const Expanded(child: KText('KAVELYNT PREMIUM', style: TextStyle(fontWeight: FontWeight.w900, color: kavelyntGold))), Text(isPremium ? 'ACTIF' : 'FREE', style: const TextStyle(fontWeight: FontWeight.w900, color: Colors.white70))]),
            const SizedBox(height: 8),
            const KText('Mode Premium de test : aperçu des avantages prévus. Les quotas Premium complets et les paiements réels ne sont pas encore activés dans cette compilation.', style: TextStyle(color: Colors.white70, fontSize: 12)),
            if (isFounder) SwitchListTile(contentPadding: EdgeInsets.zero, title: const KText('Mode de test fondateur'), subtitle: const KText('Basculer gratuitement entre Free et Premium sur ton compte.'), value: isPremium, onChanged: (value) async { try { await onFounderPremiumChanged(value); } catch (error) { ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Modification impossible : $error'))); } }),
          ]))),
          const SizedBox(height: 12),
          StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
            stream: FirebaseAuth.instance.currentUser == null ? null : FirebaseFirestore.instance
                .collection('users').doc(FirebaseAuth.instance.currentUser!.uid)
                .collection('systemIdentity').doc('main').snapshots(),
            builder: (context, snapshot) {
              final data = snapshot.data?.data() ?? {};
              final mascot = data['mascotName']?.toString() ?? 'À choisir';
              final isFounder = FirebaseAuth.instance.currentUser?.uid == _kavelyntFounderUid;
              return StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
                stream: FirebaseAuth.instance.currentUser == null ? null : FirebaseFirestore.instance
                    .collection('users').doc(FirebaseAuth.instance.currentUser!.uid)
                    .collection('guardianState').doc('main').snapshots(),
                builder: (context, guardianSnapshot) {
                  final guardianData = guardianSnapshot.data?.data() ?? {};
                  final guardian = guardianData['species']?.toString()
                      ?? data['guardian']?.toString() ?? 'À invoquer';
                  final elements = (guardianData['elements'] as List?)?.map((e) => _uiText(e.toString())).join(' + ') ?? '';
                  return Card(child: ListTile(
                    leading: const Icon(Icons.shield_moon_outlined, color: kavelyntGold, size: 30),
                    title: KText('Mascotte : $mascot'),
                    subtitle: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [KText('Gardien : ${_uiText(guardian)}'), if (elements.isNotEmpty) KText(elements), KText(isFounder ? 'Pouvoir du fondateur actif' : 'Attribution définitive')]),
                    trailing: isFounder ? const Icon(Icons.edit_outlined, color: systemBlue) : null,
                    onTap: isFounder ? () => _founderMascotDialog(context, mascot) : null,
                  ));
                },
              );
            },
          ),
          const SizedBox(height: 12),
          Card(child: Padding(padding: const EdgeInsets.all(16), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const KText('MODE DE CONVERSATION', style: TextStyle(color: systemBlue, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            DropdownButtonFormField<String>(value: conversationMode, decoration: InputDecoration(border: OutlineInputBorder()),
              items: const ['Études','Conversation libre'].map((v) => DropdownMenuItem(value: v, child: KText(v))).toList(),
              onChanged: (v) { if (v != null) onConversationModeChanged(v); }),
            const SizedBox(height: 6),
            const KText('En conversation libre, l’IA suit le sujet de discussion sans ramener automatiquement aux cours.', style: TextStyle(color: Colors.white60, fontSize: 12)),
          ]))),
          const SizedBox(height: 12),
          Card(child: Padding(padding: const EdgeInsets.all(16), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const KText('LANGUE DE RÉPONSE', style: TextStyle(color: systemBlue, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            DropdownButtonFormField<String>(
              value: language,
              decoration: InputDecoration(border: OutlineInputBorder(), labelText: _uiText('Langue de l’application et de l’IA')),
              items: const ['Français','English','Lingala','Swahili','العربية','Português','Español','日本語','Deutsch','한국어','Русский','中文','Lietuvių','Polski','हिन्दी','Ελληνικά','Türkçe'].map((item) => DropdownMenuItem(value: item, child: KText(item))).toList(),
              onChanged: (value) { if (value != null) onLanguageChanged(value); },
            ),
          ]))),
          const SizedBox(height: 12),
          Card(
            child: ListTile(
              leading: const Icon(
                Icons.smart_toy_outlined,
                color: systemBlue,
              ),
              title: const KText('Personnaliser mon assistant'),
              subtitle: KText('$assistantName • $assistantStyle'),
              onTap: () => _assistantDialog(
                context,
                assistantIdentity,
                assistantStyle,
                assistantName,
                onAssistantChanged,
              ),
            ),
          ),
          const SizedBox(height: 12),
          _panel(
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                KText(
                  'RANGS DU SYSTÈME',
                  style: TextStyle(
                    color: systemBlue,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: 10),
                KText(
                  'E — 0 PR\n'
                  'D — 50 PR\n'
                  'C — 150 PR\n'
                  'B — 350 PR\n'
                  'A — 750 PR\n'
                  'S — 1 500 PR\n'
                  'SS — 3 000 PR\n'
                  'SSS — 5 000 PR',
                  style: TextStyle(height: 1.7),
                ),
              ],
            ),
          ),
        ],
      );
}

Future<void> _founderMascotDialog(BuildContext context, String currentMascot) async {
  const names = ['NEXAR', 'KAIROS', 'VYRAK', 'KIKO', 'MOKI', 'NYXO', 'KAYN', 'NOVA', 'LYNX'];
  String selected = names.contains(currentMascot) ? currentMascot : names.first;
  await showDialog<void>(
    context: context,
    builder: (ctx) => StatefulBuilder(builder: (ctx, setLocal) => AlertDialog(
      title: const KText('Pouvoir du fondateur • Mascotte'),
      content: DropdownButtonFormField<String>(
        value: selected,
        decoration: InputDecoration(labelText: _uiText('Nouvelle mascotte')),
        items: names.map((name) => DropdownMenuItem(value: name, child: KText(name))).toList(),
        onChanged: (value) { if (value != null) setLocal(() => selected = value); },
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(ctx), child: const KText('Annuler')),
        FilledButton(onPressed: () async {
          try {
            final user = FirebaseAuth.instance.currentUser;
            if (user == null || user.uid != _kavelyntFounderUid) throw Exception('Action réservée au fondateur.');
            await FirebaseFirestore.instance.collection('users').doc(user.uid).collection('systemIdentity').doc('main').update({'mascotName': selected});
            if (ctx.mounted) Navigator.pop(ctx);
            ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: KText('Mascotte modifiée : $selected')));
          } catch (error) {
            if (ctx.mounted) ScaffoldMessenger.of(ctx).showSnackBar(SnackBar(content: KText('Modification refusée : $error')));
          }
        }, child: const KText('Enregistrer')),
      ],
    )),
  );
}

void _assistantDialog(
  BuildContext context,
  String currentIdentity,
  String currentStyle,
  String currentName,
  void Function(String, String, [String?]) onSave,
) {
  String identity = currentIdentity;
  String style = currentStyle;
  final customNameController = TextEditingController(text: currentIdentity == 'PERSONNALISÉ' ? currentName : '');

  showDialog(
    context: context,
    builder: (ctx) => StatefulBuilder(
      builder: (ctx, setLocal) => AlertDialog(
        title: const KText('Personnaliser l’assistant'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            DropdownButtonFormField<String>(
              value: identity,
              decoration: InputDecoration(labelText: _uiText('Choix')),
              items: const [
                DropdownMenuItem(value: 'KING', child: KText('KING')),
                DropdownMenuItem(value: 'QUEEN', child: KText('QUEEN')),
                DropdownMenuItem(value: 'PERSONNALISÉ', child: KText('Personnalisé')),
              ],
              onChanged: (value) {
                if (value != null) setLocal(() => identity = value);
              },
            ),            if (identity == 'PERSONNALISÉ') ...[
              const SizedBox(height: 12),
              TextField(controller: customNameController, decoration: InputDecoration(labelText: _uiText('Nom de l’assistant'))),
            ],
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              value: style,
              decoration: InputDecoration(labelText: _uiText('Personnalité')),
              items: ['Mentor', 'Professeur', 'Rival', 'Génie', 'Meilleur ami']
                  .map(
                    (item) => DropdownMenuItem(
                      value: item,
                      child: KText(item),
                    ),
                  )
                  .toList(),
              onChanged: (value) {
                if (value != null) setLocal(() => style = value);
              },
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () { customNameController.dispose(); Navigator.pop(ctx); },
            child: const KText('Annuler'),
          ),
          FilledButton(
            onPressed: () {
              onSave(identity, style, customNameController.text);
              customNameController.dispose();
              Navigator.pop(ctx);
            },
            child: const KText('Enregistrer'),
          ),
        ],
      ),
    ),
  );
}

Widget _panel({required Widget child}) => Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: panelBlue,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: systemBlue.withOpacity(.35)),
      ),
      child: child,
    );

Widget _tag(String text) => Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
      decoration: BoxDecoration(
        color: systemBlue.withOpacity(.12),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: systemBlue.withOpacity(.5)),
      ),
      child: KText(
        text,
        style: const TextStyle(
          color: systemBlue,
          fontSize: 9,
          fontWeight: FontWeight.bold,
          letterSpacing: 1,
        ),
      ),
    );

Widget _sectionTitle(String text) => Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: KText(
        text,
        style: const TextStyle(
          color: systemBlue,
          fontWeight: FontWeight.bold,
          letterSpacing: 1.3,
          fontSize: 12,
        ),
      ),
    );

Widget _pageHeader(String title, String subtitle) => Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        KText(
          title,
          style: const TextStyle(
            fontSize: 21,
            fontWeight: FontWeight.w900,
            letterSpacing: 1,
          ),
        ),
        const SizedBox(height: 4),
        KText(subtitle, style: const TextStyle(color: Colors.white60)),
      ],
    );

Widget _actionCard(IconData icon, String label, VoidCallback onTap) =>
    InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: _panel(
        child: Column(
          children: [
            Icon(icon, color: systemBlue, size: 28),
            const SizedBox(height: 8),
            KText(label, style: const TextStyle(fontWeight: FontWeight.bold)),
          ],
        ),
      ),
    );

Widget _questCard(
  String type,
  String title,
  String description,
  String reward,
  IconData icon,
  VoidCallback onTap,
) =>
    Card(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(icon, color: systemBlue),
                  const SizedBox(width: 8),
                  Expanded(
                    child: KText(
                      type,
                      style: const TextStyle(
                        color: systemBlue,
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 1,
                      ),
                    ),
                  ),
                  KText(
                    reward,
                    style: const TextStyle(
                      color: systemBlue,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              KText(
                title,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 17,
                ),
              ),
              const SizedBox(height: 5),
              KText(
                description,
                style: const TextStyle(color: Colors.white70, height: 1.35),
              ),
              const SizedBox(height: 12),
              Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  onPressed: onTap,
                  child: const KText('Consulter la quête'),
                ),
              ),
            ],
          ),
        ),
      ),
    );

void _comingSoon(BuildContext context, String feature) {
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(content: KText('$feature : prévu dans une prochaine version.')),
  );
}



class CompanionSetupGate extends StatelessWidget {
  const CompanionSetupGate({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return child;
    final identityRef = FirebaseFirestore.instance
        .collection('users').doc(user.uid)
        .collection('systemIdentity').doc('main');
    return StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
      stream: identityRef.snapshots(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(body: Center(child: CircularProgressIndicator(color: systemBlue)));
        }
        if (snapshot.hasData && snapshot.data!.exists) return WelcomeGuideGate(child: child);
        if (snapshot.hasError) {
          return Scaffold(body: Center(child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              const Icon(Icons.cloud_off, color: Colors.orangeAccent, size: 42),
              const SizedBox(height: 12),
              const KText('Impossible de charger ton identité KAVELYNT. Vérifie ta connexion.'),
              const SizedBox(height: 12),
              FilledButton(onPressed: () => (context as Element).markNeedsBuild(), child: const KText('Réessayer')),
            ]),
          )));
        }
        return const CompanionSetupPage();
      },
    );
  }
}

class CompanionSetupPage extends StatefulWidget {
  const CompanionSetupPage({super.key});
  @override
  State<CompanionSetupPage> createState() => _CompanionSetupPageState();
}

class _CompanionSetupPageState extends State<CompanionSetupPage> {
  static const names = ['NEXAR', 'KAIROS', 'VYRAK', 'KIKO', 'MOKI', 'NYXO', 'KAYN', 'NOVA', 'LYNX'];
  static const guardians = ['Phénix', 'Dragon', 'Griffon'];
  String _mascotName = 'NOVA';
  bool _spinning = false;
  String? _error;

  Future<void> _invokeGuardian() async {
    if (_spinning) return;
    setState(() { _spinning = true; _error = null; });
    await Future.delayed(const Duration(milliseconds: 2600));
    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user == null) throw Exception('Reconnecte-toi à ton compte.');
      final identityRef = FirebaseFirestore.instance
          .collection('users').doc(user.uid)
          .collection('systemIdentity').doc('main');
      final guardian = guardians[math.Random.secure().nextInt(guardians.length)];
      await FirebaseFirestore.instance.runTransaction((transaction) async {
        final existing = await transaction.get(identityRef);
        if (existing.exists) {
          throw Exception('Ton identité KAVELYNT est déjà attribuée. Reconnecte-toi pour la charger.');
        }
        transaction.set(identityRef, {
          'mascotName': _mascotName,
          'guardian': guardian,
          'assignedAt': FieldValue.serverTimestamp(),
          'schemaVersion': 1,
        });
      });
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: KText('Ton Gardien est le $guardian.')),
      );
    } catch (error) {
      if (mounted) setState(() {
        _error = 'Attribution impossible : $error';
      });
    } finally {
      if (mounted) setState(() => _spinning = false);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(child: Center(child: SingleChildScrollView(
      padding: const EdgeInsets.all(22),
      child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 520), child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Icon(Icons.auto_awesome, color: kavelyntGold, size: 48),
          const SizedBox(height: 14),
          const KText('BIENVENUE DANS KAVELYNT', textAlign: TextAlign.center,
            style: TextStyle(fontSize: 23, fontWeight: FontWeight.w900, letterSpacing: 1.4)),
          const SizedBox(height: 8),
          const KText('Choisis le nom de ton compagnon, puis invoque ton Gardien.',
            textAlign: TextAlign.center, style: TextStyle(color: Colors.white70)),
          const SizedBox(height: 24),
          _panel(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const KText('1. NOM DE TA MASCOTTE', style: TextStyle(color: systemBlue, fontWeight: FontWeight.w900)),
            const SizedBox(height: 10),
            DropdownButtonFormField<String>(
              value: _mascotName,
              decoration: InputDecoration(border: OutlineInputBorder(), labelText: _uiText('Nom définitif')),
              items: names.map((name) => DropdownMenuItem(value: name, child: KText(name))).toList(),
              onChanged: _spinning ? null : (value) { if (value != null) setState(() => _mascotName = value); },
            ),
            const SizedBox(height: 6),
            const KText('Ce nom sera définitif. Seul le fondateur pourra exceptionnellement le modifier.',
              style: TextStyle(color: Colors.white60, fontSize: 12)),
          ])),
          const SizedBox(height: 16),
          _panel(child: Column(children: [
            const KText('2. INVOQUE TON GARDIEN', style: TextStyle(color: systemBlue, fontWeight: FontWeight.w900)),
            const SizedBox(height: 14),
            AnimatedRotation(
              turns: _spinning ? 7 : 0,
              duration: const Duration(milliseconds: 2500),
              curve: Curves.easeOutCubic,
              child: Container(width: 150, height: 150,
                decoration: BoxDecoration(shape: BoxShape.circle,
                  gradient: const SweepGradient(colors: [kavelyntGold, kavelyntPurple, systemBlue, kavelyntGold]),
                  boxShadow: [BoxShadow(color: kavelyntPurple.withOpacity(.35), blurRadius: 28)]),
                child: const Center(child: Icon(Icons.auto_awesome, color: Colors.white, size: 64))),
            ),
            const SizedBox(height: 12),
            const KText('Phénix • Dragon • Griffon', style: TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 6),
            const KText('La roulette attribue un Gardien au hasard. Ton choix sera définitif.',
              textAlign: TextAlign.center, style: TextStyle(color: Colors.white60, fontSize: 12)),
            const SizedBox(height: 16),
            if (_error != null) KText(_error!, style: const TextStyle(color: Colors.redAccent)),
            SizedBox(width: double.infinity, child: FilledButton.icon(
              onPressed: _spinning ? null : _invokeGuardian,
              icon: _spinning ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2)) : const Icon(Icons.casino),
              label: KText(_spinning ? 'La roulette tourne…' : 'Invoquer mon Gardien'),
            )),
          ])),
        ],
      )),
    ))),
  );
}

 
class WelcomeGuideGate extends StatelessWidget {
  const WelcomeGuideGate({super.key, required this.child});
  final Widget child;
  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return child;
    final guideState = FirebaseFirestore.instance
        .collection('users').doc(user.uid)
        .collection('appState').doc('guide');
    return StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
      stream: guideState.snapshots(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(body: Center(child: CircularProgressIndicator(color: systemBlue)));
        }
        if (snapshot.data?.data()?['guideCompleted'] == true) return child;
        return WelcomeGuidePage(onFinish: () async {
          await guideState.set({
            'guideCompleted': true,
            'guideCompletedAt': FieldValue.serverTimestamp(),
          }, SetOptions(merge: true));
        });
      },
    );
  }
}

class WelcomeGuidePage extends StatelessWidget {
  const WelcomeGuidePage({super.key, required this.onFinish});
  final Future<void> Function() onFinish;
  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(child: Center(child: SingleChildScrollView(
      padding: const EdgeInsets.all(22),
      child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 520), child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Icon(Icons.auto_awesome, color: kavelyntGold, size: 48),
          const SizedBox(height: 12),
          const KText('GUIDE DE DÉPART', textAlign: TextAlign.center,
            style: TextStyle(fontSize: 24, fontWeight: FontWeight.w900, letterSpacing: 1.3)),
          const SizedBox(height: 18),
          _guideStep(Icons.account_tree_outlined, 'Organise tes cours', 'Crée tes espaces de cours, puis ajoute les contenus à réviser.'),
          _guideStep(Icons.auto_awesome, 'Travaille avec l’IA', 'Demande des explications, des fiches et des exercices adaptés à tes documents.'),
          _guideStep(Icons.assignment_turned_in_outlined, 'Progresse avec les quêtes', 'Termine tes exercices et tes quêtes pour gagner des PR et monter en rang.'),
          _guideStep(Icons.shield_outlined, 'Ton Gardien t’accompagne', 'Ton Gardien et le nom de ta mascotte sont enregistrés sur ton compte.'),
          const SizedBox(height: 18),
          FilledButton(onPressed: () async {
            try { await onFinish(); } catch (_) {
              ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: KText('Impossible d’enregistrer le guide. Réessaie.')));
            }
          }, child: const KText('Commencer KAVELYNT')),
        ],
      )),
    ))),
  );
}

Widget _guideStep(IconData icon, String title, String detail) => Padding(
  padding: const EdgeInsets.only(bottom: 10),
  child: _panel(child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
    Icon(icon, color: kavelyntGold, size: 28),
    const SizedBox(width: 12),
    Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      KText(title, style: const TextStyle(fontWeight: FontWeight.w900)),
      const SizedBox(height: 4),
      KText(detail, style: const TextStyle(color: Colors.white70)),
    ])),
  ])),
);

class AuthGate extends StatelessWidget {
  const AuthGate({super.key, required this.child, required this.onAuthenticated});
  final Widget child;
  final VoidCallback onAuthenticated;
  @override
  Widget build(BuildContext context) => StreamBuilder<User?>(
    stream: FirebaseAuth.instance.authStateChanges(),
    builder: (context, snapshot) {
      if (snapshot.connectionState == ConnectionState.waiting) {
        return const Scaffold(body: Center(child: CircularProgressIndicator()));
      }
      if (snapshot.data == null) return const FirebaseLoginPage();
      onAuthenticated();
      return child;
    },
  );
}

class FirebaseLoginPage extends StatefulWidget {
  const FirebaseLoginPage({super.key});
  @override
  State<FirebaseLoginPage> createState() => _FirebaseLoginPageState();
}

class _FirebaseLoginPageState extends State<FirebaseLoginPage> {
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _pseudo = TextEditingController();
  String _gender = 'Je préfère ne pas répondre';
  bool _register = false;
  bool _showPassword = false;
  bool _busy = false;
  String? _error;
  Future<void> _submit() async {
    setState(() { _busy = true; _error = null; });
    try {
      final email = _email.text.trim();
      if (_register) {
        final pseudo = _pseudo.text.trim();
        if (pseudo.length < 3 || pseudo.length > 24) throw Exception('Choisis un pseudo de 3 à 24 caractères.');
        final credential = await FirebaseAuth.instance.createUserWithEmailAndPassword(email: email, password: _password.text);
        await credential.user?.updateDisplayName(pseudo);
        if (credential.user != null) {
          await FirebaseFirestore.instance.collection('users').doc(credential.user!.uid).collection('profile').doc('main').set({
            'pseudo': pseudo, 'gender': _gender, 'updatedAt': FieldValue.serverTimestamp(),
          });
        }
      } else {
        await FirebaseAuth.instance.signInWithEmailAndPassword(email: email, password: _password.text);
      }
    } on FirebaseAuthException catch (e) {
      setState(() => _error = e.message ?? e.code);
    } catch (error) { setState(() => _error = error.toString().replaceFirst('Exception: ', '')); }
    if (mounted) setState(() => _busy = false);
  }
  @override
  void dispose() { _email.dispose(); _password.dispose(); _pseudo.dispose(); super.dispose(); }
  @override
  Widget build(BuildContext context) => Scaffold(
    body: Center(child: SingleChildScrollView(padding: const EdgeInsets.all(24), child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 420), child: Column(
      mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        const Icon(Icons.auto_awesome, color: systemBlue, size: 54),
        const SizedBox(height: 16), const KText('KAVELYNT', textAlign: TextAlign.center, style: TextStyle(fontSize: 28, fontWeight: FontWeight.w900, letterSpacing: 3)),
        const SizedBox(height: 8), KText(_register ? 'Créer ton compte' : 'Connexion Firebase', textAlign: TextAlign.center, style: const TextStyle(color: Colors.white70)),
        const SizedBox(height: 24),
        if (_register) ...[
          TextField(controller: _pseudo, textCapitalization: TextCapitalization.none, decoration: InputDecoration(labelText: _uiText('Pseudo (3 à 24 caractères)'), border: OutlineInputBorder())),
          const SizedBox(height: 12),
          DropdownButtonFormField<String>(value: _gender, decoration: InputDecoration(labelText: _uiText('Genre (facultatif)')), items: const ['Je préfère ne pas répondre','Femme','Homme','Autre'].map((v) => DropdownMenuItem(value: v, child: KText(v))).toList(), onChanged: (v) { if (v != null) setState(() => _gender = v); }),
          const SizedBox(height: 12),
        ],
        TextField(controller: _email, keyboardType: TextInputType.emailAddress, decoration: InputDecoration(labelText: _uiText('Adresse e-mail'), border: OutlineInputBorder())),
        const SizedBox(height: 12), TextField(controller: _password, obscureText: !_showPassword, decoration: InputDecoration(labelText: _uiText('Mot de passe'), border: const OutlineInputBorder(), suffixIcon: IconButton(tooltip: _showPassword ? 'Masquer le mot de passe' : 'Afficher le mot de passe', icon: Icon(_showPassword ? Icons.visibility_off : Icons.visibility), onPressed: () => setState(() => _showPassword = !_showPassword)))),
        if (_error != null) Padding(padding: const EdgeInsets.only(top: 12), child: KText(_error!, style: const TextStyle(color: Colors.redAccent))),
        const SizedBox(height: 18), FilledButton(onPressed: _busy ? null : _submit, child: _busy ? const CircularProgressIndicator() : KText(_register ? 'Créer le compte' : 'Se connecter')),
        TextButton(onPressed: _busy ? null : () => setState(() { _register = !_register; _error = null; }), child: KText(_register ? 'J’ai déjà un compte' : 'Créer un compte')),
      ],
    )))),
  );
}

class AssistantChatPage extends StatefulWidget {
  const AssistantChatPage({super.key, required this.mode, required this.style, required this.course, this.courseContext = '', this.assistantName = 'KING', this.language = 'Français', this.conversationMode = 'Études'});
  final String mode;
  final String style;
  final String course;
  final String courseContext;
  final String assistantName;
  final String language;
  final String conversationMode;
  @override
  State<AssistantChatPage> createState() => _AssistantChatPageState();
}

class _AssistantChatPageState extends State<AssistantChatPage> {
  static const String workerUrl = 'https://studymind-assistant-2026.kayumbagradel05.workers.dev';
  final _controller = TextEditingController();
  final List<Map<String, String>> _messages = [];
  bool _sending = false;
  bool _loadingHistory = true;
  String? _error;
  String _userPseudo = 'Moi';
  String? _userPhotoUrl;
  String? _userPhotoData;
  ImageProvider<Object>? get _userImage => _userPhotoData != null ? MemoryImage(base64Decode(_userPhotoData!)) as ImageProvider<Object> : (_userPhotoUrl == null ? null : NetworkImage(_userPhotoUrl!) as ImageProvider<Object>);

  CollectionReference<Map<String, dynamic>>? get _chatMessages {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return null;
    return FirebaseFirestore.instance.collection('users').doc(uid).collection('assistantChats').doc('main').collection('messages');
  }

  @override
  void initState() {
    super.initState();
    _loadHistory();
    _loadUserProfile();
  }

  Future<void> _loadUserProfile() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;
    try {
      final snapshot = await FirebaseFirestore.instance.collection('users').doc(user.uid).get();
      final profile = await FirebaseFirestore.instance.collection('users').doc(user.uid).collection('profile').doc('main').get();
      if (!mounted) return;
      setState(() {
        _userPseudo = user.displayName ?? profile.data()?['pseudo']?.toString() ?? snapshot.data()?['pseudo']?.toString() ?? 'Moi';
        _userPhotoUrl = profile.data()?['photoUrl']?.toString() ?? snapshot.data()?['photoUrl']?.toString();
        _userPhotoData = profile.data()?['photoData']?.toString();
      });
    } catch (_) {
      if (mounted) setState(() => _userPseudo = user.displayName ?? 'Moi');
    }
  }

  String? get _localChatKey {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    return uid == null ? null : 'assistantChatHistory_$uid';
  }

  Future<void> _writeLocalHistory(List<Map<String, String>> messages) async {
    final key = _localChatKey;
    if (key == null) return;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(key, jsonEncode(messages));
  }

  Future<void> _loadHistory() async {
    try {
      final key = _localChatKey;
      if (key != null) {
        final prefs = await SharedPreferences.getInstance();
        final cached = prefs.getString(key);
        if (cached != null) {
          final decoded = jsonDecode(cached);
          if (decoded is List) {
            final localMessages = decoded.whereType<Map>().map((item) => {
              'role': item['role']?.toString() ?? 'assistant',
              'text': item['text']?.toString() ?? '',
            }).toList();
            if (mounted && localMessages.isNotEmpty) setState(() { _messages..clear()..addAll(localMessages); });
          }
        }
      }
      final ref = _chatMessages;
      if (ref == null) return;
      final snapshot = await ref.orderBy('createdAt').get();
      if (!mounted) return;
      if (snapshot.docs.isNotEmpty) {
        final cloudMessages = snapshot.docs.map((doc) => {
          'role': doc.data()['role']?.toString() ?? 'assistant',
          'text': doc.data()['text']?.toString() ?? '',
        }).toList();
        final merged = _messages.map((item) => Map<String, String>.from(item)).toList();
        final localCounts = <String, int>{};
        final cloudCounts = <String, int>{};
        String messageKey(Map<String, String> item) => '${item['role']}::${item['text']}';
        for (final item in _messages) {
          final key = messageKey(item);
          localCounts[key] = (localCounts[key] ?? 0) + 1;
        }
        for (final item in cloudMessages) {
          final key = messageKey(item);
          cloudCounts[key] = (cloudCounts[key] ?? 0) + 1;
          if (cloudCounts[key]! > (localCounts[key] ?? 0)) merged.add(item);
        }
        setState(() { _messages..clear()..addAll(merged); });
        await _writeLocalHistory(merged);
      }
    } catch (error) {
      debugPrint('Kavelynt chat history load failed: $error');
      if (mounted && _messages.isEmpty) setState(() => _error = 'Historique non chargé depuis le cloud. Vérifie ta connexion ; une copie locale sera utilisée si elle existe.');
    } finally {
      if (mounted) setState(() => _loadingHistory = false);
    }
  }

  Future<void> _saveChatMessage(String role, String text) async {
    final local = _messages.map((item) => Map<String, String>.from(item)).toList();
    await _writeLocalHistory(local);
    final ref = _chatMessages;
    if (ref == null) throw Exception('Connecte-toi pour synchroniser cette conversation. Une copie locale est conservée.');
    try {
      await ref.add({'role': role, 'text': text, 'createdAt': FieldValue.serverTimestamp()});
    } catch (error) {
      debugPrint('Kavelynt cloud chat save failed; local copy retained: $error');
      if (mounted) setState(() => _error = 'Conversation conservée sur cet appareil ; synchronisation cloud à réessayer.');
    }
  }

  Future<void> _send() async {
    final question = _controller.text.trim();
    if (question.isEmpty || _sending) return;
    _controller.clear();
    setState(() { _messages.add({'role':'user','text':question}); _sending = true; _error = null; });
    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user == null) throw Exception('Connecte-toi à ton compte Firebase.');
      try {
        await _saveChatMessage('user', question);
      } catch (error) {
        debugPrint('Kavelynt user chat message not saved to cloud: $error');
      }
      final token = await user.getIdToken(true);
      final response = await http.post(Uri.parse('$workerUrl/api/chat'),
        headers: {'Content-Type':'application/json','Authorization':'Bearer $token'},
        body: jsonEncode({'message':question,'mode':widget.mode,'style':widget.style,'course':widget.course,'assistantName':widget.assistantName,'context':widget.courseContext,'language':widget.language,'conversationMode':widget.conversationMode})).timeout(const Duration(seconds: 70));
      Map<String, dynamic> data;
      try {
        final decoded = jsonDecode(response.body);
        data = decoded is Map<String, dynamic> ? decoded : <String, dynamic>{};
      } catch (_) {
        throw Exception('Réponse du serveur illisible (HTTP ${response.statusCode}).');
      }
      if (response.statusCode < 200 || response.statusCode >= 300) {
        final code = data['code']?.toString() ?? '';
        if (code == 'AI_QUOTA_EXCEEDED') {
          throw Exception('KING a atteint temporairement la limite de requêtes IA. Tes messages sont conservés. Réessaie plus tard.');
        }
        if (code == 'AI_PROVIDER_UNAVAILABLE') {
          throw Exception('Le service IA est momentanément indisponible. Réessaie dans quelques instants.');
        }
        throw Exception('Impossible de contacter l’assistant pour le moment. Vérifie ta connexion puis réessaie.');
      }
      final answer = data['answer']?.toString() ?? '';
      if (answer.isEmpty) throw Exception('Gemini a renvoyé une réponse vide.');
      try {
        await _saveChatMessage('assistant', answer);
      } catch (error) {
        debugPrint('Kavelynt assistant chat message not saved to cloud: $error');
      }
      if (mounted) setState(() => _messages.add({'role':'assistant','text':answer}));
    } catch (e) { if (mounted) setState(() => _error = e.toString().replaceFirst('Exception: ','')); }
    if (mounted) setState(() => _sending = false);
  }
  @override
  void dispose() { _controller.dispose(); super.dispose(); }
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      automaticallyImplyLeading: false,
      leading: IconButton(
        tooltip: _uiText('Retour'),
        icon: const Icon(Icons.arrow_back),
        onPressed: () {
          final navigator = Navigator.of(context);
          if (navigator.canPop()) navigator.pop();
        },
      ),
      title: KText('Kavelynt • ${widget.assistantName}'),
      actions: const [],
    ),
    body: Column(children:[
      if (_loadingHistory) const LinearProgressIndicator(),
      Expanded(child: _messages.isEmpty ? Center(child: KText('Pose une question à ${widget.assistantName}. Le contenu de ta matière sera transmis si disponible.')) : ListView.builder(padding:const EdgeInsets.all(16), itemCount:_messages.length, itemBuilder:(context,index){ final m=_messages[index]; final mine=m['role']=='user'; return Align(alignment:mine?Alignment.centerRight:Alignment.centerLeft, child: Container(margin:const EdgeInsets.symmetric(vertical:6), padding:const EdgeInsets.all(12), constraints:const BoxConstraints(maxWidth:340), decoration:BoxDecoration(color:mine?const Color(0xFF124A68):panelBlue,borderRadius:BorderRadius.circular(14)), child: mine ? Row(mainAxisSize:MainAxisSize.min, crossAxisAlignment:CrossAxisAlignment.start, children:[CircleAvatar(radius:13,backgroundImage:_userImage,child:_userImage == null ? const Icon(Icons.person,size:15) : null),const SizedBox(width:8),Flexible(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[KText(_userPseudo,style:const TextStyle(fontSize:10,fontWeight:FontWeight.bold,color:Colors.white70)),const SizedBox(height:3),KText(m['text']??'')]))]) : KText(m['text']??'')));})),
      if (_error != null) Padding(padding:const EdgeInsets.symmetric(horizontal:12), child:KText(_error!,style:const TextStyle(color:Colors.redAccent))),
      if (_sending) const LinearProgressIndicator(),
      SafeArea(top:false, child:Padding(padding:const EdgeInsets.all(12), child:Row(children:[Expanded(child:TextField(controller:_controller,minLines:1,maxLines:4,enabled:!_sending,onSubmitted:(_)=>_send(),decoration:InputDecoration(hintText: _uiText('Écris ta question…'),border:OutlineInputBorder()))),const SizedBox(width:8),IconButton.filled(onPressed:_sending?null:_send,icon:const Icon(Icons.send))]))),
    ]),
  );
}