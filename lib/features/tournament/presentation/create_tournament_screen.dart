import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:uuid/uuid.dart';
import '../domain/tournament.dart';
import '../../../providers/tournament_providers.dart';

class CreateTournamentScreen extends ConsumerStatefulWidget {
  const CreateTournamentScreen({super.key});

  @override
  ConsumerState<CreateTournamentScreen> createState() => _CreateTournamentScreenState();
}

class _CreateTournamentScreenState extends ConsumerState<CreateTournamentScreen> {
  final _formKey = GlobalKey<FormState>();
  String _name = '';
  TournamentType _type = TournamentType.league;
  bool _homeAway = false;
  int _winPts = 3;
  int _drawPts = 1;
  int _lossPts = 0;

  void _submit() {
    if (_formKey.currentState!.validate()) {
      _formKey.currentState!.save();
      
      final newT = Tournament(
        id: const Uuid().v4(),
        name: _name,
        type: _type,
        homeAway: _homeAway,
        status: TournamentStatus.setup,
        winPoints: _winPts,
        drawPoints: _drawPts,
        lossPoints: _lossPts,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );

      ref.read(tournamentListProvider.notifier).create(newT);
      ref.read(activeTournamentProvider.notifier).setActive(newT.id);
      
      if (mounted) {
        context.go('/t/\${newT.id}/setup');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('New Tournament')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16.0),
          children: [
            TextFormField(
              decoration: const InputDecoration(labelText: 'Tournament Name'),
              maxLength: 40,
              validator: (val) => val == null || val.length < 3 ? 'Min 3 chars' : null,
              onSaved: (val) => _name = val!.trim(),
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<TournamentType>(
              value: _type,
              decoration: const InputDecoration(labelText: 'Type'),
              items: const [
                DropdownMenuItem(value: TournamentType.league, child: Text('League (Round-Robin)')),
                DropdownMenuItem(value: TournamentType.cup, child: Text('Cup (Knockout)')),
              ],
              onChanged: (val) => setState(() => _type = val!),
            ),
            SwitchListTile(
              title: const Text('Home & Away (2 Legs)'),
              value: _homeAway,
              onChanged: (val) => setState(() => _homeAway = val),
            ),
            const Divider(),
            const Text('Points System (League matches only)'),
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    initialValue: '3',
                    decoration: const InputDecoration(labelText: 'Win'),
                    keyboardType: TextInputType.number,
                    onSaved: (val) => _winPts = int.tryParse(val ?? '3') ?? 3,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: TextFormField(
                    initialValue: '1',
                    decoration: const InputDecoration(labelText: 'Draw'),
                    keyboardType: TextInputType.number,
                    onSaved: (val) => _drawPts = int.tryParse(val ?? '1') ?? 1,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: TextFormField(
                    initialValue: '0',
                    decoration: const InputDecoration(labelText: 'Loss'),
                    keyboardType: TextInputType.number,
                    onSaved: (val) => _lossPts = int.tryParse(val ?? '0') ?? 0,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 32),
            ElevatedButton(
              onPressed: _submit,
              child: const Text('CREATE TOURNAMENT'),
            )
          ],
        ),
      ),
    );
  }
}
