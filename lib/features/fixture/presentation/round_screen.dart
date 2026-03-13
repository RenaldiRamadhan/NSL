import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../providers/match_providers.dart';
import '../../../providers/team_providers.dart';
import '../../match/domain/match.dart' as dom;
import '../../team/domain/team.dart';

class RoundScreen extends ConsumerWidget {
  final String tourId;
  final String roundId;

  const RoundScreen({super.key, required this.tourId, required this.roundId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final matchesAsync = ref.watch(matchesProvider(roundId));
    final teamsAsync = ref.watch(teamsProvider(tourId));

    return Scaffold(
      appBar: AppBar(title: const Text('Matches')),
      body: matchesAsync.when(
        data: (matches) {
          if (matches.isEmpty) return const Center(child: Text('No matches.'));

          return teamsAsync.when(
            data: (teams) {
              final teamMap = {for (var t in teams) t.id: t};

              return ListView.builder(
                itemCount: matches.length,
                itemBuilder: (context, index) {
                  final m = matches[index];
                  final home = teamMap[m.homeTeamId];
                  final away = teamMap[m.awayTeamId];

                  return Card(
                    margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    child: InkWell(
                      onTap: () => context.go('/match/\${m.id}'),
                      child: Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: Row(
                          children: [
                            Expanded(
                              flex: 2,
                              child: Text(home?.name ?? 'Unknown', textAlign: TextAlign.right, style: const TextStyle(fontWeight: FontWeight.bold)),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              flex: 1,
                              child: Container(
                                padding: const EdgeInsets.symmetric(vertical: 8),
                                color: Colors.grey.shade200,
                                child: Center(
                                  child: Text(
                                    m.status == dom.MatchStatus.played 
                                        ? '\${m.homeScore} - \${m.awayScore}' 
                                        : 'vs',
                                    style: const TextStyle(fontWeight: FontWeight.bold),
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              flex: 2,
                              child: Text(away?.name ?? 'Unknown', textAlign: TextAlign.left, style: const TextStyle(fontWeight: FontWeight.bold)),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              );
            },
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (e, st) => Center(child: Text('Error loading teams: \$e')),
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, st) => Center(child: Text('Error loading matches: \$e')),
      ),
    );
  }
}
