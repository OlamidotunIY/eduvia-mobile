/// Purpose:
///   Renders world-space PDF documents and images directly on the mobile lesson board
///   canvas with zero card wrapper or border chrome (1:1 parity with Web's `BoardPdfSurface`).
///
/// Responsibilities:
///   - Fetches and caches remote PDF bytes via [Dio] and renders crisp pages via `pdfx`.
///   - Renders edge-to-edge borderless PDF pages / images aligned to board coordinates & zoom.
///   - Provides compact floating pill controls (tap to toggle when unpinned, subtle pin
///     badge when pinned): page stepper (`< 1/N >`), Pin/Unpin, Expand full viewer, Delete.
///   - Supports dragging to reposition and bottom-right corner resizing when unpinned.
///
/// What it deliberately does NOT do:
///   - Never wraps PDFs or images inside bordered card containers.
///   - Never triggers network/file IO from inside `build()`.
library;

import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:eduvia_mobile/core/theme/app_pallet.dart';
import 'package:eduvia_mobile/features/lessons/domain/entities/lesson_board.dart';
import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:pdfx/pdfx.dart';

class BoardMediaObjectsLayer extends StatelessWidget {
  const BoardMediaObjectsLayer({
    super.key,
    required this.objects,
    required this.scale,
    required this.canEdit,
    required this.onUpdateObject,
    required this.onRemoveObject,
  });

  final List<BoardMediaObject> objects;
  final double scale;
  final bool canEdit;
  final ValueChanged<BoardMediaObject> onUpdateObject;
  final ValueChanged<String> onRemoveObject;

  @override
  Widget build(BuildContext context) {
    if (objects.isEmpty) return const SizedBox.shrink();
    return Stack(
      clipBehavior: Clip.none,
      children: [
        for (final obj in objects)
          _BoardMediaSurfaceItem(
            key: ValueKey('media-${obj.id}'),
            media: obj,
            scale: scale,
            canEdit: canEdit,
            onUpdate: onUpdateObject,
            onRemove: () => onRemoveObject(obj.id),
          ),
      ],
    );
  }
}

class _BoardMediaSurfaceItem extends StatefulWidget {
  const _BoardMediaSurfaceItem({
    super.key,
    required this.media,
    required this.scale,
    required this.canEdit,
    required this.onUpdate,
    required this.onRemove,
  });

  final BoardMediaObject media;
  final double scale;
  final bool canEdit;
  final ValueChanged<BoardMediaObject> onUpdate;
  final VoidCallback onRemove;

  @override
  State<_BoardMediaSurfaceItem> createState() => _BoardMediaSurfaceItemState();
}

class _BoardMediaSurfaceItemState extends State<_BoardMediaSurfaceItem> {
  static final _pdfBytesCache = <String, Uint8List>{};
  static final _dio = Dio();

  bool _showControls = false;
  double? _dragX;
  double? _dragY;
  double? _resizeW;
  double? _resizeH;

  PdfDocument? _doc;
  PdfPageImage? _pageImage;
  int _pageCount = 0;
  int _pageNumber = 1;
  bool _loadingPdf = false;
  String? _pdfError;

  @override
  void initState() {
    super.initState();
    if (widget.media.isPdf) {
      _loadPdf();
    }
  }

  @override
  void didUpdateWidget(covariant _BoardMediaSurfaceItem oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.media.isPdf && oldWidget.media.url != widget.media.url) {
      _disposeDoc();
      _loadPdf();
    }
  }

  @override
  void dispose() {
    _disposeDoc();
    super.dispose();
  }

  void _disposeDoc() {
    _doc?.close();
    _doc = null;
    _pageImage = null;
  }

  Future<void> _loadPdf() async {
    setState(() {
      _loadingPdf = true;
      _pdfError = null;
    });
    try {
      var bytes = _pdfBytesCache[widget.media.url];
      if (bytes == null) {
        final resp = await _dio.get<List<int>>(
          widget.media.url,
          options: Options(responseType: ResponseType.bytes),
        );
        final data = resp.data;
        if (data == null || data.isEmpty) {
          throw StateError('Empty PDF response.');
        }
        bytes = Uint8List.fromList(data);
        _pdfBytesCache[widget.media.url] = bytes;
      }
      final doc = await PdfDocument.openData(bytes);
      if (!mounted) {
        await doc.close();
        return;
      }
      _doc = doc;
      _pageCount = doc.pagesCount;
      _pageNumber = 1;
      await _renderPage(1);
    } catch (err) {
      if (!mounted) return;
      setState(() {
        _pdfError = err.toString();
        _loadingPdf = false;
      });
    }
  }

  Future<void> _renderPage(int targetPage) async {
    final doc = _doc;
    if (doc == null || _pageCount == 0) return;
    final clamped = targetPage.clamp(1, _pageCount);
    setState(() => _loadingPdf = true);
    try {
      final page = await doc.getPage(clamped);
      final renderW = (page.width * 2).clamp(600.0, 1400.0);
      final renderH = renderW * (page.height / page.width);
      final img = await page.render(
        width: renderW,
        height: renderH,
        format: PdfPageImageFormat.png,
        backgroundColor: '#FFFFFF',
      );
      await page.close();
      if (!mounted) return;
      setState(() {
        _pageNumber = clamped;
        _pageImage = img;
        _loadingPdf = false;
      });
    } catch (err) {
      if (!mounted) return;
      setState(() {
        _pdfError = err.toString();
        _loadingPdf = false;
      });
    }
  }

  void _openFullViewer(BuildContext context) {
    final media = widget.media;
    showDialog<void>(
      context: context,
      builder: (ctx) => Dialog.fullscreen(
        child: media.isPdf
            ? BoardPdfFullscreenViewer(
                url: media.url,
                cachedBytes: _pdfBytesCache[media.url],
                title: media.filename,
              )
            : Scaffold(
                appBar: AppBar(
                  title: Text(media.filename, overflow: TextOverflow.ellipsis),
                  leading: IconButton(
                    onPressed: () => Navigator.of(ctx).pop(),
                    icon: const Icon(LucideIcons.x),
                  ),
                ),
                body: InteractiveViewer(
                  child: Center(child: Image.network(media.url)),
                ),
              ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final pallet = context.pallet;
    final media = widget.media;
    final isPinned = media.pinned;
    final s = widget.scale;
    final left = (_dragX ?? media.x) * s;
    final top = (_dragY ?? media.y) * s;
    final width = ((_resizeW ?? media.width) * s).clamp(140.0, 1200.0);
    final height = ((_resizeH ?? media.height) * s).clamp(120.0, 1600.0);

    final showPill = isPinned || _showControls;

    return Positioned(
      left: left,
      top: top,
      width: width,
      child: GestureDetector(
        onTap: () => setState(() => _showControls = !_showControls),
        onPanStart: (!widget.canEdit || isPinned)
            ? null
            : (_) => setState(() {
                  _dragX = media.x;
                  _dragY = media.y;
                }),
        onPanUpdate: (!widget.canEdit || isPinned)
            ? null
            : (details) => setState(() {
                  _dragX = (_dragX ?? media.x) + details.delta.dx / s;
                  _dragY = (_dragY ?? media.y) + details.delta.dy / s;
                }),
        onPanEnd: (!widget.canEdit || isPinned)
            ? null
            : (_) {
                final nx = _dragX;
                final ny = _dragY;
                setState(() {
                  _dragX = null;
                  _dragY = null;
                });
                if (nx != null && ny != null) {
                  widget.onUpdate(media.copyWith(x: nx, y: ny));
                }
              },
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            // Pure borderless edge-to-edge PDF page or image sitting straight on the board
            if (media.isPdf)
              _buildPdfContent(context, width, height)
            else
              Image.network(
                media.url,
                width: width,
                fit: BoxFit.contain,
                errorBuilder: (_, _, _) => Container(
                  width: width,
                  height: 96,
                  color: pallet.card,
                  alignment: Alignment.center,
                  child: Text(
                    media.filename,
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ),
              ),

            // Minimal floating pill (page stepper, Pin/Unpin, Expand, Delete when unpinned)
            if (showPill)
              Positioned(
                top: 6,
                right: 6,
                child: Material(
                  color: pallet.card.withValues(alpha: 0.88),
                  elevation: 2,
                  borderRadius: BorderRadius.circular(999),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (media.isPdf && _pageCount > 1) ...[
                          _MiniIconBtn(
                            icon: LucideIcons.chevronLeft,
                            tooltip: 'Previous page',
                            onTap: _pageNumber > 1
                                ? () => _renderPage(_pageNumber - 1)
                                : null,
                          ),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 4),
                            child: Text(
                              '$_pageNumber/$_pageCount',
                              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                                    fontWeight: FontWeight.w600,
                                  ),
                            ),
                          ),
                          _MiniIconBtn(
                            icon: LucideIcons.chevronRight,
                            tooltip: 'Next page',
                            onTap: _pageNumber < _pageCount
                                ? () => _renderPage(_pageNumber + 1)
                                : null,
                          ),
                        ],
                        if (widget.canEdit)
                          _MiniIconBtn(
                            icon: isPinned ? LucideIcons.pinOff : LucideIcons.pin,
                            tooltip: isPinned ? 'Unpin' : 'Pin to board',
                            color: isPinned ? pallet.primary : pallet.foreground,
                            onTap: () => widget.onUpdate(
                              media.copyWith(pinned: !isPinned),
                            ),
                          )
                        else if (isPinned)
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 4),
                            child: Icon(
                              LucideIcons.pin,
                              size: 13,
                              color: pallet.primary,
                            ),
                          ),
                        _MiniIconBtn(
                          icon: LucideIcons.maximize2,
                          tooltip: 'Open full viewer',
                          onTap: () => _openFullViewer(context),
                        ),
                        if (widget.canEdit && !isPinned)
                          _MiniIconBtn(
                            icon: LucideIcons.trash2,
                            tooltip: 'Remove',
                            color: pallet.destructive,
                            onTap: widget.onRemove,
                          ),
                      ],
                    ),
                  ),
                ),
              ),

            // Corner resize handle when editable & unpinned
            if (widget.canEdit && !isPinned && _showControls)
              Positioned(
                right: 0,
                bottom: 0,
                child: GestureDetector(
                  onPanStart: (_) => setState(() {
                    _resizeW = media.width;
                    _resizeH = media.height;
                  }),
                  onPanUpdate: (d) => setState(() {
                    _resizeW = ((_resizeW ?? media.width) + d.delta.dx / s)
                        .clamp(180.0, 980.0);
                    _resizeH = ((_resizeH ?? media.height) + d.delta.dy / s)
                        .clamp(180.0, 1200.0);
                  }),
                  onPanEnd: (_) {
                    final nw = _resizeW;
                    final nh = _resizeH;
                    setState(() {
                      _resizeW = null;
                      _resizeH = null;
                    });
                    if (nw != null && nh != null) {
                      widget.onUpdate(media.copyWith(width: nw, height: nh));
                    }
                  },
                  child: Container(
                    width: 24,
                    height: 24,
                    alignment: Alignment.bottomRight,
                    padding: const EdgeInsets.all(3),
                    child: Icon(
                      LucideIcons.moveDiagonal2,
                      size: 14,
                      color: pallet.mutedForeground,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildPdfContent(BuildContext context, double width, double height) {
    final pallet = context.pallet;
    if (_pdfError != null) {
      return Container(
        width: width,
        color: Colors.white,
        padding: const EdgeInsets.all(16),
        child: Text(
          '${widget.media.filename}\nCould not load PDF.',
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: pallet.foreground,
              ),
          textAlign: TextAlign.center,
        ),
      );
    }
    final img = _pageImage;
    if (img == null) {
      return Container(
        width: width,
        height: width * 1.29,
        color: Colors.white,
        alignment: Alignment.center,
        child: const SizedBox(
          width: 22,
          height: 22,
          child: CircularProgressIndicator(strokeWidth: 2),
        ),
      );
    }
    return Stack(
      children: [
        Image.memory(
          img.bytes,
          width: width,
          fit: BoxFit.fitWidth,
          gaplessPlayback: true,
        ),
        if (_loadingPdf)
          Positioned.fill(
            child: ColoredBox(
              color: Colors.white.withValues(alpha: 0.45),
              child: const Center(
                child: SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class _MiniIconBtn extends StatelessWidget {
  const _MiniIconBtn({
    required this.icon,
    required this.tooltip,
    this.color,
    this.onTap,
  });

  final IconData icon;
  final String tooltip;
  final Color? color;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(999),
        child: Padding(
          padding: const EdgeInsets.all(5),
          child: Icon(
            icon,
            size: 13.5,
            color: onTap == null
                ? context.pallet.mutedForeground.withValues(alpha: 0.45)
                : (color ?? context.pallet.foreground),
          ),
        ),
      ),
    );
  }
}

class BoardPdfFullscreenViewer extends StatefulWidget {
  const BoardPdfFullscreenViewer({
    super.key,
    required this.url,
    this.cachedBytes,
    this.title = 'PDF Document',
  });

  final String url;
  final Uint8List? cachedBytes;
  final String title;

  static void show(BuildContext context, {required String url, String title = 'PDF Document'}) {
    showDialog<void>(
      context: context,
      builder: (_) => Dialog.fullscreen(
        child: BoardPdfFullscreenViewer(url: url, title: title),
      ),
    );
  }

  @override
  State<BoardPdfFullscreenViewer> createState() => _BoardPdfFullscreenViewerState();
}

class _BoardPdfFullscreenViewerState extends State<BoardPdfFullscreenViewer> {
  PdfControllerPinch? _controller;
  String? _error;

  @override
  void initState() {
    super.initState();
    _init();
  }

  Future<void> _init() async {
    try {
      Uint8List? bytes = widget.cachedBytes;
      if (bytes == null) {
        final resp = await Dio().get<List<int>>(
          widget.url,
          options: Options(responseType: ResponseType.bytes),
        );
        if (resp.data == null) throw StateError('Empty PDF');
        bytes = Uint8List.fromList(resp.data!);
      }
      if (!mounted) return;
      setState(() {
        _controller = PdfControllerPinch(
          document: PdfDocument.openData(bytes!),
        );
      });
    } catch (e) {
      if (mounted) setState(() => _error = e.toString());
    }
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.title, overflow: TextOverflow.ellipsis),
        leading: IconButton(
          onPressed: () => Navigator.of(context).pop(),
          icon: const Icon(LucideIcons.x),
        ),
      ),
      body: _error != null
          ? Center(child: Text('Could not open PDF: $_error'))
          : _controller == null
              ? const Center(child: CircularProgressIndicator())
              : PdfViewPinch(controller: _controller!),
    );
  }
}
