import 'package:eduvia_mobile/core/responsive/app_breakpoints.dart';
import 'package:flutter/material.dart';

/// Centers and constrains page content on tablets while preserving full-width
/// edge-to-edge layouts on phones.
class ResponsiveContentContainer extends StatelessWidget {
  const ResponsiveContentContainer({
    super.key,
    required this.child,
    this.maxWidth,
    this.padding,
  });

  final Widget child;
  final double? maxWidth;
  final EdgeInsetsGeometry? padding;

  @override
  Widget build(BuildContext context) {
    final resolvedMaxWidth = maxWidth ?? context.maxReadableContentWidth;
    final resolvedPadding =
        padding ?? EdgeInsets.symmetric(horizontal: context.pageHorizontalPadding);

    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: resolvedMaxWidth),
        child: Padding(
          padding: resolvedPadding,
          child: child,
        ),
      ),
    );
  }
}

/// Two-pane master-detail split layout on expanded tablets (`>= 840dp`),
/// falling back cleanly to the primary pane on phones and portrait tablets.
class ResponsiveMasterDetail extends StatelessWidget {
  const ResponsiveMasterDetail({
    super.key,
    required this.master,
    required this.detail,
    this.masterFlex = 4,
    this.detailFlex = 6,
    this.gap = 20,
  });

  final Widget master;
  final Widget? detail;
  final int masterFlex;
  final int detailFlex;
  final double gap;

  @override
  Widget build(BuildContext context) {
    if (!context.isExpanded || detail == null) {
      return master;
    }
    return Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(flex: masterFlex, child: master),
        SizedBox(width: gap),
        Expanded(flex: detailFlex, child: detail!),
      ],
    );
  }
}
