import 'package:material_ui/material_ui.dart';

import 'video.dart';

List<List<ClipInfo>> groupByFolder(List<ClipInfo> videos) {
  final folders = <String, List<ClipInfo>>{};
  for (final video in videos) {
    (folders[video.bucket] ??= []).add(video);
  }
  return folders.values.toList();
}

class FolderList extends StatelessWidget {
  const FolderList({super.key, required this.groups, required this.onOpen});
  final List<List<ClipInfo>> groups;
  final ValueChanged<String> onOpen;
  @override
  Widget build(BuildContext context) => ListView.builder(
    physics: const AlwaysScrollableScrollPhysics(),
    itemCount: groups.length,
    itemBuilder: (_, i) {
      final group = groups[i];
      return ListTile(
        leading: const Icon(Icons.folder_outlined),
        title: Text(group.first.folder),
        subtitle: Text('${group.length} video${group.length == 1 ? "" : "s"}'),
        trailing: const Icon(Icons.chevron_right),
        onTap: () => onOpen(group.first.bucket),
      );
    },
  );
}
