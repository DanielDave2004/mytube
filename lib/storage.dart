import 'dart:convert';

import 'package:flutter/services.dart';

import 'video.dart';

const media = MethodChannel('mytube/media');

class LibraryStore {
  bool dark = false, grid = false;
  int sort = 0;
  List<String> stars = [], history = [];
  Future<void> load() async {
    final data = jsonDecode(await media.invokeMethod<String>('load') ?? '{}');
    dark = data['dark'] ?? false;
    grid = data['grid'] ?? false;
    sort = data['sort'] ?? 0;
    stars = List<String>.from(data['stars'] ?? []);
    history = List<String>.from(data['history'] ?? []);
  }

  void save() {
    media.invokeMethod<void>(
      'save',
      jsonEncode({
        'dark': dark,
        'grid': grid,
        'sort': sort,
        'stars': stars,
        'history': history,
      }),
    );
  }

  void toggleFavorite(ClipInfo video) {
    if (!stars.remove(video.uri)) stars.add(video.uri);
    save();
  }

  void record(ClipInfo video) {
    history.remove(video.uri);
    history.insert(0, video.uri);
    history = history.take(100).toList();
    save();
  }

  void clearHistory() {
    history.clear();
    save();
  }
}
