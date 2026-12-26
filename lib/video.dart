import 'dart:math';

String clock(Duration d) {
  String two(int n) => n.toString().padLeft(2, '0');
  return '${d.inHours > 0 ? "${d.inHours}:" : ""}${two(d.inMinutes % 60)}:${two(d.inSeconds % 60)}';
}

class ClipInfo {
  ClipInfo(Map data)
    : resolution = '${min(data["width"] as int, data["height"] as int)}p',
      uri = data['uri'],
      name = (data['title'] as String? ?? 'Untitled').replaceFirst(
        RegExp(r'\.[^.]+$'),
        '',
      ),
      duration = Duration(milliseconds: data['duration']),
      bytes = data['bytes'],
      folder = data['folder'] ?? 'Other',
      bucket = data['bucket'] ?? 'other',
      dimensions = '${data["width"]}×${data["height"]}';
  final String uri, name, folder, bucket, dimensions, resolution;
  final Duration duration;
  final int bytes;
  String get size => bytes >= 1073741824
      ? '${(bytes / 1073741824).toStringAsFixed(2)} GB'
      : '${(bytes / 1048576).toStringAsFixed(1)} MB';
}
