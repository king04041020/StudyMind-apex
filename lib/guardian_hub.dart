import 'dart:convert';
import 'dart:math' as math;
import 'package:http/http.dart' as http;
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'app_text.dart';

const _founderUid = 'npOeGPmuHXQtQbkJZqcJwWz71y62';

Future<bool> _fetchFounderStatus() async {
  final user = FirebaseAuth.instance.currentUser;
  if (user == null) return false;
  try {
    final token = await user.getIdToken();
    if (token == null || token.isEmpty) return false;
    final response = await http.post(
      Uri.parse('https://studymind-assistant-2026.kayumbagradel05.workers.dev/api/founder/status'),
      headers: {'Content-Type': 'application/json', 'Authorization': 'Bearer $token'},
      body: '{}',
    ).timeout(const Duration(seconds: 12));
    if (response.statusCode != 200) return false;
    final data = jsonDecode(response.body);
    return data is Map && data['isFounder'] == true;
  } catch (_) {
    return false;
  }
}


const _guardianElements = <String, int>{
  'Feu': 18, 'Eau': 16, 'Glace': 15, 'Foudre': 12, 'Terre': 11,
  'Vent': 10, 'Lumière': 7, 'Ténèbres': 5, 'Nature': 4, 'Arcanique': 2,
};

class GuardianHubPage extends StatefulWidget {
  const GuardianHubPage({super.key});
  @override
  State<GuardianHubPage> createState() => _GuardianHubPageState();
}

class _GuardianHubPageState extends State<GuardianHubPage> {
  bool _busy = false;
  bool _isFounder = false;
  bool _checkingFounder = true;
  String? _message;
  String? _error;
  final _random = math.Random.secure();

  @override
  void initState() {
    super.initState();
    _isFounder = FirebaseAuth.instance.currentUser?.uid == _founderUid;
    _checkingFounder = false;
    _ensureGuardianState();
    _loadFounderStatus();
  }

  Future<void> _loadFounderStatus() async {
    final status = await _fetchFounderStatus();
    if (mounted) {
      setState(() {
        _isFounder = status || FirebaseAuth.instance.currentUser?.uid == _founderUid;
        _checkingFounder = false;
      });
    }
  }

  Future<void> _ensureGuardianState() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;
    if (mounted) setState(() { _busy = true; _error = null; });
    try {
      final existing = await _state.get();
      if (!existing.exists) {
        await _state.set(await _initialState());
      }
    } catch (e) {
      debugPrint('KAVELYNT guardian initialization failed: $e');
      if (mounted) {
        setState(() => _error = 'Initialisation du Gardien impossible. Vérifie ta connexion puis réessaie.');
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  String get _uid => FirebaseAuth.instance.currentUser!.uid;
  DocumentReference<Map<String, dynamic>> get _state =>
      FirebaseFirestore.instance.collection('users').doc(_uid)
          .collection('guardianState').doc('main');
  DocumentReference<Map<String, dynamic>> get _identity =>
      FirebaseFirestore.instance.collection('users').doc(_uid)
          .collection('systemIdentity').doc('main');

  Future<Map<String, dynamic>> _initialState() async {
    final identity = await _identity.get();
    final storedSpecies = identity.data()?['guardian']?.toString() ?? 'Dragon';
    const allowedSpecies = ['Dragon', 'Phénix', 'Griffon'];
    final species = allowedSpecies.contains(storedSpecies) ? storedSpecies : 'Dragon';
    return {
      'species': species,
      // The onboarding roulette already consumed the ordinary user's species draw.
      'speciesDraws': 1,
      'elements': <String>[],
      'elementCount': 1,
      'elementDraws': 0,
      'numberOfElementsDraws': 0,
      'bonusSpeciesDraws': 0,
      'bonusElementDraws': 0,
      'bonusNumberDraws': 0,
      'updatedAt': FieldValue.serverTimestamp(),
    };
  }

  Future<void> _run(String label, Future<void> Function() action) async {
    if (_busy) return;
    setState(() { _busy = true; _message = null; _error = null; });
    try {
      await action();
      if (mounted) setState(() => _message = label);
    } catch (e) {
      if (mounted) setState(() => _error = e.toString().replaceFirst('Exception: ', ''));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _chooseGuardian() async {
    if (!_isFounder || _busy) return;
    final current = await _state.get();
    final currentData = current.data() ?? await _initialState();
    final selection = await showDialog<Map<String, dynamic>>(
      context: context,
      builder: (dialogContext) {
        String species = currentData['species']?.toString() ?? 'Dragon';
        int elementCount = ((currentData['elementCount'] as num?)?.toInt() ?? 1).clamp(1, 2);
        final selected = <String>{
          ...((currentData['elements'] as List?)?.map((e) => e.toString()) ?? const <String>[]),
        };
        return StatefulBuilder(
          builder: (context, refresh) => AlertDialog(
            title: const KavelyntText('Choisir mon Gardien'),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const KavelyntText('Espèce'),
                  const SizedBox(height: 6),
                  DropdownButtonFormField<String>(
                    value: species,
                    items: const ['Dragon', 'Phénix', 'Griffon']
                        .map((value) => DropdownMenuItem(value: value, child: KavelyntText(value)))
                        .toList(),
                    onChanged: (value) {
                      if (value != null) refresh(() => species = value);
                    },
                  ),
                  const SizedBox(height: 18),
                  const KavelyntText('Nombre d’éléments'),
                  const SizedBox(height: 6),
                  DropdownButtonFormField<int>(
                    value: elementCount,
                    items: const [
                      DropdownMenuItem(value: 1, child: KavelyntText('1 élément')),
                      DropdownMenuItem(value: 2, child: KavelyntText('2 éléments')),
                    ],
                    onChanged: (value) {
                      if (value == null) return;
                      refresh(() {
                        elementCount = value;
                        while (selected.length > elementCount) {
                          selected.remove(selected.last);
                        }
                      });
                    },
                  ),
                  const SizedBox(height: 18),
                  const KavelyntText('Choisis ton ou tes éléments'),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 4,
                    children: _guardianElements.keys.map((element) {
                      final active = selected.contains(element);
                      return FilterChip(
                        label: KavelyntText(element),
                        selected: active,
                        onSelected: (enabled) => refresh(() {
                          if (enabled) {
                            if (selected.length < elementCount) selected.add(element);
                          } else {
                            selected.remove(element);
                          }
                        }),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 8),
                  KavelyntText('Éléments sélectionnés : ${selected.length}/$elementCount'),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(dialogContext),
                child: const KavelyntText('Annuler'),
              ),
              FilledButton(
                onPressed: selected.length != elementCount
                    ? null
                    : () => Navigator.pop(dialogContext, {
                        'species': species,
                        'elementCount': elementCount,
                        'elements': selected.toList(),
                      }),
                child: const KavelyntText('Enregistrer'),
              ),
            ],
          ),
        );
      },
    );
    if (selection == null || !mounted) return;
    await _run('Ton Gardien personnalisé a été enregistré.', () async {
      await FirebaseFirestore.instance.runTransaction((tx) async {
        final snap = await tx.get(_state);
        final values = {
          'species': selection['species'],
          'elementCount': selection['elementCount'],
          'elements': selection['elements'],
          'updatedAt': FieldValue.serverTimestamp(),
        };
        if (snap.exists) {
          tx.update(_state, values);
        } else {
          tx.set(_state, {...await _initialState(), ...values});
        }
      });
    });
  }

  Future<void> _drawSpecies() => _run('Tirage du Gardien effectué.', () async {
    const species = ['Dragon', 'Phénix', 'Griffon'];
    await FirebaseFirestore.instance.runTransaction((tx) async {
      final snap = await tx.get(_state);
      final data = snap.data() ?? await _initialState();
      final used = (data['speciesDraws'] as num?)?.toInt() ?? 1;
      final bonus = (data['bonusSpeciesDraws'] as num?)?.toInt() ?? 0;
      if (!_isFounder && used >= 1 + bonus) throw Exception('Ton tirage de forme est déjà utilisé.');
      final next = species[_random.nextInt(species.length)];
      final updated = {...data, 'species': next, 'speciesDraws': used + 1,
        'updatedAt': FieldValue.serverTimestamp()};
      if (snap.exists) { tx.update(_state, updated); } else { tx.set(_state, updated); }
    });
  });

  Future<void> _drawElementCount() => _run('Nombre d’éléments tiré.', () async {
    await FirebaseFirestore.instance.runTransaction((tx) async {
      final snap = await tx.get(_state);
      final data = snap.data() ?? await _initialState();
      final used = (data['numberOfElementsDraws'] as num?)?.toInt() ?? 0;
      final bonus = (data['bonusNumberDraws'] as num?)?.toInt() ?? 0;
      if (!_isFounder && used >= 3 + bonus) throw Exception('Tu as utilisé tes 3 tirages du nombre d’éléments.');
      final count = _random.nextInt(100) < 5 ? 2 : 1;
      final updated = {...data, 'elementCount': count,
        'numberOfElementsDraws': used + 1, 'elements': <String>[],
        'updatedAt': FieldValue.serverTimestamp()};
      if (snap.exists) { tx.update(_state, updated); } else { tx.set(_state, updated); }
    });
  });

  String _weightedElement(Set<String> excluded) {
    final available = _guardianElements.entries.where((e) => !excluded.contains(e.key)).toList();
    final total = available.fold<int>(0, (sum, e) => sum + e.value);
    var pick = _random.nextInt(total);
    for (final entry in available) {
      pick -= entry.value;
      if (pick < 0) return entry.key;
    }
    return available.last.key;
  }

  Future<void> _drawElements() => _run('Tirage élémentaire effectué.', () async {
    await FirebaseFirestore.instance.runTransaction((tx) async {
      final snap = await tx.get(_state);
      final data = snap.data() ?? await _initialState();
      final used = (data['elementDraws'] as num?)?.toInt() ?? 0;
      final bonus = (data['bonusElementDraws'] as num?)?.toInt() ?? 0;
      if (!_isFounder && used >= 3 + bonus) throw Exception('Tu as utilisé tes 3 tirages élémentaires.');
      final count = ((data['elementCount'] as num?)?.toInt() ?? 1).clamp(1, 2);
      final chosen = <String>{};
      while (chosen.length < count) { chosen.add(_weightedElement(chosen)); }
      final updated = {...data, 'elements': chosen.toList(),
        'elementDraws': used + 1, 'updatedAt': FieldValue.serverTimestamp()};
      if (snap.exists) { tx.update(_state, updated); } else { tx.set(_state, updated); }
    });
  });

  @override
  Widget build(BuildContext context) {
    if (FirebaseAuth.instance.currentUser == null) {
      return const Center(child: KavelyntText('Connecte-toi pour accéder à ton Gardien.'));
    }
    return StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
      stream: _state.snapshots(),
      builder: (context, snapshot) {
        final data = snapshot.data?.data() ?? <String, dynamic>{};
        final species = translateKavelyntUi(data['species']?.toString() ?? 'Chargement…');
        final elements = (data['elements'] as List?)?.map((e) => translateKavelyntUi(e.toString())).toList() ?? <String>[];
        final count = (data['elementCount'] as num?)?.toInt() ?? 1;
        final speciesUsed = (data['speciesDraws'] as num?)?.toInt() ?? 1;
        final elementUsed = (data['elementDraws'] as num?)?.toInt() ?? 0;
        final numberUsed = (data['numberOfElementsDraws'] as num?)?.toInt() ?? 0;
        final speciesBonus = (data['bonusSpeciesDraws'] as num?)?.toInt() ?? 0;
        final elementBonus = (data['bonusElementDraws'] as num?)?.toInt() ?? 0;
        final numberBonus = (data['bonusNumberDraws'] as num?)?.toInt() ?? 0;
        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            const KavelyntText('GARDIEN', style: TextStyle(fontSize: 24, fontWeight: FontWeight.w900, letterSpacing: 2)),
            const KavelyntText('Ton compagnon • ton identité • ton évolution', style: TextStyle(color: Colors.white70)),
            const SizedBox(height: 16),
            Card(child: Padding(padding: const EdgeInsets.all(18), child: Column(children: [
              const Icon(Icons.shield_moon, size: 64, color: Color(0xFFFFC83D)),
              KavelyntText(species, style: const TextStyle(fontSize: 25, fontWeight: FontWeight.bold)),
              KavelyntText(elements.isEmpty ? 'Aucun élément attribué' : elements.join(' + '),
                style: const TextStyle(color: Color(0xFFB45CFF), fontSize: 18, fontWeight: FontWeight.bold)),
              KavelyntText('Affinité : $count élément(s)'),
            ]))),
            if (_message != null) KavelyntText(_message!, style: const TextStyle(color: Colors.greenAccent)),
            if (_error != null) KavelyntText(_error!, style: const TextStyle(color: Colors.redAccent)),
            const SizedBox(height: 8),
            if (_isFounder)
              Card(
                child: ListTile(
                  title: const KavelyntText('Configuration du Gardien'),
                  subtitle: const KavelyntText('Choisis directement son espèce, son nombre d’éléments et ses éléments. Aucun tirage consommé.'),
                  trailing: FilledButton(
                    onPressed: _busy ? null : _chooseGuardian,
                    child: const KavelyntText('Choisir'),
                  ),
                ),
              )
            else ...[
              _drawCard('Forme du Gardien', 'Dragon • Phénix • Griffon',
                'Tirages : $speciesUsed / ${1 + speciesBonus}',
                _drawSpecies, speciesUsed >= 1 + speciesBonus),
              _drawCard('Nombre d’éléments', '95 % : un élément • 5 % : deux éléments',
                'Tirages : $numberUsed / ${3 + numberBonus}',
                _drawElementCount, numberUsed >= 3 + numberBonus),
              _drawCard('Éléments', 'Feu, Eau, Glace, Foudre, Terre, Vent, Lumière, Ténèbres, Nature, Arcanique',
                'Tirages : $elementUsed / ${3 + elementBonus}',
                _drawElements, elementUsed >= 3 + elementBonus),
            ],
            const SizedBox(height: 12),
            OutlinedButton.icon(onPressed: () => Navigator.push(context,
              MaterialPageRoute(builder: (_) => const SpecialCodePage())),
              icon: const Icon(Icons.confirmation_number_outlined), label: const KavelyntText('Codes spéciaux')),
            OutlinedButton.icon(onPressed: () => Navigator.push(context,
              MaterialPageRoute(builder: (_) => const KavelyntNotificationsPage())),
              icon: const Icon(Icons.notifications_active_outlined), label: const KavelyntText('Notifications')),
            if (_isFounder) FilledButton.icon(onPressed: () => Navigator.push(context,
              MaterialPageRoute(builder: (_) => const GuardianCommandCenterPage())),
              icon: const Icon(Icons.admin_panel_settings), label: const KavelyntText('Centre de commandement')),
            if (_busy) const LinearProgressIndicator(),
          ],
        );
      },
    );
  }

  Widget _drawCard(String title, String description, String count, VoidCallback action, bool disabled) =>
    Card(child: ListTile(
      title: KavelyntText(title, style: const TextStyle(fontWeight: FontWeight.bold)),
      subtitle: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
        KavelyntText(description),
        KavelyntText(count),
      ]),
      isThreeLine: true,
      trailing: FilledButton(onPressed: _busy || disabled ? null : action,
        child: const KavelyntText('Tirer')),
    ));
}

class SpecialCodePage extends StatefulWidget {
  const SpecialCodePage({super.key});
  @override
  State<SpecialCodePage> createState() => _SpecialCodePageState();
}
class _SpecialCodePageState extends State<SpecialCodePage> {
  final _controller = TextEditingController();
  bool _busy = false;
  String? _result;
  String? _error;
  String get _uid => FirebaseAuth.instance.currentUser!.uid;

  Future<void> _redeem() async {
    final code = _controller.text.trim().toLowerCase();
    if (code.isEmpty || _busy) return;
    setState(() { _busy = true; _error = null; _result = null; });
    try {
      final db = FirebaseFirestore.instance;
      final codeRef = db.collection('systemCodes').doc(code);
      final redemptionRef = db.collection('users').doc(_uid).collection('codeRedemptions').doc(code);
      final stateRef = db.collection('users').doc(_uid).collection('guardianState').doc('main');
      await db.runTransaction((tx) async {
        final codeSnap = await tx.get(codeRef);
        final redemption = await tx.get(redemptionRef);
        final stateSnap = await tx.get(stateRef);
        if (!codeSnap.exists) throw Exception('Code inconnu.');
        if (redemption.exists) throw Exception('Ce code a déjà été utilisé sur ton compte.');
        final data = codeSnap.data()!;
        final now = DateTime.now();
        if (data['active'] != true) throw Exception('Ce code est désactivé.');
        final start = (data['startsAt'] as Timestamp?)?.toDate();
        final end = (data['expiresAt'] as Timestamp?)?.toDate();
        if (start != null && now.isBefore(start)) throw Exception('Ce code n’est pas encore actif.');
        if (end != null && now.isAfter(end)) throw Exception('Ce code a expiré.');
        final maxUses = (data['maxUses'] as num?)?.toInt() ?? 0;
        final totalUses = (data['totalUses'] as num?)?.toInt() ?? 0;
        if (maxUses > 0 && totalUses >= maxUses) throw Exception('Le nombre maximal d’utilisations est atteint.');
        final audience = data['audience']?.toString() ?? 'all';
        if (audience == 'founder' && _uid != _founderUid) throw Exception('Ce code est réservé au fondateur.');
        if (audience == 'users' && _uid == _founderUid) throw Exception('Ce code est réservé aux autres utilisateurs.');
        if (audience == 'selected' && !((data['allowedUserIds'] as List?)?.contains(_uid) ?? false)) throw Exception('Ce code ne t’est pas destiné.');
        final state = stateSnap.data() ?? <String, dynamic>{};
        final benefit = data['benefit']?.toString() ?? 'reset_all';
        final updated = {...state};
        if (benefit == 'reset_all' || benefit == 'reset_species') updated['speciesDraws'] = 0;
        if (benefit == 'reset_all' || benefit == 'reset_elements') updated['elementDraws'] = 0;
        if (benefit == 'reset_all' || benefit == 'reset_number') updated['numberOfElementsDraws'] = 0;
        if (benefit == 'bonus_species') updated['bonusSpeciesDraws'] = ((state['bonusSpeciesDraws'] as num?)?.toInt() ?? 0) + 1;
        if (benefit == 'bonus_elements') updated['bonusElementDraws'] = ((state['bonusElementDraws'] as num?)?.toInt() ?? 0) + 1;
        if (benefit == 'bonus_number') updated['bonusNumberDraws'] = ((state['bonusNumberDraws'] as num?)?.toInt() ?? 0) + 1;
        updated['lastRedeemedCode'] = code;
        updated['updatedAt'] = FieldValue.serverTimestamp();
        if (stateSnap.exists) { tx.update(stateRef, updated); } else { tx.set(stateRef, {...await _initialStateForCode(db, _uid), ...updated}); }
        tx.update(codeRef, {'totalUses': totalUses + 1});
        tx.set(redemptionRef, {'codeId': code, 'benefit': benefit, 'redeemedAt': FieldValue.serverTimestamp()});
      });
      setState(() => _result = 'Code activé. Son avantage est enregistré sur ton compte.');
    } catch (e) {
      setState(() => _error = e.toString().replaceFirst('Exception: ', ''));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<Map<String, dynamic>> _initialStateForCode(FirebaseFirestore db, String uid) async {
    final identity = await db.collection('users').doc(uid).collection('systemIdentity').doc('main').get();
    return {'species': identity.data()?['guardian']?.toString() ?? 'Dragon',
      'speciesDraws': 1, 'elements': <String>[], 'elementCount': 1,
      'elementDraws': 0, 'numberOfElementsDraws': 0,
      'bonusSpeciesDraws': 0, 'bonusElementDraws': 0, 'bonusNumberDraws': 0};
  }

  @override
  void dispose() { _controller.dispose(); super.dispose(); }
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const KavelyntText('Codes spéciaux')),
    body: Padding(padding: const EdgeInsets.all(20), child: Column(children: [
      const KavelyntText('Saisis un code créé par le fondateur pour activer un avantage.'),
      const SizedBox(height: 14),
      TextField(controller: _controller, textCapitalization: TextCapitalization.none,
        decoration: const InputDecoration(labelText: 'Code spécial', border: OutlineInputBorder())),
      const SizedBox(height: 12),
      SizedBox(width: double.infinity, child: FilledButton(onPressed: _busy ? null : _redeem,
        child: KavelyntText(_busy ? 'Vérification…' : 'Activer le code'))),
      if (_result != null) KavelyntText(_result!, style: const TextStyle(color: Colors.greenAccent)),
      if (_error != null) KavelyntText(_error!, style: const TextStyle(color: Colors.redAccent)),
    ])),
  );
}

class GuardianCommandCenterPage extends StatefulWidget {
  const GuardianCommandCenterPage({super.key});
  @override
  State<GuardianCommandCenterPage> createState() => _GuardianCommandCenterPageState();
}
class _GuardianCommandCenterPageState extends State<GuardianCommandCenterPage> {
  final _code = TextEditingController();
  final _announcement = TextEditingController();
  String _announcementType = 'message';
  DateTime? _announcementStartsAt;
  DateTime? _announcementExpiresAt;
  String _benefit = 'reset_all';
  String _audience = 'all';
  int _maxUses = 100;
  DateTime? _startsAt;
  DateTime? _expiresAt;
  final _targetUids = TextEditingController();
  bool _busy = false;
  String? _status;
  bool _founder = false;
  bool _checkingFounder = true;

  @override
  void initState() {
    super.initState();
    _verifyFounder();
  }

  Future<void> _verifyFounder() async {
    final localFounder = FirebaseAuth.instance.currentUser?.uid == _founderUid;
    if (mounted) setState(() { _founder = localFounder; _checkingFounder = false; });
    final status = await _fetchFounderStatus();
    if (mounted) {
      setState(() {
        _founder = localFounder || status;
        _checkingFounder = false;
      });
    }
  }

  Future<void> _createCode() async {
    if (!_founder || _code.text.trim().isEmpty || _busy) return;
    setState(() { _busy = true; _status = null; });
    try {
      if (_startsAt != null && _expiresAt != null && _expiresAt!.isBefore(_startsAt!)) throw Exception('La date d’expiration doit être après la date de début.');
      if (_audience == 'selected' && _targetUids.text.trim().isEmpty) throw Exception('Ajoute au moins un UID autorisé.');
      final id = _code.text.trim().toLowerCase().replaceAll(RegExp(r'[^a-z0-9_-]'), '');
      if (id.length < 4 || id.length > 40) throw Exception('Le code doit contenir 4 à 40 caractères.');
      await FirebaseFirestore.instance.collection('systemCodes').doc(id).set({
        'codeId': id, 'benefit': _benefit, 'audience': _audience,
        'active': true, 'maxUses': _maxUses, 'totalUses': 0,
        'perAccountLimit': 1,
        'startsAt': _startsAt == null ? null : Timestamp.fromDate(_startsAt!),
        'expiresAt': _expiresAt == null ? null : Timestamp.fromDate(_expiresAt!),
        'allowedUserIds': _audience == 'selected' ? _targetUids.text.split(RegExp(r'[,;\s]+')).where((v) => v.trim().isNotEmpty).map((v) => v.trim()).toList() : <String>[],
        'createdAt': FieldValue.serverTimestamp(),
      });
      setState(() => _status = 'Code $id créé.');
      _code.clear();
    } catch (e) { setState(() => _status = e.toString()); }
    finally { if (mounted) setState(() => _busy = false); }
  }

  Future<void> _publishAnnouncement() async {
    if (!_founder || _announcement.text.trim().isEmpty || _busy) return;
    setState(() { _busy = true; _status = null; });
    try {
      if (_announcementStartsAt != null && _announcementExpiresAt != null && _announcementExpiresAt!.isBefore(_announcementStartsAt!)) throw Exception('La fin de l’événement doit suivre son début.');
      final user = FirebaseAuth.instance.currentUser;
      final token = await user?.getIdToken();
      if (user == null || token == null || token.isEmpty) throw Exception('Connexion Firebase requise.');
      final response = await http.post(
        Uri.parse('https://studymind-assistant-2026.kayumbagradel05.workers.dev/api/push/announcement'),
        headers: {'Content-Type': 'application/json', 'Authorization': 'Bearer $token'},
        body: jsonEncode({
          'message': _announcement.text.trim().substring(0, math.min(1200, _announcement.text.trim().length)),
          'announcementType': _announcementType,
          'startsAt': _announcementStartsAt?.millisecondsSinceEpoch,
          'expiresAt': _announcementExpiresAt?.millisecondsSinceEpoch,
        }),
      ).timeout(const Duration(seconds: 45));
      final data = jsonDecode(response.body);
      if (response.statusCode != 200 || data is! Map) {
        throw Exception(data is Map ? (data['error']?.toString() ?? 'Envoi de l’annonce impossible.') : 'Réponse du serveur invalide.');
      }
      _announcement.clear();
      final scheduled = data['scheduled'] == true;
      setState(() => _status = scheduled
          ? 'Annonce enregistrée : elle sera envoyée à tous au début prévu.'
          : 'Annonce envoyée aux appareils enregistrés et ajoutée au centre de notifications.');
    } catch (e) { setState(() => _status = e.toString()); }
    finally { if (mounted) setState(() => _busy = false); }
  }

  Future<void> _pickAnnouncementDate(bool start) async {
    final initial = (start ? _announcementStartsAt : _announcementExpiresAt) ?? DateTime.now();
    final picked = await showDatePicker(context: context, initialDate: initial,
      firstDate: DateTime(2026), lastDate: DateTime(2040));
    if (picked != null) setState(() { if (start) { _announcementStartsAt = picked; } else { _announcementExpiresAt = picked; } });
  }

  Future<void> _pickDate(bool start) async {
    final initial = (start ? _startsAt : _expiresAt) ?? DateTime.now();
    final picked = await showDatePicker(context: context, initialDate: initial,
      firstDate: DateTime(2026), lastDate: DateTime(2040));
    if (picked != null) setState(() { if (start) { _startsAt = picked; } else { _expiresAt = picked; } });
  }

  @override
  void dispose() { _code.dispose(); _announcement.dispose(); _targetUids.dispose(); super.dispose(); }
  @override
  Widget build(BuildContext context) {
    if (_checkingFounder) return const Scaffold(body: Center(child: CircularProgressIndicator()));
    if (!_founder) return const Scaffold(body: Center(child: KavelyntText('Accès réservé au fondateur.')));
    return Scaffold(appBar: AppBar(title: const KavelyntText('Centre de commandement')),
      body: ListView(padding: const EdgeInsets.all(16), children: [
        const KavelyntText('CODES SPÉCIAUX', style: TextStyle(fontWeight: FontWeight.bold, color: Color(0xFFB45CFF))),
        TextField(controller: _code, decoration: const InputDecoration(labelText: 'Identifiant du code')),
        DropdownButtonFormField<String>(value: _benefit, decoration: const InputDecoration(labelText: 'Avantage'),
          items: const [
            DropdownMenuItem(value: 'reset_all', child: KavelyntText('Réinitialiser tous les tirages')),
            DropdownMenuItem(value: 'reset_species', child: KavelyntText('Réinitialiser tirage de forme')),
            DropdownMenuItem(value: 'reset_elements', child: KavelyntText('Réinitialiser tirages élémentaires')),
            DropdownMenuItem(value: 'reset_number', child: KavelyntText('Réinitialiser tirages du nombre d’éléments')),
            DropdownMenuItem(value: 'bonus_species', child: KavelyntText('Bonus : un tirage de forme')),
            DropdownMenuItem(value: 'bonus_elements', child: KavelyntText('Bonus : un tirage élémentaire')),
            DropdownMenuItem(value: 'bonus_number', child: KavelyntText('Bonus : un tirage du nombre d’éléments')),
          ], onChanged: (v) { if (v != null) setState(() => _benefit = v); }),
        DropdownButtonFormField<String>(value: _audience, decoration: const InputDecoration(labelText: 'Public'),
          items: const [DropdownMenuItem(value: 'all', child: KavelyntText('Tous')), DropdownMenuItem(value: 'users', child: KavelyntText('Utilisateurs')), DropdownMenuItem(value: 'founder', child: KavelyntText('Fondateur')), DropdownMenuItem(value: 'selected', child: KavelyntText('UID sélectionnés'))],
          onChanged: (v) { if (v != null) setState(() => _audience = v); }),
        DropdownButtonFormField<int>(value: _maxUses, decoration: const InputDecoration(labelText: 'Nombre maximal d’utilisations'),
          items: const [1, 10, 25, 50, 100, 500, 1000].map((v) => DropdownMenuItem(value: v, child: KavelyntText('$v'))).toList(),
          onChanged: (v) { if (v != null) setState(() => _maxUses = v); }),
        ListTile(title: KavelyntText('Début : ${_startsAt?.toIso8601String().substring(0, 10) ?? 'Immédiat'}'), trailing: TextButton(onPressed: () => _pickDate(true), child: const KavelyntText('Définir'))),
        ListTile(title: KavelyntText('Expiration : ${_expiresAt?.toIso8601String().substring(0, 10) ?? 'Aucune'}'), trailing: TextButton(onPressed: () => _pickDate(false), child: const KavelyntText('Définir'))),
        if (_audience == 'selected') TextField(controller: _targetUids, decoration: const InputDecoration(labelText: 'UID autorisés (séparés par virgule)')),
        const KavelyntText('Limite : une utilisation par compte.'),
        FilledButton(onPressed: _busy ? null : _createCode, child: const KavelyntText('Créer le code')),
        const Divider(height: 28),
        const KavelyntText('ANNONCE GLOBALE', style: TextStyle(fontWeight: FontWeight.bold, color: Color(0xFFB45CFF))),
        DropdownButtonFormField<String>(value: _announcementType, decoration: const InputDecoration(labelText: 'Type de publication'),
          items: const [DropdownMenuItem(value: 'message', child: KavelyntText('Annonce')), DropdownMenuItem(value: 'event', child: KavelyntText('Événement'))],
          onChanged: (v) { if (v != null) setState(() => _announcementType = v); }),
        TextField(controller: _announcement, maxLines: 4, maxLength: 1200,
          decoration: const InputDecoration(labelText: 'Message à tous les utilisateurs')),
        ListTile(title: KavelyntText('Début : ${_announcementStartsAt?.toIso8601String().substring(0, 10) ?? 'Immédiat'}'), trailing: TextButton(onPressed: () => _pickAnnouncementDate(true), child: const KavelyntText('Définir'))),
        ListTile(title: KavelyntText('Fin : ${_announcementExpiresAt?.toIso8601String().substring(0, 10) ?? 'Aucune'}'), trailing: TextButton(onPressed: () => _pickAnnouncementDate(false), child: const KavelyntText('Définir'))),
        FilledButton(onPressed: _busy ? null : _publishAnnouncement, child: const KavelyntText('Publier l’annonce')),
        if (_status != null) Padding(padding: const EdgeInsets.all(8), child: KavelyntText(_status!)),
        const Divider(height: 28),
        const KavelyntText('HISTORIQUE DES CODES'),
        StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
          stream: FirebaseFirestore.instance.collection('systemCodes').orderBy('createdAt', descending: true).limit(30).snapshots(),
          builder: (context, snapshot) {
            if (!snapshot.hasData) return const LinearProgressIndicator();
            return Column(children: snapshot.data!.docs.map((doc) {
              final d = doc.data();
              return ListTile(title: KavelyntText(doc.id), subtitle: KavelyntText('${d['benefit']} • ${d['totalUses'] ?? 0}/${d['maxUses'] ?? '∞'}'),
                trailing: Switch(value: d['active'] == true, onChanged: (v) => doc.reference.update({'active': v})));
            }).toList());
          },
        ),
        const Divider(height: 28),
        const KavelyntText('HISTORIQUE DES ANNONCES ET LECTURES'),
        StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
          stream: FirebaseFirestore.instance.collection('systemAnnouncements').orderBy('createdAt', descending: true).limit(30).snapshots(),
          builder: (context, snapshot) {
            if (!snapshot.hasData) return const LinearProgressIndicator();
            return Column(children: snapshot.data!.docs.map((doc) => StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
              stream: doc.reference.collection('reads').snapshots(),
              builder: (context, reads) => ListTile(
                title: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  KavelyntText(doc.data()['founderName']?.toString() ?? 'Fondateur', style: const TextStyle(fontWeight: FontWeight.bold, color: Color(0xFFFFC83D))),
                  KavelyntText(doc.data()['message']?.toString() ?? ''),
                ]),
                subtitle: KavelyntText('${reads.data?.docs.length ?? 0} compte(s) ont ouvert cette annonce'),
              ),
            )).toList());
          },
        ),
      ]),
    );
  }
}

class KavelyntNotificationsPage extends StatelessWidget {
  const KavelyntNotificationsPage({super.key});
  @override
  Widget build(BuildContext context) {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return const Scaffold(body: Center(child: KavelyntText('Connexion requise.')));
    return Scaffold(appBar: AppBar(title: const KavelyntText('Notifications'), actions: [IconButton(tooltip: 'Préférences', icon: const Icon(Icons.tune), onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const NotificationPreferencesPage()))) ]),
      body: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        stream: FirebaseFirestore.instance.collection('systemAnnouncements')
          .orderBy('createdAt', descending: true).limit(50).snapshots(),
        builder: (context, snapshot) {
          if (snapshot.hasError) return Center(child: KavelyntText('Notifications indisponibles : ${snapshot.error}'));
          if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
          final now = DateTime.now();
          final announcements = snapshot.data!.docs.where((doc) {
            final d = doc.data();
            final start = (d['startsAt'] as Timestamp?)?.toDate();
            final end = (d['expiresAt'] as Timestamp?)?.toDate();
            return d['active'] == true && (start == null || !now.isBefore(start)) && (end == null || !now.isAfter(end));
          }).toList();
          if (announcements.isEmpty) return const Center(child: KavelyntText('Aucune notification pour le moment.'));
          return ListView(children: announcements.map((doc) => Card(child: ListTile(
            leading: const Icon(Icons.notifications_active_outlined),
            title: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              KavelyntText(doc.data()['founderName']?.toString() ?? 'Fondateur', style: const TextStyle(fontWeight: FontWeight.bold, color: Color(0xFFFFC83D))),
              KavelyntText(doc.data()['message']?.toString() ?? ''),
            ]),
            subtitle: KavelyntText((doc.data()['createdAt'] as Timestamp?)?.toDate().toLocal().toString() ?? ''),
            onTap: () async {
              final receipt = doc.reference.collection('reads').doc(uid);
              if (!(await receipt.get()).exists) {
                await receipt.set({'uid': uid, 'readAt': FieldValue.serverTimestamp()});
              }
            },
          ))).toList());
        },
      ),
    );
  }
}

class NotificationPreferencesPage extends StatefulWidget {
  const NotificationPreferencesPage({super.key});
  @override
  State<NotificationPreferencesPage> createState() => _NotificationPreferencesPageState();
}
class _NotificationPreferencesPageState extends State<NotificationPreferencesPage> {
  final Map<String, bool> _categories = {
    'quests': true, 'courses': true, 'events': true, 'system': true,
  };
  String _quietStart = '21:00';
  String _quietEnd = '07:00';
  bool _loading = true;
  bool _saving = false;
  String? _status;
  DocumentReference<Map<String, dynamic>> get _ref => FirebaseFirestore.instance
      .collection('users').doc(FirebaseAuth.instance.currentUser!.uid)
      .collection('notificationSettings').doc('main');

  @override
  void initState() { super.initState(); _load(); }

  Future<void> _load() async {
    try {
      final snap = await _ref.get();
      final data = snap.data() ?? {};
      final saved = data['categories'];
      if (saved is Map) {
        for (final key in _categories.keys) {
          _categories[key] = saved[key] is bool ? saved[key] as bool : true;
        }
      }
      _quietStart = data['quietHoursStart']?.toString() ?? _quietStart;
      _quietEnd = data['quietHoursEnd']?.toString() ?? _quietEnd;
    } catch (e) { _status = 'Chargement impossible : $e'; }
    if (mounted) setState(() => _loading = false);
  }

  Future<void> _pickTime(bool start) async {
    final parts = (start ? _quietStart : _quietEnd).split(':');
    final initial = TimeOfDay(hour: int.tryParse(parts[0]) ?? (start ? 21 : 7),
      minute: parts.length > 1 ? int.tryParse(parts[1]) ?? 0 : 0);
    final picked = await showTimePicker(context: context, initialTime: initial);
    if (picked != null) setState(() {
      final value = '${picked.hour.toString().padLeft(2, '0')}:${picked.minute.toString().padLeft(2, '0')}';
      if (start) { _quietStart = value; } else { _quietEnd = value; }
    });
  }

  Future<void> _save() async {
    if (_saving) return;
    setState(() { _saving = true; _status = null; });
    try {
      await _ref.set({
        'frequency': 'balanced', 'categories': Map<String, bool>.from(_categories),
        'quietHoursStart': _quietStart, 'quietHoursEnd': _quietEnd,
        'updatedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));
      setState(() => _status = 'Préférences enregistrées.');
    } catch (e) { setState(() => _status = 'Enregistrement impossible : $e'); }
    finally { if (mounted) setState(() => _saving = false); }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const KavelyntText('Préférences de notification')),
    body: _loading ? const Center(child: CircularProgressIndicator()) : ListView(padding: const EdgeInsets.all(16), children: [
      const KavelyntText('Fréquence : équilibrée', style: TextStyle(fontWeight: FontWeight.bold)),
      const KavelyntText('Les rappels doivent rester utiles et éviter les répétitions.', style: TextStyle(color: Colors.white70)),
      const SizedBox(height: 12),
      ..._categories.entries.map((entry) => SwitchListTile(
        title: KavelyntText({'quests':'Quêtes','courses':'Cours et révisions','events':'Événements','system':'Annonces système'}[entry.key]!),
        value: entry.value, onChanged: (value) => setState(() => _categories[entry.key] = value),
      )),
      const Divider(),
      const KavelyntText('HEURES DE SILENCE', style: TextStyle(fontWeight: FontWeight.bold, color: Color(0xFFB45CFF))),
      ListTile(title: KavelyntText('Début : $_quietStart'), trailing: TextButton(onPressed: () => _pickTime(true), child: const KavelyntText('Modifier'))),
      ListTile(title: KavelyntText('Fin : $_quietEnd'), trailing: TextButton(onPressed: () => _pickTime(false), child: const KavelyntText('Modifier'))),
      if (_status != null) KavelyntText(_status!),
      FilledButton(onPressed: _saving ? null : _save, child: KavelyntText(_saving ? 'Enregistrement…' : 'Enregistrer')),
    ]),
  );
}
