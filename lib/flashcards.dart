import 'dart:convert';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

const Color _flashPurple = Color(0xFF8B2CFF);
const Color _flashGold = Color(0xFFFFC83D);
const Color _flashPanel = Color(0xFF140A2A);

class FlashcardsPage extends StatefulWidget {
  const FlashcardsPage({super.key, required this.course, required this.courseContent, required this.language});
  final String course;
  final String courseContent;
  final String language;

  @override
  State<FlashcardsPage> createState() => _FlashcardsPageState();
}

class _FlashcardsPageState extends State<FlashcardsPage> {
  bool _generating = false;
  String? _error;

  CollectionReference<Map<String, dynamic>>? get _decks {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return null;
    return FirebaseFirestore.instance.collection('users').doc(uid).collection('flashcardDecks');
  }

  Future<void> _generate() async {
    if (_generating) return;
    if (widget.courseContent.trim().length < 20) {
      setState(() => _error = 'Ajoute d’abord le contenu de ce cours pour créer des flashcards.');
      return;
    }
    final user = FirebaseAuth.instance.currentUser;
    final collection = _decks;
    if (user == null || collection == null) {
      setState(() => _error = 'Connecte-toi pour enregistrer tes flashcards.');
      return;
    }
    setState(() { _generating = true; _error = null; });
    try {
      final token = await user.getIdToken(true);
      final response = await http.post(
        Uri.parse('https://studymind-assistant-2026.kayumbagradel05.workers.dev/api/generate'),
        headers: {'Content-Type': 'application/json', 'Authorization': 'Bearer $token'},
        body: jsonEncode({
          'task': 'flashcards',
          'course': widget.course,
          'text': widget.courseContent,
          'language': widget.language,
          'questionCount': 12,
        }),
      ).timeout(const Duration(seconds: 90));
      final decoded = jsonDecode(response.body);
      final data = decoded is Map<String, dynamic> ? decoded : <String, dynamic>{};
      if (response.statusCode < 200 || response.statusCode >= 300) {
        throw Exception(data['error']?.toString() ?? 'Génération indisponible.');
      }
      final raw = data['content']?.toString() ?? '';
      final first = raw.indexOf('{');
      final last = raw.lastIndexOf('}');
      if (first < 0 || last <= first) throw Exception('Le format de flashcards reçu est invalide.');
      final parsed = jsonDecode(raw.substring(first, last + 1));
      final sourceCards = parsed is Map && parsed['cards'] is List ? parsed['cards'] as List : <dynamic>[];
      final cards = sourceCards.whereType<Map>().map((item) {
        final front = item['front']?.toString().trim() ?? '';
        final back = item['back']?.toString().trim() ?? '';
        if (front.isEmpty || back.isEmpty) return null;
        return <String, dynamic>{
          'front': front,
          'back': back,
          'dueAt': DateTime.now().toUtc().toIso8601String(),
          'intervalDays': 0,
          'successStreak': 0,
          'seen': false,
        };
      }).whereType<Map<String, dynamic>>().take(20).toList();
      if (cards.length < 5) throw Exception('L’IA n’a pas créé assez de cartes fiables. Réessaie.');
      final id = DateTime.now().microsecondsSinceEpoch.toString();
      await collection.doc(id).set({
        'course': widget.course,
        'cards': cards,
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      });
    } catch (error) {
      if (mounted) setState(() => _error = error.toString().replaceFirst('Exception: ', ''));
    } finally {
      if (mounted) setState(() => _generating = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final collection = _decks;
    return Scaffold(
      appBar: AppBar(title: const Text('KAVELYNT MEMORY')),
      body: collection == null
          ? const Center(child: Text('Connecte-toi pour utiliser tes flashcards.'))
          : StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
              stream: collection.orderBy('createdAt', descending: true).snapshots(),
              builder: (context, snapshot) {
                if (snapshot.hasError) return const Center(child: Text('Impossible de charger tes flashcards.'));
                if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
                final decks = snapshot.data!.docs;
                return ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(colors: [Color(0xFF251044), Color(0xFF10152B)]),
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(color: _flashPurple.withValues(alpha: .7)),
                      ),
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        const Row(children: [
                          Icon(Icons.style_rounded, color: _flashGold, size: 28),
                          SizedBox(width: 10),
                          Expanded(child: Text('Apprends en te testant', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900))),
                        ]),
                        const SizedBox(height: 8),
                        const Text('KING transforme ton cours en cartes question/réponse. Réponds de mémoire, puis indique si tu connaissais la réponse. Les cartes difficiles reviennent plus tôt.'),
                        const SizedBox(height: 14),
                        FilledButton.icon(
                          onPressed: _generating ? null : _generate,
                          icon: _generating ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2)) : const Icon(Icons.auto_awesome),
                          label: Text(_generating ? 'KING prépare les cartes…' : 'Créer des flashcards'),
                        ),
                        if (_error != null) Padding(
                          padding: const EdgeInsets.only(top: 10),
                          child: Text(_error!, style: const TextStyle(color: Colors.redAccent)),
                        ),
                      ]),
                    ),
                    const SizedBox(height: 18),
                    const Text('MES PAQUETS', style: TextStyle(color: _flashGold, fontWeight: FontWeight.w900, letterSpacing: 1.2)),
                    const SizedBox(height: 8),
                    if (decks.isEmpty)
                      const Padding(padding: EdgeInsets.all(24), child: Center(child: Text('Aucun paquet pour le moment. Crée ton premier paquet à partir du cours.')))
                    else
                      ...decks.map((doc) {
                        final data = doc.data();
                        final cards = (data['cards'] as List?) ?? const [];
                        final due = cards.where((item) {
                          if (item is! Map) return false;
                          final date = DateTime.tryParse(item['dueAt']?.toString() ?? '');
                          return date == null || !date.isAfter(DateTime.now().toUtc());
                        }).length;
                        return Card(
                          color: _flashPanel,
                          child: ListTile(
                            leading: const CircleAvatar(backgroundColor: Color(0xFF32145A), child: Icon(Icons.style, color: _flashGold)),
                            title: Text(data['course']?.toString() ?? widget.course),
                            subtitle: Text('${cards.length} cartes • $due à réviser'),
                            trailing: const Icon(Icons.chevron_right),
                            onTap: () => Navigator.of(context).push(MaterialPageRoute(
                              builder: (_) => _FlashcardReviewPage(deckRef: doc.reference, course: data['course']?.toString() ?? widget.course, initialCards: cards.whereType<Map>().map((e) => Map<String, dynamic>.from(e)).toList()),
                            )),
                          ),
                        );
                      }),
                  ],
                );
              },
            ),
    );
  }
}

class _FlashcardReviewPage extends StatefulWidget {
  const _FlashcardReviewPage({required this.deckRef, required this.course, required this.initialCards});
  final DocumentReference<Map<String, dynamic>> deckRef;
  final String course;
  final List<Map<String, dynamic>> initialCards;

  @override
  State<_FlashcardReviewPage> createState() => _FlashcardReviewPageState();
}

class _FlashcardReviewPageState extends State<_FlashcardReviewPage> {
  late final List<Map<String, dynamic>> _cards = widget.initialCards;
  late final List<int> _dueIndices = List<int>.generate(_cards.length, (index) => index).where((index) {
    final due = DateTime.tryParse(_cards[index]['dueAt']?.toString() ?? '');
    return due == null || !due.isAfter(DateTime.now().toUtc());
  }).toList();
  int _index = 0;
  bool _revealed = false;
  bool _saving = false;

  int get _dueCount => _cards.where((card) {
    final due = DateTime.tryParse(card['dueAt']?.toString() ?? '');
    return due == null || !due.isAfter(DateTime.now().toUtc());
  }).length;

  Future<void> _rate(bool knewIt) async {
    if (_saving || _index >= _dueIndices.length) return;
    setState(() => _saving = true);
    final card = _cards[_dueIndices[_index]];
    final streak = knewIt ? ((card['successStreak'] as num?)?.toInt() ?? 0) + 1 : 0;
    final previousInterval = (card['intervalDays'] as num?)?.toInt() ?? 0;
    final interval = knewIt ? (streak == 1 ? 1 : streak == 2 ? 3 : streak == 3 ? 7 : (previousInterval * 2).clamp(14, 60).toInt()) : 1;
    card['successStreak'] = streak;
    card['intervalDays'] = interval;
    card['seen'] = true;
    card['dueAt'] = DateTime.now().toUtc().add(Duration(days: interval)).toIso8601String();
    try {
      await widget.deckRef.update({'cards': _cards, 'updatedAt': FieldValue.serverTimestamp()});
      if (!mounted) return;
      setState(() { _index++; _revealed = false; _saving = false; });
    } catch (_) {
      if (mounted) setState(() => _saving = false);
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Impossible d’enregistrer ta progression. Réessaie.')));
    }
  }

  @override
  Widget build(BuildContext context) {
    final finished = _index >= _dueIndices.length;
    final card = finished ? null : _cards[_dueIndices[_index]];
    return Scaffold(
      appBar: AppBar(title: Text(widget.course)),
      body: Padding(
        padding: const EdgeInsets.all(18),
        child: finished
            ? Center(child: Column(mainAxisSize: MainAxisSize.min, children: [
                const Icon(Icons.emoji_events_outlined, color: _flashGold, size: 58),
                const SizedBox(height: 12),
                const Text('Session terminée !', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900)),
                const SizedBox(height: 8),
                Text(_dueIndices.isEmpty ? 'Aucune carte à réviser maintenant. Reviens à la prochaine échéance.' : 'Il reste $_dueCount cartes à réviser maintenant.'),
                const SizedBox(height: 18),
                FilledButton(onPressed: () => Navigator.pop(context), child: const Text('Terminer')),
              ]))
            : Column(children: [
                LinearProgressIndicator(value: (_index + 1) / _dueIndices.length, color: _flashPurple),
                const SizedBox(height: 12),
                Text('Carte ${_index + 1} / ${_dueIndices.length}', style: const TextStyle(color: Colors.white70)),
                const SizedBox(height: 18),
                Expanded(
                  child: InkWell(
                    borderRadius: BorderRadius.circular(22),
                    onTap: () => setState(() => _revealed = !_revealed),
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(24),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [Color(0xFF24103E), Color(0xFF10172C)]),
                        borderRadius: BorderRadius.circular(22),
                        border: Border.all(color: _flashPurple, width: 1.5),
                      ),
                      child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                        Icon(_revealed ? Icons.lightbulb_outline : Icons.help_outline, color: _flashGold, size: 42),
                        const SizedBox(height: 18),
                        Text(_revealed ? 'RÉPONSE' : 'QUESTION', style: const TextStyle(color: _flashGold, fontWeight: FontWeight.w900, letterSpacing: 1.4)),
                        const SizedBox(height: 16),
                        Text(_revealed ? card!['back'].toString() : card!['front'].toString(), textAlign: TextAlign.center, style: const TextStyle(fontSize: 21, fontWeight: FontWeight.w700)),
                        const SizedBox(height: 18),
                        Text(_revealed ? 'Appuie sur un bouton pour planifier la prochaine révision.' : 'Touche la carte pour afficher la réponse.', style: const TextStyle(color: Colors.white60)),
                      ]),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                if (_revealed) Row(children: [
                  Expanded(child: OutlinedButton.icon(onPressed: _saving ? null : () => _rate(false), icon: const Icon(Icons.refresh), label: const Text('À revoir'))),
                  const SizedBox(width: 10),
                  Expanded(child: FilledButton.icon(onPressed: _saving ? null : () => _rate(true), icon: const Icon(Icons.check), label: const Text('Je savais'))),
                ]) else const Text('Essaie de répondre sans regarder le verso.', style: TextStyle(color: Colors.white70)),
                if (_saving) const Padding(padding: EdgeInsets.only(top: 10), child: LinearProgressIndicator()),
              ]),
      ),
    );
  }
}
