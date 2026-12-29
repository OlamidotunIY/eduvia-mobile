import 'package:eduvia_mobile/core/common/widgets/app_logo.dart';
import 'package:eduvia_mobile/core/theme/app_pallet.dart';
import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

/// Full-screen minimal branded loading state matching [ServerWakingOverlay].
class LoadingScreen extends StatelessWidget {
  const LoadingScreen({
    super.key,
    this.title,
    this.message,
    this.icon = LucideIcons.sparkles,
  });

  final String? title;
  final String? message;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final pallet = context.pallet;
    final textTheme = Theme.of(context).textTheme;
    final displayTitle = title ?? 'Loading Eduvia';

    return Scaffold(
      body: RepaintBoundary(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 300),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const AppLogo(),
                  const SizedBox(height: 22),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(icon, size: 16, color: pallet.primary),
                      const SizedBox(width: 8),
                      Flexible(
                        child: Text(
                          displayTitle,
                          style: textTheme.titleMedium?.copyWith(
                            color: pallet.foreground,
                            fontWeight: FontWeight.w600,
                            letterSpacing: -0.2,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ),
                    ],
                  ),
                  if (message != null && message!.trim().isNotEmpty) ...[
                    const SizedBox(height: 6),
                    Text(
                      message!,
                      style: textTheme.bodySmall?.copyWith(
                        color: pallet.mutedForeground,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ],
                  const SizedBox(height: 18),
                  SizedBox(
                    width: 160,
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(999),
                      child: LinearProgressIndicator(
                        minHeight: 4,
                        backgroundColor: pallet.surfaceSubtle,
                        color: pallet.primary,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
