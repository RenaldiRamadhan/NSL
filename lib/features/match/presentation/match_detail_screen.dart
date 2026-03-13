import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../providers/match_providers.dart';
import '../../../providers/tournament_providers.dart';
import '../../../providers/team_providers.dart';
import '../../match/domain/match.dart' as dom;
import '../../tournament/domain/tournament.dart';
import '../../standings/algorithms/standings_computer.dart';

class MatchDetailScreen extends ConsumerStatefulWidget {
  final String id;
  const MatchDetailScreen({super.key, required this.id});

  @override
  ConsumerState<MatchDetailScreen> createState() => _MatchDetailScreenState();
}

class _MatchDetailScreenState extends ConsumerState<MatchDetailScreen> {
  dom.Match? match;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadMatch();
  }

  Future<void> _loadMatch() async {
    final repo = ref.read(matchRepositoryProvider);
    match = await repo.getById(widget.id);
    setState(() => _isLoading = false);
  }

  void _showScoreDialog(dom.Match m) {
    int hScore = m.homeScore ?? 0;
    int aScore = m.awayScore ?? 0;

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Update Score'),
        content: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Expanded(
              child: TextFormField(
                initialValue: hScore.toString(),
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'Home'),
                onChanged: (val) => hScore = int.tryParse(val) ?? hScore,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: TextFormField(
                initialValue: aScore.toString(),
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'Away'),
                onChanged: (val) => aScore = int.tryParse(val) ?? aScore,
              ),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('CANCEL')),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(ctx);
              await ref.read(matchesProvider(m.roundId).notifier).submitScore(m.id, hScore, aScore);
              
              // Trigger standings compute manually for now if it's a league.
              final tourneyRepo = ref.read(tournamentRepositoryProvider);
              final t = await tourneyRepo.getById(m.tournamentId);
              if (t?.type == TournamentType.league) {
                 final dbHelper = ref.read(databaseHelperProvider);
                 final computer = StandingsComputer(dbHelper);
                 await computer.recomputeStandings(m.tournamentId);
                 // Need to invalidate standings
              }
              await _loadMatch();
            },
            child: const Text('SAVE'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) return const Scaffold(body: Center(child: CircularProgressIndicator()));
    if (match == null) return const Scaffold(body: Center(child: Text('Match not found')));

    final m = match!;
    final teamsAsync = ref.watch(teamsProvider(m.tournamentId));

    return Scaffold(
      appBar: AppBar(title: const Text('Match Detail')),
      body: teamsAsync.when(
        data: (teams) {
          final home = teams.firstWhere((t) => t.id == m.homeTeamId);
          final away = teams.firstWhere((t) => t.id == m.awayTeamId);

          return Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    _TeamCard(name: home.name, photoPath: home.photoPath),
                    Column(
                      children: [
                        Text(
                          m.status == dom.MatchStatus.played 
                              ? '\${m.homeScore} - \${m.awayScore}' 
                              : 'VS',
                          style: const TextStyle(fontSize: 32, fontWeight: FontWeight.bold),
                        ),
                        if (m.leg == 2) const Text('Leg 2'),
                      ],
                    ),
                    _TeamCard(name: away.name, photoPath: away.photoPath),
                  ],
                ),
                const SizedBox(height: 32),
                ElevatedButton.icon(
                  onPressed: () => _showScoreDialog(m),
                  icon: const Icon(Icons.edit),
                  label: const Text('UPDATE SCORE'),
                )
              ],
            ),
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, st) => Center(child: Text('Error: \$e')),
      ),
    );
  }
}

class _TeamCard extends StatelessWidget {
  final String name;
  final String? photoPath;

  const _TeamCard({required this.name, this.photoPath});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        CircleAvatar(
          radius: 40,
          backgroundImage: photoPath != null ? FileImage(File(photoPath!)) : null,
          child: photoPath == null ? const Icon(Icons.shield, size: 40) : null,
        ),
        const SizedBox(height: 8),
        Text(name, style: const TextStyle(fontWeight: FontWeight.bold)),
      ],
    );
  }
}
