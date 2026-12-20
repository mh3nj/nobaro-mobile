import 'dart:convert';
import 'dart:io';
import 'package:path/path.dart' as p;
import '../../core/models/letter.dart';
import '../database/app_paths.dart';

class LettersRepository {
  final AppPaths _paths = AppPaths();

  Future<List<Letter>> load() async {
    final base = await _paths.basePath;
    final file = File(p.join(base, 'letters.json'));
    if (!await file.exists()) return [];
    try {
      final content = await file.readAsString();
      final data = jsonDecode(content);
      if (data is! List) return [];
      return data
          .whereType<Map>()
          .map((e) => Letter.fromJson(Map<String, dynamic>.from(e)))
          .where((l) => l.id.isNotEmpty)
          .toList();
    } catch (_) {
      return [];
    }
  }

  Future<void> save(List<Letter> letters) async {
    final base = await _paths.basePath;
    final file = File(p.join(base, 'letters.json'));
    await file.writeAsString(jsonEncode(letters.map((l) => l.toJson()).toList()));
  }
}
