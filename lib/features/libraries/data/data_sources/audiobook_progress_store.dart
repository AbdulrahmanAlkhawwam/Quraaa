import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

/// Where the listener stopped in an audiobook.
class AudiobookProgress {
  const AudiobookProgress(this.chapter, this.position);

  final int chapter;
  final Duration position;
}

/// Remembers, on the device, where each audiobook was left and the
/// listener's preferred playback speed.
class AudiobookProgressStore {
  AudiobookProgressStore(this._prefs);

  final SharedPreferences _prefs;

  static const String _speedKey = 'audiobook.speed';
  static String _key(String bookId) => 'audiobook.progress.$bookId';

  static const List<double> speeds = <double>[0.5, 0.75, 1, 1.25, 1.5, 1.75, 2];

  AudiobookProgress? load(String bookId) {
    final String? raw = _prefs.getString(_key(bookId));
    if (raw == null) return null;
    try {
      final Map<String, dynamic> json = jsonDecode(raw) as Map<String, dynamic>;
      return AudiobookProgress(
        (json['chapter'] as num).toInt(),
        Duration(milliseconds: (json['ms'] as num).toInt()),
      );
    } catch (_) {
      return null;
    }
  }

  Future<void> save(String bookId, int chapter, Duration position) =>
      _prefs.setString(
        _key(bookId),
        jsonEncode(<String, int>{
          'chapter': chapter,
          'ms': position.inMilliseconds,
        }),
      );

  Future<void> clear(String bookId) => _prefs.remove(_key(bookId));

  double get speed {
    final double? s = _prefs.getDouble(_speedKey);
    return s != null && speeds.contains(s) ? s : 1;
  }

  Future<void> saveSpeed(double value) => _prefs.setDouble(_speedKey, value);
}
