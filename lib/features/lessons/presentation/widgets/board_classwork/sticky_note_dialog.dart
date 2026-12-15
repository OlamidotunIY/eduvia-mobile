import 'package:flutter/material.dart';

/// Dialog for adding or editing an on-board sticky note (`note` section).
class StickyNoteDialog extends StatefulWidget {
  const StickyNoteDialog({
    super.key,
    this.initialContent = '',
    this.initialTeacherOnly = false,
    this.isEditing = false,
  });

  final String initialContent;
  final bool initialTeacherOnly;
  final bool isEditing;

  @override
  State<StickyNoteDialog> createState() => _StickyNoteDialogState();
}

class _StickyNoteDialogState extends State<StickyNoteDialog> {
  late final TextEditingController _ctrl;
  late bool _teacherOnly;

  @override
  void initState() {
    super.initState();
    _ctrl = TextEditingController(text: widget.initialContent);
    _teacherOnly = widget.initialTeacherOnly;
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.isEditing ? 'Edit sticky note' : 'Add sticky note'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(
            controller: _ctrl,
            maxLines: 4,
            minLines: 3,
            autofocus: true,
            decoration: const InputDecoration(
              hintText: 'Key formula, reminder, or prompt…',
            ),
          ),
          if (!widget.isEditing) ...[
            const SizedBox(height: 8),
            SwitchListTile.adaptive(
              contentPadding: EdgeInsets.zero,
              value: _teacherOnly,
              onChanged: (v) => setState(() => _teacherOnly = v),
              title: const Text('Teacher only'),
            ),
          ],
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: () {
            final text = _ctrl.text.trim();
            if (text.isEmpty) return;
            Navigator.of(
              context,
            ).pop((content: text, isTeacherOnly: _teacherOnly));
          },
          child: Text(widget.isEditing ? 'Save' : 'Pin to board'),
        ),
      ],
    );
  }
}
