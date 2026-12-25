// Live cricket scores in Flutter (Android, iOS, web), from the free Fancy Odds cricket API.
// Get a free key: https://fancyodds.live/free-cricket-api
//
//   flutter run --dart-define=FANCYODDS_FREE_KEY=fo_free_...
//
// Data by Fancy Odds (https://fancyodds.live/free-cricket-api)
import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

const apiKey = String.fromEnvironment('FANCYODDS_FREE_KEY');
const base = String.fromEnvironment('FANCYODDS_BASE', defaultValue: 'https://fancyodds.live');

void main() => runApp(const LiveCricketApp());

/// One live match with its score, as the free API sends it.
class LiveMatch {
  LiveMatch(this.id, this.name, this.competition, this.score);
  final String id, name, competition;
  final Map<String, dynamic> score;

  List<dynamic> get teams => (score['teams'] as List?) ?? const [];
  String get status => (score['status'] as String?) ?? '';
  List<String> get lastBalls => ((score['lastBalls'] as List?) ?? const []).map((b) => '$b').toList();
}

/// The free API: /matches, then /matches/{id}/score for the live ones.
class FreeCricketApi {
  FreeCricketApi(this.key, {http.Client? client}) : client = client ?? http.Client();
  final String key;
  final http.Client client;

  Future<Map<String, dynamic>?> _get(String path) async {
    final r = await client.get(Uri.parse('$base/api/free/v1$path'), headers: {'X-API-Key': key});
    if (r.statusCode == 404) return null; // no_score / not_found
    if (r.statusCode != 200) throw Exception((jsonDecode(r.body) as Map)['message'] ?? 'HTTP ${r.statusCode}');
    return jsonDecode(r.body) as Map<String, dynamic>;
  }

  Future<List<LiveMatch>> liveMatches({int max = 4}) async {
    final list = ((await _get('/matches'))?['matches'] as List?) ?? const [];
    final live = list.where((m) => m['hasScore'] == true).take(max); // 10 requests a minute on a free key
    final out = <LiveMatch>[];
    for (final m in live) {
      final r = await _get('/matches/${m['id']}/score');
      if (r != null) out.add(LiveMatch(m['id'], m['name'], m['competition'] ?? '', r['score'] as Map<String, dynamic>));
    }
    return out;
  }
}

class LiveCricketApp extends StatelessWidget {
  const LiveCricketApp({super.key, this.api});
  final FreeCricketApi? api;

  @override
  Widget build(BuildContext context) => MaterialApp(
        title: 'Live cricket scores',
        theme: ThemeData(colorSchemeSeed: const Color(0xFF0A7D45), useMaterial3: true),
        darkTheme: ThemeData(colorSchemeSeed: const Color(0xFF0A7D45), brightness: Brightness.dark, useMaterial3: true),
        home: LiveScoresPage(api: api ?? FreeCricketApi(apiKey)),
      );
}

class LiveScoresPage extends StatefulWidget {
  const LiveScoresPage({super.key, required this.api});
  final FreeCricketApi api;

  @override
  State<LiveScoresPage> createState() => _LiveScoresPageState();
}

class _LiveScoresPageState extends State<LiveScoresPage> {
  List<LiveMatch>? matches;
  String? error;
  Timer? timer;

  @override
  void initState() {
    super.initState();
    load();
    timer = Timer.periodic(const Duration(seconds: 15), (_) => load()); // scores refresh every 10 s
  }

  @override
  void dispose() {
    timer?.cancel();
    super.dispose();
  }

  Future<void> load() async {
    if (widget.api.key.isEmpty) {
      setState(() => error = 'Run with --dart-define=FANCYODDS_FREE_KEY=your key.\nGet one at fancyodds.live/free-cricket-api');
      return;
    }
    try {
      final m = await widget.api.liveMatches();
      if (mounted) setState(() { matches = m; error = null; });
    } catch (e) {
      if (mounted) setState(() => error = '$e');
    }
  }

  @override
  Widget build(BuildContext context) {
    final m = matches;
    return Scaffold(
      appBar: AppBar(title: const Text('Live cricket scores')),
      body: RefreshIndicator(
        onRefresh: load,
        child: ListView(
          padding: const EdgeInsets.all(12),
          children: [
            if (error != null) Padding(padding: const EdgeInsets.all(16), child: Text(error!)),
            if (m == null && error == null) const Center(child: Padding(padding: EdgeInsets.all(32), child: CircularProgressIndicator())),
            if (m != null && m.isEmpty) const Padding(padding: EdgeInsets.all(16), child: Text('No cricket is live right now.')),
            ...?m?.map((x) => MatchCard(match: x)),
            const Padding(
              padding: EdgeInsets.all(16),
              child: Text('Data by Fancy Odds · fancyodds.live', textAlign: TextAlign.center, style: TextStyle(fontSize: 12)),
            ),
          ],
        ),
      ),
    );
  }
}

class MatchCard extends StatelessWidget {
  const MatchCard({super.key, required this.match});
  final LiveMatch match;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(match.competition, style: theme.textTheme.labelMedium),
            const SizedBox(height: 6),
            for (final t in match.teams)
              Row(children: [
                Expanded(child: Text('${t['name']}', style: theme.textTheme.titleMedium)),
                Text(t['score'] != null ? '${t['score']} (${t['overs']})' : 'Yet to bat', style: theme.textTheme.titleMedium),
              ]),
            if (match.status.isNotEmpty)
              Padding(padding: const EdgeInsets.only(top: 6), child: Text(match.status, style: TextStyle(color: theme.colorScheme.primary))),
            if (match.lastBalls.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Wrap(spacing: 4, children: [for (final b in match.lastBalls) Chip(label: Text(b), visualDensity: VisualDensity.compact)]),
              ),
          ],
        ),
      ),
    );
  }
}
