import 'package:eduvia_mobile/core/common/widgets/eduvia_empty_state.dart';
import 'package:eduvia_mobile/features/profile/presentation/widgets/profile_sub_page_scaffold.dart';
import 'package:flutter/material.dart';

/// Parent parental-control preferences: booking approval, recordings & digest.
class FamilyOversightPage extends StatelessWidget {
  const FamilyOversightPage({super.key, this.embedded = false});

  final bool embedded;

  @override
  Widget build(BuildContext context) {
    return ProfileSubPageScaffold(
      title: 'Family & oversight',
      subtitle: 'Booking approval, recordings & digest schedule',
      embedded: embedded,
      child: const EduviaEmptyState(
        icon: Icons.shield_outlined,
        title: 'Family & oversight controls',
        description:
            'Booking approval rules, recording playback, simplified child login, and weekly digest settings will configure here.',
      ),
    );
  }
}
