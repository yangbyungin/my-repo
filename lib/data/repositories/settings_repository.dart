import 'package:sqflite/sqflite.dart';

import '../../core/utils/date_time.dart';
import '../models/models.dart';

class SettingsRepository {
  SettingsRepository(this._db);

  final Database _db;

  Future<AppSettings> get() async {
    final rows = await _db.query('app_settings', where: 'id = 1', limit: 1);
    if (rows.isEmpty) {
      return AppSettings(geminiApiKey: null, geminiModel: null);
    }
    final row = rows.first;
    return AppSettings(
      geminiApiKey: row['gemini_api_key'] as String?,
      geminiModel: row['gemini_model'] as String?,
    );
  }

  Future<void> save({String? geminiApiKey, String? geminiModel}) async {
    await _db.update(
      'app_settings',
      {
        'gemini_api_key': _emptyToNull(geminiApiKey),
        'gemini_model': _emptyToNull(geminiModel),
        'updated_at': AppDateTime.nowIso(),
      },
      where: 'id = 1',
    );
  }

  String? _emptyToNull(String? value) {
    if (value == null) return null;
    final trimmed = value.trim();
    return trimmed.isEmpty ? null : trimmed;
  }
}
