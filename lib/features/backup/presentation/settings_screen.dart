import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:file_picker/file_picker.dart';
import '../../../providers/tournament_providers.dart';
import '../data/backup_service.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final activeTourId = ref.watch(activeTournamentProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Settings & Backup')),
      body: ListView(
        children: [
          const ListTile(
            title: Text('Backup / Restore', style: TextStyle(fontWeight: FontWeight.bold)),
          ),
          ListTile(
            leading: const Icon(Icons.download),
            title: const Text('Export Current Tournament (JSON)'),
            subtitle: const Text('Share JSON backup file'),
            enabled: activeTourId != null,
            onTap: () async {
              if (activeTourId == null) return;
              try {
                final dbHelper = ref.read(databaseHelperProvider);
                final backupService = BackupService(dbHelper);
                await backupService.exportTournament(activeTourId);
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Export successful')));
                }
              } catch (e) {
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Export failed: \$e')));
                }
              }
            },
          ),
          ListTile(
            leading: const Icon(Icons.upload),
            title: const Text('Import Tournament (JSON)'),
            subtitle: const Text('Restore from backup file'),
            onTap: () async {
              try {
                FilePickerResult? result = await FilePicker.platform.pickFiles(
                  type: FileType.any,
                );
                
                if (result != null) {
                  File file = File(result.files.single.path!);
                  String jsonString = await file.readAsString();
                  
                  final dbHelper = ref.read(databaseHelperProvider);
                  final backupService = BackupService(dbHelper);
                  await backupService.importTournament(jsonString);
                  
                  ref.invalidate(tournamentListProvider);
                  
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Import successful')));
                    Navigator.pop(context);
                  }
                }
              } catch (e) {
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Import failed: \$e')));
                }
              }
            },
          ),
        ],
      ),
    );
  }
}
