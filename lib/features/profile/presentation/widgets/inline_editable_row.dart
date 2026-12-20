import 'package:eduvia_mobile/core/theme/app_input_styles.dart';
import 'package:eduvia_mobile/core/theme/app_pallet.dart';
import 'package:eduvia_mobile/core/theme/app_radius.dart';
import 'package:eduvia_mobile/core/theme/app_visual_density.dart';
import 'package:flutter/material.dart';

/// Information row with an inline editor toggle.
///
/// Clicking the edit icon turns the displayed value into an inline text field
/// pre-filled with [value], plus inline Save & Cancel actions.
class InlineEditableRow extends StatefulWidget {
  const InlineEditableRow({
    super.key,
    required this.icon,
    required this.label,
    required this.value,
    required this.onSave,
    this.placeholder = 'Not set',
    this.hintText,
    this.keyboardType,
    this.maxLines = 1,
    this.minLines,
    this.validator,
    this.saving = false,
  });

  final IconData icon;
  final String label;
  final String value;
  final Future<void> Function(String nextValue) onSave;
  final String placeholder;
  final String? hintText;
  final TextInputType? keyboardType;
  final int maxLines;
  final int? minLines;
  final String? Function(String?)? validator;
  final bool saving;

  @override
  State<InlineEditableRow> createState() => _InlineEditableRowState();
}

class _InlineEditableRowState extends State<InlineEditableRow> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _controller;
  bool _editing = false;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.value);
  }

  @override
  void didUpdateWidget(covariant InlineEditableRow oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!_editing && oldWidget.value != widget.value) {
      _controller.text = widget.value;
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _startEditing() {
    _controller.text = widget.value;
    setState(() => _editing = true);
  }

  void _cancelEditing() {
    _controller.text = widget.value;
    setState(() => _editing = false);
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? true)) return;
    final next = _controller.text.trim();
    if (next == widget.value.trim()) {
      setState(() => _editing = false);
      return;
    }
    await widget.onSave(next);
    if (mounted) {
      setState(() => _editing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final pallet = context.pallet;
    final density = context.visualDensity;
    final textTheme = Theme.of(context).textTheme;

    return Padding(
      padding: density.actionRowPadding,
      child: Row(
        crossAxisAlignment: _editing || widget.maxLines > 1
            ? CrossAxisAlignment.start
            : CrossAxisAlignment.center,
        children: [
          Container(
            width: density.rowIconSize,
            height: density.rowIconSize,
            decoration: BoxDecoration(
              color: pallet.muted,
              borderRadius: BorderRadius.circular(AppRadius.lg),
            ),
            child: Icon(widget.icon, size: 18, color: pallet.foreground),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: _editing
                ? Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          widget.label,
                          style: textTheme.labelMedium?.copyWith(
                            color: pallet.mutedForeground,
                          ),
                        ),
                        const SizedBox(height: 6),
                        TextFormField(
                          controller: _controller,
                          autofocus: true,
                          keyboardType: widget.keyboardType,
                          maxLines: widget.maxLines,
                          minLines: widget.minLines,
                          validator: widget.validator,
                          style: textTheme.bodyMedium?.copyWith(
                            color: pallet.foreground,
                          ),
                          decoration: InputDecoration(
                            hintText: widget.hintText ?? widget.label,
                            isDense: true,
                          ).applyDefaults(context.inputStyles.outlined),
                          onFieldSubmitted:
                              widget.maxLines == 1 ? (_) => _submit() : null,
                        ),
                        const SizedBox(height: 8),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            TextButton(
                              onPressed: widget.saving ? null : _cancelEditing,
                              child: const Text('Cancel'),
                            ),
                            const SizedBox(width: 6),
                            FilledButton.icon(
                              onPressed: widget.saving ? null : _submit,
                              icon: const Icon(Icons.check_rounded, size: 16),
                              label: const Text('Save'),
                            ),
                          ],
                        ),
                      ],
                    ),
                  )
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.label,
                        style: textTheme.labelLarge?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        widget.value.trim().isNotEmpty
                            ? widget.value
                            : widget.placeholder,
                        style: textTheme.bodySmall?.copyWith(
                          color: pallet.mutedForeground,
                        ),
                      ),
                    ],
                  ),
          ),
          if (!_editing)
            IconButton(
              tooltip: 'Edit ${widget.label.toLowerCase()}',
              onPressed: widget.saving ? null : _startEditing,
              icon: Icon(
                Icons.edit_outlined,
                size: 18,
                color: pallet.mutedForeground,
              ),
            ),
        ],
      ),
    );
  }
}
