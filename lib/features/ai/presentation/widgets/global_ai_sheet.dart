import 'package:eduvia_mobile/core/di/service_locator.dart';
import 'package:eduvia_mobile/core/network/api_client.dart';
import 'package:eduvia_mobile/features/ai/data/teacher_ai_api.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

Future<void> showGlobalTeacherAiSheet(
  BuildContext context, {
  required String organizationId,
  required String currentRoute,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: Theme.of(context).colorScheme.surface,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (_) => _GlobalTeacherAiSheet(
      organizationId: organizationId,
      currentRoute: currentRoute,
    ),
  );
}

class _GlobalTeacherAiSheet extends StatefulWidget {
  const _GlobalTeacherAiSheet({
    required this.organizationId,
    required this.currentRoute,
  });

  final String organizationId;
  final String currentRoute;

  @override
  State<_GlobalTeacherAiSheet> createState() => _GlobalTeacherAiSheetState();
}

class _GlobalTeacherAiSheetState extends State<_GlobalTeacherAiSheet> {
  late final TeacherAiApi _api = TeacherAiApi(sl<ApiClient>());
  final TextEditingController _controller = TextEditingController();
  final List<Map<String, dynamic>> _messages = [];
  final List<Map<String, dynamic>> _proposals = [];
  final List<Map<String, dynamic>> _uiActions = [];

  String? _conversationId;
  String _streamingText = '';
  String? _statusLabel;
  bool _sending = false;
  String? _error;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<String> _ensureConversation() async {
    if (_conversationId != null) return _conversationId!;
    final created = await _api.createConversation(widget.organizationId);
    final id = created['id'] as String?;
    if (id == null || id.isEmpty) {
      throw StateError('Failed to create AI conversation');
    }
    _conversationId = id;
    return id;
  }

  Future<void> _send() async {
    final text = _controller.text.trim();
    if (text.isEmpty || _sending) return;

    _controller.clear();
    setState(() {
      _sending = true;
      _error = null;
      _streamingText = '';
      _statusLabel = 'Thinking…';
      _uiActions.clear();
      _messages.add({'role': 'user', 'content': text});
    });

    try {
      final convId = await _ensureConversation();
      var accumulated = '';

      await for (final evt in _api.streamMessage(
        widget.organizationId,
        convId,
        message: text,
        uiContext: {
          'currentViewId': 'mobile_workspace',
          'currentRoute': widget.currentRoute,
          'activeEntityIds': {'organizationId': widget.organizationId},
        },
      )) {
        if (!mounted) return;
        if (evt.event == 'status') {
          setState(() {
            _statusLabel =
                (evt.data['message'] ?? evt.data['status'] ?? 'Working…')
                    .toString();
          });
        } else if (evt.event == 'delta') {
          final delta = (evt.data['delta'] ?? evt.data['text'] ?? '').toString();
          if (delta.isNotEmpty) {
            accumulated += delta;
            setState(() => _streamingText = accumulated);
          }
        } else if (evt.event == 'proposal' && evt.data['proposal'] is Map) {
          setState(() {
            _proposals.insert(
              0,
              Map<String, dynamic>.from(evt.data['proposal'] as Map),
            );
          });
        } else if (evt.event == 'ui_action') {
          final action = evt.data['action'] is Map
              ? Map<String, dynamic>.from(evt.data['action'] as Map)
              : evt.data;
          if (action['label'] != null) {
            setState(() => _uiActions.add(action));
          }
        } else if (evt.event == 'error') {
          setState(() {
            _error = (evt.data['message'] ?? 'AI error').toString();
          });
        }
      }

      if (mounted && accumulated.isNotEmpty) {
        setState(() {
          _messages.add({'role': 'assistant', 'content': accumulated});
          _streamingText = '';
          _statusLabel = null;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _error = e.toString();
          _statusLabel = null;
        });
      }
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  Future<void> _handleProposal(String proposalId, bool approve) async {
    final updated = approve
        ? await _api.approveProposal(widget.organizationId, proposalId)
        : await _api.rejectProposal(widget.organizationId, proposalId);
    if (!mounted) return;
    setState(() {
      final idx = _proposals.indexWhere((p) => p['id'] == proposalId);
      if (idx >= 0) _proposals[idx] = updated;
    });
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;
    return Padding(
      padding: EdgeInsets.only(bottom: bottomInset),
      child: SizedBox(
        height: MediaQuery.of(context).size.height * 0.78,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 8, 8),
              child: Row(
                children: [
                  const Icon(Icons.auto_awesome, size: 20),
                  const SizedBox(width: 8),
                  const Expanded(
                    child: Text(
                      'Eduvia AI Assistant',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                ],
              ),
            ),
            const Divider(height: 1),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  if (_messages.isEmpty && _streamingText.isEmpty)
                    const Text(
                      'Ask Eduvia AI to plan a lesson, draft assessments, or summarize student progress.',
                      style: TextStyle(fontSize: 13),
                    ),
                  for (final msg in _messages)
                    Align(
                      alignment: msg['role'] == 'user'
                          ? Alignment.centerRight
                          : Alignment.centerLeft,
                      child: Container(
                        margin: const EdgeInsets.only(bottom: 10),
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: msg['role'] == 'user'
                              ? Theme.of(context).colorScheme.primary
                              : Theme.of(context).colorScheme.surfaceContainerHighest,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          (msg['content'] ?? '').toString(),
                          style: TextStyle(
                            color: msg['role'] == 'user'
                                ? Theme.of(context).colorScheme.onPrimary
                                : null,
                          ),
                        ),
                      ),
                    ),
                  if (_streamingText.isNotEmpty)
                    Container(
                      margin: const EdgeInsets.only(bottom: 10),
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Theme.of(context).colorScheme.surfaceContainerHighest,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(_streamingText),
                    ),
                  for (final action in _uiActions)
                    Card(
                      child: ListTile(
                        dense: true,
                        title: Text((action['label'] ?? '').toString()),
                        trailing: const Icon(Icons.arrow_forward_ios, size: 14),
                        onTap: () {
                          final route = action['route'] as String?;
                          Navigator.of(context).pop();
                          if (route != null && route.isNotEmpty) {
                            context.go(route);
                          }
                        },
                      ),
                    ),
                  for (final p in _proposals)
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(12),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              (p['humanSummary'] ?? '').toString(),
                              style: const TextStyle(fontWeight: FontWeight.w600),
                            ),
                            const SizedBox(height: 8),
                            if (p['status'] == 'pending')
                              Row(
                                children: [
                                  Expanded(
                                    child: FilledButton(
                                      onPressed: () =>
                                          _handleProposal(p['id'].toString(), true),
                                      child: const Text('Approve'),
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: OutlinedButton(
                                      onPressed: () =>
                                          _handleProposal(p['id'].toString(), false),
                                      child: const Text('Reject'),
                                    ),
                                  ),
                                ],
                              )
                            else
                              Text('Status: ${p['status']}'),
                          ],
                        ),
                      ),
                    ),
                  if (_statusLabel != null)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 6),
                      child: Row(
                        children: [
                          const SizedBox(
                            width: 14,
                            height: 14,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          ),
                          const SizedBox(width: 8),
                          Text(_statusLabel!, style: const TextStyle(fontSize: 12)),
                        ],
                      ),
                    ),
                  if (_error != null)
                    Text(
                      _error!,
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.error,
                        fontSize: 12,
                      ),
                    ),
                ],
              ),
            ),
            const Divider(height: 1),
            Padding(
              padding: const EdgeInsets.all(12),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _controller,
                      decoration: const InputDecoration(
                        hintText: 'Ask Eduvia AI…',
                        border: OutlineInputBorder(),
                        isDense: true,
                      ),
                      onSubmitted: (_) => _send(),
                    ),
                  ),
                  const SizedBox(width: 8),
                  IconButton.filled(
                    onPressed: _sending ? null : _send,
                    icon: const Icon(Icons.send),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
