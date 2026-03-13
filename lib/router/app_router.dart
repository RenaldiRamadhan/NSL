import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

// Placeholder screens - to be implemented
import '../features/tournament/presentation/home_screen.dart';
import '../features/tournament/presentation/create_tournament_screen.dart';
// import '../features/fixture/presentation/tournament_dashboard.dart';
import '../features/team/presentation/team_setup_screen.dart';
import '../features/standings/presentation/standings_screen.dart';
import '../features/bracket/presentation/bracket_screen.dart';
import '../features/fixture/presentation/round_screen.dart';
import '../features/match/presentation/match_detail_screen.dart';
import '../features/backup/presentation/settings_screen.dart';

part 'app_router.g.dart';

@riverpod
GoRouter appRouter(AppRouterRef ref) {
  return GoRouter(
    initialLocation: '/',
    routes: [
      GoRoute(
        path: '/',
        builder: (context, state) => const HomeScreen(),
      ),
      GoRoute(
        path: '/new',
        builder: (context, state) => const CreateTournamentScreen(),
      ),
      GoRoute(
        path: '/t/:id',
        builder: (context, state) => Scaffold(body: Center(child: Text('Tournament Dashboard: ${state.pathParameters['id']}'))),// TournamentDashboard(id: state.pathParameters['id']!),
        routes: [
          GoRoute(
            path: 'setup',
            builder: (context, state) => TeamSetupScreen(id: state.pathParameters['id']!),
          ),
          GoRoute(
            path: 'standings',
            builder: (context, state) => StandingsScreen(id: state.pathParameters['id']!),
          ),
          GoRoute(
            path: 'bracket',
            builder: (context, state) => BracketScreen(id: state.pathParameters['id']!),
          ),
          GoRoute(
            path: 'round/:rid',
            builder: (context, state) => RoundScreen(tourId: state.pathParameters['id']!, roundId: state.pathParameters['rid']!),
          ),
        ],
      ),
      GoRoute(
        path: '/match/:mid',
        builder: (context, state) => MatchDetailScreen(id: state.pathParameters['mid']!),
      ),
      GoRoute(
        path: '/settings',
        builder: (context, state) => const SettingsScreen(),
      ),
    ],
  );
}
