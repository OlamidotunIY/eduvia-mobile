import 'package:eduvia_mobile/core/common/widgets/eduvia_empty_state.dart';
import 'package:eduvia_mobile/features/profile/presentation/widgets/profile_sub_page_scaffold.dart';
import 'package:flutter/material.dart';

/// Parent hub for linked learner profiles and child account registration.
class ParentChildrenPage extends StatelessWidget {
  const ParentChildrenPage({super.key, this.embedded = false});

  final bool embedded;

  @override
  Widget build(BuildContext context) {
    return ProfileSubPageScaffold(
      title: 'My children',
      subtitle: 'Linked learner accounts & academic overview',
      embedded: embedded,
      child: const EduviaEmptyState(
        icon: Icons.family_restroom_outlined,
        title: 'No children loaded',
        description:
            'Linked learner accounts and child registration will appear here once synced with your parent profile.',
      ),
    );
  }
}
