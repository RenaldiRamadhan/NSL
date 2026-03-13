import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../providers/standings_providers.dart';

class StandingsScreen extends ConsumerWidget {
  final String id;
  const StandingsScreen({super.key, required this.id});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final standingsAsync = ref.watch(standingsProvider(id));

    return Scaffold(
      appBar: AppBar(title: const Text('League Standings')),
      body: standingsAsync.when(
        data: (standings) {
          if (standings.isEmpty) return const Center(child: Text('Standings not generated yet.'));

          return SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: DataTable(
              columnSpacing: 16,
              columns: const [
                DataColumn(label: Text('#')),
                DataColumn(label: Text('Team')),
                DataColumn(label: Text('P')),
                DataColumn(label: Text('W')),
                DataColumn(label: Text('D')),
                DataColumn(label: Text('L')),
                DataColumn(label: Text('GF')),
                DataColumn(label: Text('GA')),
                DataColumn(label: Text('GD')),
                DataColumn(label: Text('Pts', style: TextStyle(fontWeight: FontWeight.bold))),
              ],
              rows: List.generate(standings.length, (index) {
                final s = standings[index];
                return DataRow(
                  cells: [
                    DataCell(Text('\${index + 1}')),
                    DataCell(Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (s.teamPhotoPath != null) ...[
                          CircleAvatar(radius: 12, backgroundImage: FileImage(File(s.teamPhotoPath!))),
                          const SizedBox(width: 8),
                        ],
                        Text(s.teamName, style: const TextStyle(fontWeight: FontWeight.w500)),
                      ],
                    )),
                    DataCell(Text('\${s.played}')),
                    DataCell(Text('\${s.won}')),
                    DataCell(Text('\${s.drawn}')),
                    DataCell(Text('\${s.lost}')),
                    DataCell(Text('\${s.goalsFor}')),
                    DataCell(Text('\${s.goalsAgainst}')),
                    DataCell(Text('\${s.goalDiff}')),
                    DataCell(Text('\${s.points}', style: const TextStyle(fontWeight: FontWeight.bold))),
                  ],
                );
              }),
            ),
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, st) => Center(child: Text('Error: \$e')),
      ),
    );
  }
}
