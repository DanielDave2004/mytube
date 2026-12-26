import 'package:material_ui/material_ui.dart';

import 'video.dart';
import 'widgets.dart';
import 'theme.dart';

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
      return Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: LibraryCard(
          child: ListTile(
            contentPadding: const EdgeInsets.symmetric(horizontal: 12),
            leading: Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: selectedTintOf(context),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                Icons.folder_outlined,
                color: selectedColorOf(context),
              ),
            ),
            title: Text(
              group.first.folder,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
            subtitle: Text(
              '${group.length} video${group.length == 1 ? "" : "s"}',
            ),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => onOpen(group.first.bucket),
          ),
        ),
      );
    },
  );
}
