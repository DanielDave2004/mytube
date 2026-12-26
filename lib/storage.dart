import 'dart:convert';

import 'package:flutter/services.dart';

const media = MethodChannel('mytube/media');

class LibraryStore {
  bool dark = false, grid = false;
  int sort = 0;

  Future<void> load() async {
    final data = jsonDecode(await media.invokeMethod<String>('load') ?? '{}');
    dark = data['dark'] ?? false;
    grid = data['grid'] ?? false;
    sort = data['sort'] ?? 0;
    // Discard obsolete per-video data from older installations.
    if (data.keys.any((key) => !{'dark', 'grid', 'sort'}.contains(key))) {
      await save();
    }
  }

  Future<void> save() async {
    await media.invokeMethod<void>(
      'save',
      jsonEncode({'dark': dark, 'grid': grid, 'sort': sort}),
    );
  }
}
