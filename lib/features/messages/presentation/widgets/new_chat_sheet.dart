/// Purpose:
///   Draggable grouped New Chat contact picker sheet backed by
///   `GET /conversations/contacts?orgId=...`, mirroring Web's `NewChatDialog`.
///
/// Responsibilities:
///   - Fetch role-scoped contacts from `MessagesRemoteDataSource.listContacts`.
///   - Filter by `All`, `Direct`, or `Groups` plus search query.
///   - Group contacts under section headers and emit the chosen contact.
///
/// Non-responsibilities:
///   - Does not create conversations directly (caller handles navigation).
///
/// Collaborators:
///   - `MessagesRemoteDataSource`, `showEduviaDraggableSheet`, `MessagesPage`.
library;

import 'package:eduvia_mobile/core/common/widgets/eduvia_draggable_sheet.dart';
import 'package:eduvia_mobile/core/common/widgets/loader.dart';
import 'package:eduvia_mobile/core/di/service_locator.dart';
import 'package:eduvia_mobile/core/theme/app_pallet.dart';
import 'package:eduvia_mobile/core/theme/app_radius.dart';
import 'package:eduvia_mobile/features/messages/data/datasources/messages_remote_data_source.dart';
import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

Future<ConversationContact?> showNewChatSheet(
  BuildContext context, {
  required String? orgId,
}) {
  return showEduviaDraggableSheet<ConversationContact>(
    context: context,
    initialChildSize: 0.72,
    minChildSize: 0.45,
    maxChildSize: 0.92,
    builder: (ctx, controller) => _NewChatSheetBody(
      orgId: orgId,
      scrollController: controller,
    ),
  );
}

class _NewChatSheetBody extends StatefulWidget {
  const _NewChatSheetBody({
    required this.orgId,
    required this.scrollController,
  });

  final String? orgId;
  final ScrollController scrollController;

  @override
  State<_NewChatSheetBody> createState() => _NewChatSheetBodyState();
}

class _NewChatSheetBodyState extends State<_NewChatSheetBody> {
  final _remote = sl<MessagesRemoteDataSource>();
  List<ConversationContact> _contacts = const [];
  String _search = '';
  String _filter = 'all';
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final list = await _remote.listContacts(orgId: widget.orgId);
      if (!mounted) return;
      setState(() {
        _contacts = list;
        _loading = false;
      });
    } on Object catch (err) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = err.toString();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final pallet = context.pallet;
    final textTheme = Theme.of(context).textTheme;
    final q = _search.trim().toLowerCase();

    final grouped = <String, List<ConversationContact>>{};
    for (final c in _contacts) {
      if (_filter != 'all' && c.type != _filter) continue;
      if (q.isNotEmpty &&
          !c.name.toLowerCase().contains(q) &&
          !c.role.toLowerCase().contains(q) &&
          !c.group.toLowerCase().contains(q)) {
        continue;
      }
      grouped.putIfAbsent(c.group, () => []).add(c);
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'New Message',
                style: textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                'Start a direct or classroom group chat based on your role.',
                style: textTheme.bodySmall?.copyWith(
                  color: pallet.mutedForeground,
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  for (final entry in const [
                    ('all', 'All'),
                    ('direct', 'Direct'),
                    ('group', 'Groups'),
                  ]) ...[
                    ChoiceChip(
                      label: Text(entry.$2),
                      selected: _filter == entry.$1,
                      onSelected: (_) => setState(() => _filter = entry.$1),
                    ),
                    const SizedBox(width: 8),
                  ],
                ],
              ),
              const SizedBox(height: 10),
              TextField(
                onChanged: (v) => setState(() => _search = v),
                decoration: InputDecoration(
                  hintText: 'Search contacts...',
                  prefixIcon: const Icon(LucideIcons.search, size: 16),
                  isDense: true,
                  filled: true,
                  fillColor: pallet.muted.withValues(alpha: 0.4),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(AppRadius.lg),
                    borderSide: BorderSide(color: pallet.border),
                  ),
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: _loading
              ? const Center(child: Loader())
              : _error != null
                  ? Center(
                      child: Padding(
                        padding: const EdgeInsets.all(24),
                        child: Text(_error!, textAlign: TextAlign.center),
                      ),
                    )
                  : grouped.isEmpty
                      ? Center(
                          child: Text(
                            _contacts.isEmpty
                                ? 'No available contacts found in this organization.'
                                : 'No matching contacts found.',
                            style: textTheme.bodySmall?.copyWith(
                              color: pallet.mutedForeground,
                            ),
                          ),
                        )
                      : ListView(
                          controller: widget.scrollController,
                          padding: const EdgeInsets.fromLTRB(12, 0, 12, 24),
                          children: [
                            for (final entry in grouped.entries) ...[
                              Padding(
                                padding: const EdgeInsets.fromLTRB(12, 12, 12, 4),
                                child: Text(
                                  entry.key.toUpperCase(),
                                  style: textTheme.labelSmall?.copyWith(
                                    color: pallet.mutedForeground,
                                    fontWeight: FontWeight.w700,
                                    letterSpacing: 0.6,
                                  ),
                                ),
                              ),
                              for (final contact in entry.value)
                                ListTile(
                                  leading: CircleAvatar(
                                    backgroundColor:
                                        pallet.primary.withValues(alpha: 0.14),
                                    child: Icon(
                                      contact.isGroup
                                          ? LucideIcons.users
                                          : LucideIcons.user,
                                      size: 18,
                                      color: pallet.primary,
                                    ),
                                  ),
                                  title: Text(
                                    contact.name,
                                    style: textTheme.bodyMedium?.copyWith(
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  subtitle: Text(
                                    contact.role,
                                    style: textTheme.bodySmall?.copyWith(
                                      color: pallet.mutedForeground,
                                    ),
                                  ),
                                  trailing: Icon(
                                    LucideIcons.messageSquare,
                                    size: 16,
                                    color: pallet.mutedForeground,
                                  ),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(
                                      AppRadius.lg,
                                    ),
                                  ),
                                  onTap: () =>
                                      Navigator.of(context).pop(contact),
                                ),
                            ],
                          ],
                        ),
        ),
      ],
    );
  }
}
