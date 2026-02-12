import 'dart:convert';
import 'package:flutter/foundation.dart';

class SaveService {
  static const _saveKey = 'game_scout_save';

  Future<void> saveGame(String data) async {
    if (kIsWeb) {
      // Use web storage
      await _webSave(data);
    }
  }

  Future<String?> loadGame() async {
    if (kIsWeb) {
      return _webLoad();
    }
    return null;
  }

  Future<void> _webSave(String data) async {
    try {
      // Using dart:html would break non-web, so we use a universal approach
      // We'll store in memory for now - in production use shared_preferences
      _inMemorySave = data;
    } catch (_) {}
  }

  Future<String?> _webLoad() async {
    return _inMemorySave;
  }

  static String? _inMemorySave;
}
