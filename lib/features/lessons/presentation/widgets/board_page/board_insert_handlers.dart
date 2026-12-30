/// Purpose:
///   Action handlers for inserting real images, PDF documents, and plotted graphs
///   onto the mobile [LessonBoard] canvas.
///
/// Responsibilities:
///   - Image insert: prompt Gallery / Camera via [ImagePicker], upload bytes via
///     [StorageUploadService] (`folder: 'board-images'`), and emit [BoardSectionAdded]
///     with `type: 'image'`.
///   - PDF insert: pick a `.pdf` file via [FilePicker], upload bytes via
///     [StorageUploadService] (`folder: 'documents'`), and emit [BoardSectionAdded]
///     with `type: 'text'` encoded as `[PDF] <name>\n<url>` to match Prisma's `SectionType`.
///   - Graph insert: open [BoardGraphInsertSheet], generate vector axes + curve strokes,
///     and commit them via [BoardCanvasController.replaceStrokesWithHistory].
library;

import 'package:eduvia_mobile/core/common/utils/show_snackbar.dart';
import 'package:eduvia_mobile/core/di/service_locator.dart';
import 'package:eduvia_mobile/core/network/storage_upload_service.dart';
import 'package:eduvia_mobile/features/lessons/domain/entities/lesson_board.dart';
import 'package:eduvia_mobile/features/lessons/presentation/bloc/board_bloc.dart';
import 'package:eduvia_mobile/features/lessons/presentation/widgets/board_canvas_surface.dart';
import 'package:eduvia_mobile/features/lessons/presentation/widgets/board_page/board_graph_insert_sheet.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:uuid/uuid.dart';

/// Prefix marking a `SectionType.text` board section as an uploaded PDF attachment.
const kBoardPdfSectionPrefix = '[PDF] ';

/// Parses `[PDF] <name>\n<url>` into structured metadata, or `null` if not a PDF section.
({String name, String url})? parseBoardPdfSection(String content) {
  if (!content.startsWith(kBoardPdfSectionPrefix)) return null;
  final body = content.substring(kBoardPdfSectionPrefix.length);
  final splitIdx = body.indexOf('\n');
  if (splitIdx <= 0) return null;
  final name = body.substring(0, splitIdx).trim();
  final url = body.substring(splitIdx + 1).trim();
  if (url.isEmpty) return null;
  return (name: name.isEmpty ? 'Document.pdf' : name, url: url);
}

abstract final class BoardInsertHandlers {
  static final _imagePicker = ImagePicker();
  static const _uuid = Uuid();

  static Future<void> openImageInsertSheet(
    BuildContext context, {
    required LessonBoard board,
    required BoardBloc bloc,
    required BoardCanvasController canvasCtrl,
  }) async {
    final source = await showModalBottomSheet<ImageSource>(
      context: context,
      showDragHandle: true,
      useSafeArea: true,
      builder: (sheetCtx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: const Icon(LucideIcons.image),
                title: const Text('Choose from gallery'),
                onTap: () => Navigator.of(sheetCtx).pop(ImageSource.gallery),
              ),
              ListTile(
                leading: const Icon(LucideIcons.camera),
                title: const Text('Take a photo'),
                onTap: () => Navigator.of(sheetCtx).pop(ImageSource.camera),
              ),
            ],
          ),
        ),
      ),
    );
    if (source == null || !context.mounted) return;

    try {
      final picked = await _imagePicker.pickImage(
        source: source,
        maxWidth: 1920,
        imageQuality: 85,
      );
      if (picked == null || !context.mounted) return;

      final bytes = await picked.readAsBytes();
      if (context.mounted) {
        showSnackBar(context, 'Uploading image…');
      }

      final uploader = sl<StorageUploadService>();
      final ext = picked.name.toLowerCase();
      final mimeType = ext.endsWith('.png')
          ? 'image/png'
          : ext.endsWith('.webp')
              ? 'image/webp'
              : 'image/jpeg';

      final asset = await uploader.uploadBytes(
        bytes: bytes,
        filename: picked.name.isEmpty ? 'board-image.jpg' : picked.name,
        folder: 'board-images',
        orgId: board.orgId,
        contentType: mimeType,
      );

      if (asset.url.isEmpty) {
        throw StateError('Server did not return an image URL.');
      }

      final anchorY = canvasCtrl.findNextOpenAnchorY(fallbackY: 100);
      canvasCtrl.addMediaObject(
        BoardMediaObject(
          id: _uuid.v4(),
          mediaKind: 'image',
          url: asset.url,
          filename: picked.name.isEmpty ? 'board-image.jpg' : picked.name,
          x: 96,
          y: anchorY,
          width: 420,
          height: 300,
          pinned: false,
        ),
      );
      if (context.mounted) {
        showSnackBar(context, 'Image placed on board.');
      }
    } catch (error) {
      if (context.mounted) {
        showSnackBar(context, 'Failed to upload image: $error');
      }
    }
  }

  static Future<void> pickAndUploadPdf(
    BuildContext context, {
    required LessonBoard board,
    required BoardBloc bloc,
    required BoardCanvasController canvasCtrl,
  }) async {
    try {
      final files = await FilePicker.pickFiles(
        type: FileType.custom,
        allowedExtensions: const ['pdf'],
      );
      if (files.isEmpty || !context.mounted) return;

      final file = files.first;
      final bytes = await file.readAsBytes();
      if (!context.mounted) return;
      if (bytes.isEmpty) {
        showSnackBar(context, 'Could not read the selected PDF file.');
        return;
      }

      showSnackBar(context, 'Uploading PDF…');
      final uploader = sl<StorageUploadService>();
      final safeName = file.name.isEmpty ? 'document.pdf' : file.name;
      final asset = await uploader.uploadBytes(
        bytes: bytes,
        filename: safeName,
        folder: 'documents',
        orgId: board.orgId,
        contentType: 'application/pdf',
      );

      if (asset.url.isEmpty) {
        throw StateError('Server did not return a PDF URL.');
      }

      final anchorY = canvasCtrl.findNextOpenAnchorY(fallbackY: 100);
      canvasCtrl.addMediaObject(
        BoardMediaObject(
          id: _uuid.v4(),
          mediaKind: 'pdf',
          url: asset.url,
          filename: safeName,
          x: 96,
          y: anchorY,
          width: 520,
          height: 670,
          pinned: false,
        ),
      );
      if (context.mounted) {
        showSnackBar(context, 'PDF placed on board.');
      }
    } catch (error) {
      if (context.mounted) {
        showSnackBar(context, 'Failed to upload PDF: $error');
      }
    }
  }

  static void openGraphInsertSheet(
    BuildContext context, {
    required LessonBoard board,
    required BoardCanvasController canvasCtrl,
  }) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      useSafeArea: true,
      builder: (_) => BoardGraphInsertSheet(
        isDarkSurface: canvasCtrl.isDarkSurface,
        onInsert: (equations) {
          final anchorY = canvasCtrl.findNextOpenAnchorY(fallbackY: 140);
          final graphStrokes = buildGraphBoardStrokes(
            equations: equations,
            originX: 96,
            originY: anchorY,
            isDarkSurface: canvasCtrl.isDarkSurface,
            workspaceKey: board.mode.apiValue,
          );
          if (graphStrokes.isEmpty) return;
          canvasCtrl.replaceStrokesWithHistory([
            ...canvasCtrl.strokes,
            ...graphStrokes,
          ]);
          showSnackBar(context, 'Graph inserted on board.');
        },
      ),
    );
  }
}
