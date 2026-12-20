import 'package:eduvia_mobile/core/common/widgets/eduvia_empty_state.dart';
import 'package:eduvia_mobile/features/profile/presentation/widgets/profile_sub_page_scaffold.dart';
import 'package:flutter/material.dart';

/// Teacher lesson duration, buffer time, and automation preferences page.
class TeachingPreferencesPage extends StatelessWidget {
  const TeachingPreferencesPage({super.key, this.embedded = false});

  final bool embedded;

  @override
  Widget build(BuildContext context) {
    return ProfileSubPageScaffold(
      title: 'Teaching preferences',
      subtitle: 'Lesson duration, buffer time & automation',
      embedded: embedded,
      child: const EduviaEmptyState(
        icon: Icons.event_note_outlined,
        title: 'Teaching preferences not synced',
        description:
            'Default lesson duration, buffer minutes, AI note drafting, and instant booking defaults will configure here.',
      ),
    );
  }
}
