import 'dart:io';
import 'package:path/path.dart';
import 'package:path_provider/path_provider.dart';
import 'package:image_picker/image_picker.dart';
import 'package:uuid/uuid.dart';
import '../domain/team.dart';

class TeamPhotoService {
  static const _dir = 'team_photos';
  static const _dimension = 512;

  Future<String?> pickAndSave(ImageSource source) async {
    final picker = ImagePicker();
    final XFile? picked = await picker.pickImage(
      source: source,
      maxWidth: _dimension.toDouble(),
      maxHeight: _dimension.toDouble(),
      imageQuality: 80,
    );
    if (picked == null) return null;

    final dir = Directory(
        join((await getApplicationDocumentsDirectory()).path, _dir));
    await dir.create(recursive: true);

    final dest = join(dir.path, '${const Uuid().v4()}.jpg');
    await picked.saveTo(dest);
    return dest;
  }

  Future<void> deleteIfExists(String? path) async {
    if (path == null) return;
    final f = File(path);
    if (await f.exists()) await f.delete();
  }

  Future<void> deleteAllForTournament(List<Team> teams) async {
    for (final t in teams) {
      await deleteIfExists(t.photoPath);
    }
  }
}
