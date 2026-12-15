import 'package:eduvia_mobile/features/lessons/presentation/widgets/board_canvas_surface.dart';
import 'package:eduvia_mobile/features/lessons/presentation/widgets/board_instrument_dock.dart';
import 'package:flutter/material.dart';

/// Bottom HUD (zoom/pan/notebook controls) and floating [BoardInstrumentDock]
/// positioned responsively for wide tablets vs compact phones.
class BoardBottomOverlay extends StatelessWidget {
  const BoardBottomOverlay({
    super.key,
    required this.controller,
    required this.scrollController,
    required this.isReadOnly,
    required this.maxWidth,
  });

  final BoardCanvasController controller;
  final ScrollController scrollController;
  final bool isReadOnly;
  final double maxWidth;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final effectiveWidth = constraints.hasBoundedWidth
            ? constraints.maxWidth
            : maxWidth;
        if (effectiveWidth >= 760) {
          return Stack(
            children: [
              Positioned(
                left: 12,
                right: 12,
                bottom: 12,
                child: SafeArea(
                  top: false,
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      BoardBottomLeftHud(
                        controller: controller,
                        scrollController: scrollController,
                        isReadOnly: isReadOnly,
                      ),
                      if (!isReadOnly) ...[
                        const SizedBox(width: 12),
                        Expanded(
                          child: Align(
                            alignment: Alignment.bottomCenter,
                            child: BoardInstrumentDock(
                              controller: controller,
                              isReadOnly: isReadOnly,
                              isCompact: false,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ],
          );
        }

        return Stack(
          children: [
            Positioned(
              left: 10,
              bottom: isReadOnly ? 14 : 74,
              child: SafeArea(
                top: false,
                child: BoardBottomLeftHud(
                  controller: controller,
                  scrollController: scrollController,
                  isReadOnly: isReadOnly,
                ),
              ),
            ),
            if (!isReadOnly)
              Positioned(
                left: 10,
                right: 10,
                bottom: 10,
                child: SafeArea(
                  top: false,
                  child: Center(
                    child: BoardInstrumentDock(
                      controller: controller,
                      isReadOnly: isReadOnly,
                      isCompact: true,
                    ),
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}
