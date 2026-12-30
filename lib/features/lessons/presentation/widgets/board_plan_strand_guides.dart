/// Purpose:
///   Read-only mobile widget displaying platform-seeded `StrandLessonGuide` items
///   loaded from `GET /curricula/strands/guides?nodeIds=...`.
///
/// What it deliberately does NOT do:
///   - Never provides editing controls (guides are platform-seeded and read-only).
library;

import 'package:eduvia_mobile/core/common/widgets/eduvia_badge.dart';
import 'package:eduvia_mobile/core/di/service_locator.dart';
import 'package:eduvia_mobile/core/network/api_client.dart';
import 'package:eduvia_mobile/core/theme/app_pallet.dart';
import 'package:eduvia_mobile/core/theme/app_radius.dart';
import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

class StrandLessonGuidesSection extends StatefulWidget {
  const StrandLessonGuidesSection({
    super.key,
    required this.strandNodeIds,
  });

  final List<String> strandNodeIds;

  @override
  State<StrandLessonGuidesSection> createState() =>
      _StrandLessonGuidesSectionState();
}

class _StrandLessonGuidesSectionState extends State<StrandLessonGuidesSection> {
  List<Map<String, dynamic>> _guides = const [];
  bool _loading = false;
  String _loadedKey = '';

  @override
  void initState() {
    super.initState();
    _loadIfNeeded();
  }

  @override
  void didUpdateWidget(covariant StrandLessonGuidesSection oldWidget) {
    super.didUpdateWidget(oldWidget);
    _loadIfNeeded();
  }

  Future<void> _loadIfNeeded() async {
    final ids = widget.strandNodeIds.map((e) => e.trim()).where((e) => e.isNotEmpty).toList()
      ..sort();
    final key = ids.join(',');
    if (key == _loadedKey) return;
    _loadedKey = key;
    if (ids.isEmpty || !sl.isRegistered<ApiClient>()) {
      if (mounted) setState(() => _guides = const []);
      return;
    }
    setState(() => _loading = true);
    try {
      final resp = await sl<ApiClient>().dio.get<List<dynamic>>(
        '/curricula/strands/guides',
        queryParameters: {'nodeIds': key},
      );
      final data = resp.data ?? const [];
      if (!mounted) return;
      setState(() {
        _guides = data
            .whereType<Map>()
            .map((e) => Map<String, dynamic>.from(e))
            .toList(growable: false);
        _loading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _guides = const [];
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final pallet = context.pallet;
    final theme = Theme.of(context);
    if (_loading) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 8),
        child: LinearProgressIndicator(),
      );
    }
    if (_guides.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 14),
        Row(
          children: [
            Icon(LucideIcons.bookOpenCheck, size: 15, color: pallet.primary),
            const SizedBox(width: 6),
            Text(
              'Platform Strand Guides',
              style: theme.textTheme.labelLarge,
            ),
            const Spacer(),
            const EduviaBadge(
              label: 'Read-only',
              variant: EduviaBadgeVariant.outline,
              compact: true,
            ),
          ],
        ),
        const SizedBox(height: 8),
        for (final g in _guides)
          Container(
            width: double.infinity,
            margin: const EdgeInsets.only(bottom: 8),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: pallet.muted.withValues(alpha: 0.4),
              borderRadius: BorderRadius.circular(AppRadius.md),
              border: Border.all(color: pallet.border),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  g['title']?.toString() ?? 'Strand Guide',
                  style: theme.textTheme.labelLarge,
                ),
                if (g['summary'] is String && (g['summary'] as String).isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Text(
                    g['summary'] as String,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: pallet.mutedForeground,
                    ),
                  ),
                ],
                if (g['objectives'] is List)
                  for (final obj in (g['objectives'] as List).take(5))
                    Padding(
                      padding: const EdgeInsets.only(top: 3),
                      child: Text(
                        '• $obj',
                        style: theme.textTheme.bodySmall,
                      ),
                    ),
              ],
            ),
          ),
      ],
    );
  }
}
