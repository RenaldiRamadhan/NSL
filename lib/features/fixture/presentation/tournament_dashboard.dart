import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../domain/round.dart';
import '../../../providers/tournament_providers.dart';
import '../../../providers/match_providers.dart';
import '../../tournament/domain/tournament.dart';

class TournamentDashboard extends ConsumerStatefulWidget {
  final String id;
  const TournamentDashboard({super.key, required this.id});

  @override
  ConsumerState<TournamentDashboard> createState() => _TournamentDashboardState();
}

class _TournamentDashboardState extends ConsumerState<TournamentDashboard> with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final tourneyAsync = ref.watch(tournamentListProvider);
    final tourney = tourneyAsync.valueOrNull?.firstWhere((t) => t.id == widget.id);

    if (tourney == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    if (tourney.status == TournamentStatus.setup) {
      // Should not be here typically, but redirect to setup
      WidgetsBinding.instance.addPostFrameCallback((_) {
        context.go('/t/\${widget.id}/setup');
      });
      return const Scaffold();
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(tourney.name),
        bottom: TabBar(
          controller: _tabController,
          tabs: [
            const Tab(text: 'FIXTURES'),
            if (tourney.type == TournamentType.league)
              const Tab(text: 'STANDINGS')
            else
              const Tab(text: 'BRACKET'),
            const Tab(text: 'TEAMS'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          // FIXTURES TAB
          _RoundsList(tourneyId: widget.id),
          
          // STANDINGS / BRACKET TAB
          if (tourney.type == TournamentType.league)
            _StandingsPlaceholder(tourneyId: widget.id)
          else
            _BracketPlaceholder(tourneyId: widget.id),
            
          // TEAMS TAB
          _TeamsListPlaceholder(tourneyId: widget.id),
        ],
      ),
    );
  }
}

class _RoundsList extends ConsumerWidget {
  final String tourneyId;
  const _RoundsList({required this.tourneyId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final roundsAsync = ref.watch(roundsProvider(tourneyId));

    return roundsAsync.when(
      data: (rounds) {
        if (rounds.isEmpty) return const Center(child: Text('No rounds found.'));
        return ListView.builder(
          itemCount: rounds.length,
          itemBuilder: (context, index) {
             final r = rounds[index];
             return ListTile(
               title: Text(r.label),
               subtitle: Text('Leg \${r.leg}'),
               trailing: const Icon(Icons.chevron_right),
               onTap: () => context.go('/t/\$tourneyId/round/\${r.id}'),
             );
          },
        );
      },
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, st) => Center(child: Text('Error: \$e')),
    );
  }
}

class _StandingsPlaceholder extends StatelessWidget {
  final String tourneyId;
  const _StandingsPlaceholder({required this.tourneyId});
  @override Widget build(BuildContext context) => Center(child: ElevatedButton(onPressed: () => context.go('/t/\$tourneyId/standings'), child: const Text('View Standings')));
}

class _BracketPlaceholder extends StatelessWidget {
  final String tourneyId;
  const _BracketPlaceholder({required this.tourneyId});
  @override Widget build(BuildContext context) => Center(child: ElevatedButton(onPressed: () => context.go('/t/\$tourneyId/bracket'), child: const Text('View Bracket')));
}

class _TeamsListPlaceholder extends StatelessWidget {
  final String tourneyId;
  const _TeamsListPlaceholder({required this.tourneyId});
  @override Widget build(BuildContext context) => const Center(child: Text('Teams Read-Only view'));
}
