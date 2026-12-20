import 'package:eduvia_mobile/core/common/widgets/eduvia_empty_state.dart';
import 'package:eduvia_mobile/features/profile/presentation/models/profile_section.dart';
import 'package:eduvia_mobile/features/profile/presentation/widgets/profile_sub_page_scaffold.dart';
import 'package:eduvia_mobile/features/profile/presentation/widgets/profile_sub_tab_bar.dart';
import 'package:flutter/material.dart';

/// Classroom Learning Board & Audio/Video default configuration page.
class ClassroomMediaPage extends StatefulWidget {
  const ClassroomMediaPage({super.key, this.embedded = false});

  final bool embedded;

  @override
  State<ClassroomMediaPage> createState() => _ClassroomMediaPageState();
}

class _ClassroomMediaPageState extends State<ClassroomMediaPage> {
  String _selectedTab = 'board';

  @override
  Widget build(BuildContext context) {
    final tabs =
        describeProfileSection(ProfileSectionId.classroomMedia).subTabs;
    final emptyMeta = _selectedTab == 'audio_video'
        ? (
            Icons.videocam_outlined,
            'Audio & video preferences',
            'Default camera, microphone, speakers, noise suppression, and echo cancellation settings will configure here.',
          )
        : (
            Icons.draw_outlined,
            'Learning board defaults',
            'Default canvas surface, grid lines, stroke smoothing, and auto-save interval preferences will configure here.',
          );

    return ProfileSubPageScaffold(
      title: 'Learning board & A/V',
      subtitle: 'Canvas surface defaults & camera/mic preferences',
      embedded: widget.embedded,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ProfileSubTabBar(
            tabs: tabs,
            selectedId: _selectedTab,
            onSelected: (id) => setState(() => _selectedTab = id),
          ),
          const SizedBox(height: 28),
          EduviaEmptyState(
            icon: emptyMeta.$1,
            title: emptyMeta.$2,
            description: emptyMeta.$3,
          ),
        ],
      ),
    );
  }
}
