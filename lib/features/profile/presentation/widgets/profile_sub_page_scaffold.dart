import 'package:eduvia_mobile/core/common/entities/user.dart';
import 'package:eduvia_mobile/core/common/widgets/eduvia_header.dart';
import 'package:eduvia_mobile/core/theme/app_visual_density.dart';
import 'package:flutter/material.dart';

/// Shared responsive wrapper for dedicated Profile sub-pages.
///
/// When [embedded] is `false` (Mobile push routes), wraps [child] in a
/// full-screen `Scaffold` with a back-button [EduviaHeader] and centered scroll
/// container. When [embedded] is `true` (Tablet Master-Detail right pane),
/// renders only the padded scrollable content cleanly under the Tablet header.
class ProfileSubPageScaffold extends StatelessWidget {
  const ProfileSubPageScaffold({
    super.key,
    required this.title,
    required this.subtitle,
    required this.child,
    this.embedded = false,
    this.showBackButton = true,
    this.actions = const [],
  });

  final String title;
  final String subtitle;
  final Widget child;
  final bool embedded;
  final bool showBackButton;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    final density = context.visualDensity;
    final content = Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: embedded ? 780 : 740),
        child: ListView(
          padding: density.pagePadding(embedded: embedded),
          children: [child],
        ),
      ),
    );

    if (embedded) return content;

    return Scaffold(
      body: Column(
        children: [
          EduviaHeader(
            title: title,
            subtitle: subtitle,
            showBackButton: showBackButton,
            actions: actions,
          ),
          Expanded(child: content),
        ],
      ),
    );
  }
}

/// Shared sign-out confirmation dialog used across Mobile & Tablet Profile.
Future<void> confirmProfileSignOut(
  BuildContext context, {
  required VoidCallback onConfirm,
}) async {
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: const Text('Sign out?'),
      content: const Text(
        'You will need to sign back in to access your Eduvia workspace.',
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(dialogContext).pop(false),
          child: const Text('Cancel'),
        ),
        TextButton(
          onPressed: () => Navigator.of(dialogContext).pop(true),
          child: const Text('Sign out'),
        ),
      ],
    ),
  );
  if (confirmed == true) {
    onConfirm();
  }
}

String profileRoleLabel(UserRole role) {
  return switch (role) {
    UserRole.teacher => 'Teacher',
    UserRole.student => 'Student',
    UserRole.parent => 'Parent',
    UserRole.admin => 'Admin',
    UserRole.pending => 'Member',
  };
}
