import 'package:eduvia_mobile/core/common/utils/show_snackbar.dart';
import 'package:eduvia_mobile/core/common/widgets/eduvia_badge.dart';
import 'package:eduvia_mobile/core/common/widgets/eduvia_button.dart';
import 'package:eduvia_mobile/core/di/service_locator.dart';
import 'package:eduvia_mobile/core/network/storage_upload_service.dart';
import 'package:eduvia_mobile/core/theme/app_pallet.dart';
import 'package:eduvia_mobile/core/theme/app_radius.dart';
import 'package:eduvia_mobile/features/lessons/domain/entities/lesson_board.dart';
import 'package:eduvia_mobile/features/lessons/domain/entities/question_bank_item.dart';
import 'package:eduvia_mobile/features/lessons/domain/entities/student_board_response.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

/// Student Answer dialog/sheet supporting MCQ options, written text responses,
/// and handwritten photo / PDF uploads (`folder: 'student-responses'`),
/// mirroring `eduvia-web`'s `StudentAnswerDialog`.
class StudentAnswerSheet extends StatefulWidget {
  const StudentAnswerSheet({
    super.key,
    required this.orgId,
    required this.question,
    required this.index,
    this.questionDetail,
    this.existingResponse,
    required this.isReadOnly,
    required this.onSubmit,
  });

  final String orgId;
  final BoardQuestion question;
  final int index;
  final QuestionBankItem? questionDetail;
  final StudentBoardResponse? existingResponse;
  final bool isReadOnly;
  final void Function({
    required String responseType,
    String? textContent,
    String? selectedOption,
    String? imageUrl,
  }) onSubmit;

  @override
  State<StudentAnswerSheet> createState() => _StudentAnswerSheetState();
}

class _StudentAnswerSheetState extends State<StudentAnswerSheet> {
  static final _imagePicker = ImagePicker();
  String? _selectedOption;
  String? _uploadedUrl;
  String? _uploadedFileName;
  bool _isUploading = false;
  late final TextEditingController _textCtrl;

  @override
  void initState() {
    super.initState();
    _selectedOption = widget.existingResponse?.selectedOption;
    _uploadedUrl = widget.existingResponse?.imageUrl;
    _textCtrl = TextEditingController(
      text: widget.existingResponse?.textContent ?? '',
    );
  }

  @override
  void dispose() {
    _textCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickAndUploadImage(ImageSource source) async {
    try {
      final picked = await _imagePicker.pickImage(
        source: source,
        maxWidth: 1920,
        imageQuality: 85,
      );
      if (picked == null || !mounted) return;
      setState(() => _isUploading = true);
      final bytes = await picked.readAsBytes();
      final lower = picked.name.toLowerCase();
      final mime = lower.endsWith('.png')
          ? 'image/png'
          : lower.endsWith('.webp')
              ? 'image/webp'
              : 'image/jpeg';
      final asset = await sl<StorageUploadService>().uploadBytes(
        bytes: bytes,
        filename: picked.name.isEmpty ? 'handwritten-answer.jpg' : picked.name,
        folder: 'student-responses',
        orgId: widget.orgId,
        contentType: mime,
      );
      if (!mounted) return;
      setState(() {
        _uploadedUrl = asset.url;
        _uploadedFileName = asset.name;
        _isUploading = false;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() => _isUploading = false);
      showSnackBar(context, 'Upload failed: $error');
    }
  }

  Future<void> _pickAndUploadPdf() async {
    try {
      final result = await FilePicker.pickFiles(
        type: FileType.custom,
        allowedExtensions: const ['pdf'],
        withData: true,
      );
      if (result == null || result.files.isEmpty || !mounted) return;
      final file = result.files.first;
      final bytes = file.bytes;
      if (bytes == null || bytes.isEmpty) {
        showSnackBar(context, 'Could not read the selected PDF.');
        return;
      }
      setState(() => _isUploading = true);
      final safeName = file.name.isEmpty ? 'handwritten-answer.pdf' : file.name;
      final asset = await sl<StorageUploadService>().uploadBytes(
        bytes: bytes,
        filename: safeName,
        folder: 'student-responses',
        orgId: widget.orgId,
        contentType: 'application/pdf',
      );
      if (!mounted) return;
      setState(() {
        _uploadedUrl = asset.url;
        _uploadedFileName = asset.name;
        _isUploading = false;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() => _isUploading = false);
      showSnackBar(context, 'PDF upload failed: $error');
    }
  }

  @override
  Widget build(BuildContext context) {
    final pallet = context.pallet;
    final theme = Theme.of(context);
    final stem = widget.question.question?.stem ??
        widget.questionDetail?.stem ??
        'Question ${widget.index + 1}';
    final options = widget.question.question?.options ?? const [];
    final isMcq = options.isNotEmpty ||
        widget.question.question?.type == 'mcq' ||
        widget.questionDetail?.type == 'mcq';

    return SafeArea(
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          20,
          16,
          20,
          20 + MediaQuery.viewInsetsOf(context).bottom,
        ),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  EduviaBadge(
                    label: 'Q${widget.index + 1}',
                    variant: EduviaBadgeVariant.secondary,
                  ),
                  const SizedBox(width: 8),
                  EduviaBadge(
                    label: '${widget.question.maxMarks} marks',
                    variant: EduviaBadgeVariant.outline,
                  ),
                  const Spacer(),
                  IconButton(
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.close_rounded),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Text(stem, style: theme.textTheme.titleMedium),
              if (widget.existingResponse?.isMarked == true) ...[
                const SizedBox(height: 12),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: pallet.primary.withValues(alpha: 0.08),
                    borderRadius: BorderRadius.circular(AppRadius.md),
                    border: Border.all(
                      color: pallet.primary.withValues(alpha: 0.25),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Score: ${widget.existingResponse!.marksAwarded} / ${widget.existingResponse!.maxMarks ?? widget.question.maxMarks}',
                        style: theme.textTheme.labelLarge?.copyWith(
                          color: pallet.primary,
                        ),
                      ),
                      if (widget.existingResponse!.feedback != null &&
                          widget.existingResponse!.feedback!.isNotEmpty) ...[
                        const SizedBox(height: 4),
                        Text(
                          widget.existingResponse!.feedback!,
                          style: theme.textTheme.bodySmall,
                        ),
                      ],
                    ],
                  ),
                ),
              ],
              const SizedBox(height: 14),
              if (options.isNotEmpty) ...[
                Text(
                  'Choose an option',
                  style: theme.textTheme.labelMedium,
                ),
                const SizedBox(height: 8),
                for (final opt in options)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: InkWell(
                      onTap: widget.isReadOnly
                          ? null
                          : () => setState(() => _selectedOption = opt.label),
                      borderRadius: BorderRadius.circular(AppRadius.md),
                      child: Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: _selectedOption == opt.label
                              ? pallet.primary.withValues(alpha: 0.1)
                              : pallet.muted.withValues(alpha: 0.35),
                          borderRadius: BorderRadius.circular(AppRadius.md),
                          border: Border.all(
                            color: _selectedOption == opt.label
                                ? pallet.primary
                                : pallet.border,
                          ),
                        ),
                        child: Row(
                          children: [
                            Container(
                              width: 26,
                              height: 26,
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                color: _selectedOption == opt.label
                                    ? pallet.primary
                                    : pallet.card,
                                shape: BoxShape.circle,
                                border: Border.all(color: pallet.border),
                              ),
                              child: Text(
                                opt.label,
                                style: theme.textTheme.labelSmall?.copyWith(
                                  color: _selectedOption == opt.label
                                      ? pallet.primaryForeground
                                      : pallet.foreground,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                opt.text,
                                style: theme.textTheme.bodyMedium,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
              ],
              if (!isMcq || options.isEmpty) ...[
                Text('Your answer', style: theme.textTheme.labelMedium),
                const SizedBox(height: 8),
                TextField(
                  controller: _textCtrl,
                  readOnly: widget.isReadOnly,
                  maxLines: 4,
                  minLines: 3,
                  decoration: InputDecoration(
                    hintText: 'Write your explanation or solution…',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(AppRadius.md),
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                Text(
                  'Or upload handwritten work',
                  style: theme.textTheme.labelMedium,
                ),
                const SizedBox(height: 8),
                if (_uploadedUrl != null && _uploadedUrl!.isNotEmpty) ...[
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: pallet.muted.withValues(alpha: 0.4),
                      borderRadius: BorderRadius.circular(AppRadius.md),
                      border: Border.all(color: pallet.border),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (!_uploadedUrl!.toLowerCase().contains('.pdf'))
                          ClipRRect(
                            borderRadius: BorderRadius.circular(AppRadius.sm),
                            child: Image.network(
                              _uploadedUrl!,
                              height: 130,
                              width: double.infinity,
                              fit: BoxFit.cover,
                              errorBuilder: (_, _, _) => const SizedBox.shrink(),
                            ),
                          ),
                        const SizedBox(height: 6),
                        Row(
                          children: [
                            Icon(
                              _uploadedUrl!.toLowerCase().contains('.pdf')
                                  ? LucideIcons.fileText
                                  : LucideIcons.image,
                              size: 16,
                              color: pallet.primary,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                _uploadedFileName ?? 'Attached handwritten work',
                                style: theme.textTheme.bodySmall?.copyWith(
                                  fontWeight: FontWeight.w600,
                                ),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            if (!widget.isReadOnly)
                              IconButton(
                                visualDensity: VisualDensity.compact,
                                onPressed: () => setState(() {
                                  _uploadedUrl = null;
                                  _uploadedFileName = null;
                                }),
                                icon: const Icon(LucideIcons.trash2, size: 15),
                              ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 8),
                ],
                if (!widget.isReadOnly)
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      OutlinedButton.icon(
                        onPressed: _isUploading
                            ? null
                            : () => _pickAndUploadImage(ImageSource.camera),
                        icon: const Icon(LucideIcons.camera, size: 15),
                        label: const Text('Camera'),
                      ),
                      OutlinedButton.icon(
                        onPressed: _isUploading
                            ? null
                            : () => _pickAndUploadImage(ImageSource.gallery),
                        icon: const Icon(LucideIcons.image, size: 15),
                        label: const Text('Photo'),
                      ),
                      OutlinedButton.icon(
                        onPressed: _isUploading ? null : _pickAndUploadPdf,
                        icon: const Icon(LucideIcons.fileUp, size: 15),
                        label: const Text('PDF'),
                      ),
                    ],
                  ),
                if (_isUploading) ...[
                  const SizedBox(height: 8),
                  const LinearProgressIndicator(),
                ],
              ],
              const SizedBox(height: 16),
              if (!widget.isReadOnly)
                SizedBox(
                  width: double.infinity,
                  child: EduviaButton(
                    label: _isUploading
                        ? 'Uploading…'
                        : widget.existingResponse == null
                        ? 'Submit Answer'
                        : 'Update Answer',
                    onPressed: _isUploading
                        ? null
                        : () {
                            final trimmed = _textCtrl.text.trim();
                            final hasUpload =
                                _uploadedUrl != null && _uploadedUrl!.isNotEmpty;
                            final type = _selectedOption != null
                                ? 'mcq_choice'
                                : (hasUpload ? 'image_upload' : 'text');
                            if (type == 'text' && trimmed.isEmpty) return;
                            widget.onSubmit(
                              responseType: type,
                              selectedOption: _selectedOption,
                              textContent: trimmed.isEmpty ? null : trimmed,
                              imageUrl: hasUpload ? _uploadedUrl : null,
                            );
                            Navigator.of(context).pop();
                          },
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
