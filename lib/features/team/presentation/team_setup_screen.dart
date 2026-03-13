import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:uuid/uuid.dart';

import '../domain/team.dart';
import '../../../providers/team_providers.dart';
import '../../../providers/tournament_providers.dart';
import '../../tournament/domain/tournament.dart';
import '../../fixture/algorithms/league_generator.dart';
import '../../fixture/algorithms/cup_generator.dart';
import '../../fixture/domain/round.dart';
import '../../match/domain/match.dart';
import '../../../core/database/database_helper.dart';

class TeamSetupScreen extends ConsumerStatefulWidget {
  final String id;
  const TeamSetupScreen({super.key, required this.id});

  @override
  ConsumerState<TeamSetupScreen> createState() => _TeamSetupScreenState();
}

class _TeamSetupScreenState extends ConsumerState<TeamSetupScreen> {
  final _nameController = TextEditingController();
  String? _pendingPhotoPath;
  bool _isGenerating = false;

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _pickPhoto(ImageSource source) async {
    final photoService = ref.read(teamPhotoServiceProvider);
    final path = await photoService.pickAndSave(source);
    if (path != null) {
      if (_pendingPhotoPath != null && _pendingPhotoPath != path) {
        await photoService.deleteIfExists(_pendingPhotoPath);
      }
      setState(() => _pendingPhotoPath = path);
    }
  }

  void _showAddTeamDialog({Team? editingTeam}) {
    if (editingTeam != null) {
      _nameController.text = editingTeam.name;
      _pendingPhotoPath = editingTeam.photoPath;
    } else {
      _nameController.clear();
      _pendingPhotoPath = null;
    }

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) {
          return AlertDialog(
            title: Text(editingTeam == null ? 'Add Team / Player' : 'Edit Team'),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                GestureDetector(
                  onTap: () async {
                    showModalBottomSheet(
                      context: ctx,
                      builder: (bCtx) => SafeArea(
                        child: Wrap(
                          children: [
                            ListTile(
                              leading: const Icon(Icons.camera_alt),
                              title: const Text('Camera'),
                              onTap: () async {
                                Navigator.pop(bCtx);
                                final photoService = ref.read(teamPhotoServiceProvider);
                                final path = await photoService.pickAndSave(ImageSource.camera);
                                if (path != null) setDialogState(() => _pendingPhotoPath = path);
                              },
                            ),
                            ListTile(
                              leading: const Icon(Icons.photo_library),
                              title: const Text('Gallery'),
                              onTap: () async {
                                Navigator.pop(bCtx);
                                final photoService = ref.read(teamPhotoServiceProvider);
                                final path = await photoService.pickAndSave(ImageSource.gallery);
                                if (path != null) setDialogState(() => _pendingPhotoPath = path);
                              },
                            ),
                            if (_pendingPhotoPath != null)
                              ListTile(
                                leading: const Icon(Icons.delete, color: Colors.red),
                                title: const Text('Remove Photo', style: TextStyle(color: Colors.red)),
                                onTap: () {
                                  Navigator.pop(bCtx);
                                  setDialogState(() => _pendingPhotoPath = null);
                                },
                              ),
                          ],
                        ),
                      ),
                    );
                  },
                  child: CircleAvatar(
                    radius: 40,
                    backgroundImage: _pendingPhotoPath != null ? FileImage(File(_pendingPhotoPath!)) : null,
                    child: _pendingPhotoPath == null ? const Icon(Icons.add_a_photo) : null,
                  ),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: _nameController,
                  decoration: const InputDecoration(labelText: 'Team Name'),
                  maxLength: 30,
                ),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () {
                  // Revert pending photo if cancelled
                  if (_pendingPhotoPath != null && editingTeam?.photoPath != _pendingPhotoPath) {
                    ref.read(teamPhotoServiceProvider).deleteIfExists(_pendingPhotoPath);
                  }
                  Navigator.pop(ctx);
                },
                child: const Text('CANCEL'),
              ),
              ElevatedButton(
                onPressed: () {
                  final name = _nameController.text.trim();
                  if (name.length < 2) return;

                  final teamOptions = editingTeam ?? Team(
                    id: const Uuid().v4(),
                    tournamentId: widget.id,
                    name: name,
                    seed: 0,
                  );

                  ref.read(teamsProvider(widget.id).notifier).addOrUpdate(
                        teamOptions.copyWith(name: name),
                        newPhotoPath: _pendingPhotoPath,
                        removePhoto: _pendingPhotoPath == null,
                      );

                  Navigator.pop(ctx);
                },
                child: const Text('SAVE'),
              ),
            ],
          );
        },
      ),
    );
  }

  Future<void> _generateFixtures(Tournament tourney, List<Team> teams) async {
    if (teams.length < 2) return;
    setState(() => _isGenerating = true);

    try {
      final dbHelper = ref.read(databaseHelperProvider);
      final db = await dbHelper.database;
      final batch = db.batch();

      final roundPairs = tourney.type == TournamentType.league
          ? generateLeagueFixtures(
              teamIds: teams.map((t) => t.id).toList(),
              homeAway: tourney.homeAway,
            )
          : [generateCupRound1(seededTeams: teams.map((t) => t.id).toList())];

      for (int r = 0; r < roundPairs.length; r++) {
        final rid = const Uuid().v4();
        batch.insert('rounds', {
          'id': rid,
          'tournament_id': widget.id,
          'round_number': r + 1,
          'label': tourney.type == TournamentType.league
              ? 'Matchday \${r + 1}'
              : cupRoundLabel(teams.length, r),
          'leg': (tourney.homeAway && tourney.type == TournamentType.league && r >= roundPairs.length ~/ 2) ? 2 : 1,
          'is_completed': 0,
        });

        for (final pair in roundPairs[r]) {
          if (pair.$1 == 'BYE' || pair.$2 == 'BYE') continue;
          batch.insert('matches', {
            'id': const Uuid().v4(),
            'tournament_id': widget.id,
            'round_id': rid,
            'home_team_id': pair.$1,
            'away_team_id': pair.$2,
            'leg': 1,
            'status': 'pending',
          });
        }
      }

      batch.update(
        'tournaments',
        {'status': 'active', 'updated_at': DateTime.now().toIso8601String()},
        where: 'id=?',
        whereArgs: [widget.id],
      );

      await batch.commit(noResult: true);
      ref.invalidate(tournamentListProvider);
      
      if (mounted) {
        context.go('/t/\${widget.id}');
      }
    } finally {
      if (mounted) setState(() => _isGenerating = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final teamsAsync = ref.watch(teamsProvider(widget.id));
    final tourneyAsync = ref.watch(tournamentListProvider);
    
    // We need the tournament to check type
    final tourney = tourneyAsync.valueOrNull?.firstWhere((t) => t.id == widget.id);

    return Scaffold(
      appBar: AppBar(title: const Text('Add Teams')),
      body: teamsAsync.when(
        data: (teams) {
          return Column(
            children: [
              Expanded(
                child: ReorderableListView.builder(
                  itemCount: teams.length,
                  onReorder: (oldIndex, newIndex) {
                    if (newIndex > oldIndex) newIndex -= 1;
                    final items = List<Team>.from(teams);
                    final item = items.removeAt(oldIndex);
                    items.insert(newIndex, item);
                    ref.read(teamsProvider(widget.id).notifier).reorderSeeds(items.map((e) => e.id).toList());
                  },
                  itemBuilder: (context, index) {
                    final t = teams[index];
                    return ListTile(
                      key: ValueKey(t.id),
                      leading: CircleAvatar(
                        backgroundImage: t.photoPath != null ? FileImage(File(t.photoPath!)) : null,
                        child: t.photoPath == null ? const Icon(Icons.person) : null,
                      ),
                      title: Text(t.name),
                      subtitle: tourney?.type == TournamentType.cup ? Text('Seed \${index + 1}') : null,
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                            icon: const Icon(Icons.edit),
                            onPressed: () => _showAddTeamDialog(editingTeam: t),
                          ),
                          IconButton(
                            icon: const Icon(Icons.delete),
                            onPressed: () => ref.read(teamsProvider(widget.id).notifier).delete(t.id),
                          ),
                          const Icon(Icons.drag_handle),
                        ],
                      ),
                    );
                  },
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(16.0),
                child: SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: teams.length >= 2 && !_isGenerating && tourney != null
                        ? () => _generateFixtures(tourney, teams)
                        : null,
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      backgroundColor: Theme.of(context).colorScheme.primaryContainer,
                    ),
                    child: _isGenerating
                        ? const CircularProgressIndicator()
                        : Text('GENERATE FIXTURES (\${teams.length} Teams)'),
                  ),
                ),
              )
            ],
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, st) => Center(child: Text('Error: \$e')),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showAddTeamDialog(),
        child: const Icon(Icons.add),
      ),
    );
  }
}
