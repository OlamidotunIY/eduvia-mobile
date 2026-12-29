import 'package:flutter/material.dart';

/// Utilities for stripping and rendering Tiptap-style HTML chat/guide content
/// identically between Eduvia Web and Eduvia Mobile.
String stripHtmlToPlainText(String raw) {
  if (raw.isEmpty) return '';
  var text = raw
      .replaceAll(RegExp(r'<br\s*/?>', caseSensitive: false), ' ')
      .replaceAll(RegExp(r'</(p|div|li|blockquote|h[1-6])>', caseSensitive: false), ' ')
      .replaceAll(RegExp(r'<li[^>]*>', caseSensitive: false), '• ')
      .replaceAll(RegExp(r'<[^>]+>'), '');
  text = _decodeHtmlEntities(text);
  return text.replaceAll(RegExp(r'\s+'), ' ').trim();
}

/// Converts lightweight inline formatting markup from the mobile composer
/// (`**bold**`, `*italic*`, `__underline__`, `~~strike~~`, `` `code` ``, `- item`)
/// into Tiptap-compatible HTML (`<p>...</p>`, `<ul><li>...</li></ul>`).
String formatComposerTextToHtml(String raw) {
  final trimmed = raw.trim();
  if (trimmed.isEmpty) return '';
  // Already HTML (e.g., pasted)
  if (RegExp(r'^\s*<(p|ul|ol|blockquote|div)\b', caseSensitive: false)
      .hasMatch(trimmed)) {
    return trimmed;
  }

  final lines = trimmed.split('\n');
  final buffer = StringBuffer();
  var inList = false;

  for (final line in lines) {
    final trimmedLine = line.trim();
    if (trimmedLine.startsWith('- ') || trimmedLine.startsWith('• ')) {
      if (!inList) {
        buffer.write('<ul>');
        inList = true;
      }
      final itemText = trimmedLine.substring(2).trim();
      buffer.write('<li><p>${_inlineFormatToHtml(itemText)}</p></li>');
    } else {
      if (inList) {
        buffer.write('</ul>');
        inList = false;
      }
      if (trimmedLine.isEmpty) {
        buffer.write('<p></p>');
      } else {
        buffer.write('<p>${_inlineFormatToHtml(line)}</p>');
      }
    }
  }
  if (inList) {
    buffer.write('</ul>');
  }
  return buffer.toString();
}

String _escapeHtml(String text) {
  return text
      .replaceAll('&', '&amp;')
      .replaceAll('<', '&lt;')
      .replaceAll('>', '&gt;');
}

String _inlineFormatToHtml(String line) {
  var escaped = _escapeHtml(line);
  escaped = escaped.replaceAllMapped(
    RegExp(r'`([^`]+)`'),
    (m) => '<code>${m.group(1)}</code>',
  );
  escaped = escaped.replaceAllMapped(
    RegExp(r'\*\*([^*]+)\*\*'),
    (m) => '<strong>${m.group(1)}</strong>',
  );
  escaped = escaped.replaceAllMapped(
    RegExp(r'__([^_]+)__'),
    (m) => '<u>${m.group(1)}</u>',
  );
  escaped = escaped.replaceAllMapped(
    RegExp(r'~~([^~]+)~~'),
    (m) => '<s>${m.group(1)}</s>',
  );
  escaped = escaped.replaceAllMapped(
    RegExp(r'(?<!\*)\*([^*]+)\*(?!\*)'),
    (m) => '<em>${m.group(1)}</em>',
  );
  return escaped;
}

String _decodeHtmlEntities(String text) {
  return text
      .replaceAll('&nbsp;', ' ')
      .replaceAll('&amp;', '&')
      .replaceAll('&lt;', '<')
      .replaceAll('&gt;', '>')
      .replaceAll('&quot;', '"')
      .replaceAll('&#39;', "'")
      .replaceAll('&#x27;', "'");
}

/// Renders Tiptap HTML (`<p>`, `<br>`, `<strong>`, `<em>`, `<u>`, `<s>`, `<code>`,
/// `<ul>`, `<ol>`, `<li>`, `<blockquote>`) into a native Flutter [TextSpan].
TextSpan buildRichHtmlTextSpan({
  required String html,
  required TextStyle baseStyle,
  required Color codeBgColor,
}) {
  if (!html.contains('<')) {
    return TextSpan(text: _decodeHtmlEntities(html), style: baseStyle);
  }

  // Normalize block boundaries into newlines / bullets before inline tokenizing.
  var normalized = html
      .replaceAll(RegExp(r'\r\n?'), '\n')
      .replaceAll(RegExp(r'<br\s*/?>', caseSensitive: false), '\n')
      .replaceAll(RegExp(r'</p>\s*<p[^>]*>', caseSensitive: false), '\n')
      .replaceAll(RegExp(r'<li[^>]*>\s*<p[^>]*>', caseSensitive: false), '\n• ')
      .replaceAll(RegExp(r'<li[^>]*>', caseSensitive: false), '\n• ')
      .replaceAll(RegExp(r'</p>\s*</li>', caseSensitive: false), '')
      .replaceAll(RegExp(r'</li>', caseSensitive: false), '')
      .replaceAll(RegExp(r'</?(p|div|ul|ol|blockquote|h[1-6]|a)[^>]*>', caseSensitive: false), '');
  normalized = normalized.trim();

  final spans = <InlineSpan>[];
  final tokenRe = RegExp(r'<(/?)(strong|b|em|i|u|s|del|code)\b[^>]*>', caseSensitive: false);

  var bold = false;
  var italic = false;
  var underline = false;
  var strike = false;
  var code = false;

  var cursor = 0;
  for (final match in tokenRe.allMatches(normalized)) {
    if (match.start > cursor) {
      final chunk = _decodeHtmlEntities(normalized.substring(cursor, match.start));
      if (chunk.isNotEmpty) {
        spans.add(
          TextSpan(
            text: chunk,
            style: _styleForFlags(
              baseStyle,
              bold: bold,
              italic: italic,
              underline: underline,
              strike: strike,
              code: code,
              codeBgColor: codeBgColor,
            ),
          ),
        );
      }
    }
    final isClose = match.group(1) == '/';
    final tag = match.group(2)!.toLowerCase();
    switch (tag) {
      case 'strong':
      case 'b':
        bold = !isClose;
      case 'em':
      case 'i':
        italic = !isClose;
      case 'u':
        underline = !isClose;
      case 's':
      case 'del':
        strike = !isClose;
      case 'code':
        code = !isClose;
    }
    cursor = match.end;
  }

  if (cursor < normalized.length) {
    final tail = _decodeHtmlEntities(
      normalized.substring(cursor).replaceAll(RegExp(r'<[^>]+>'), ''),
    );
    if (tail.isNotEmpty) {
      spans.add(
        TextSpan(
          text: tail,
          style: _styleForFlags(
            baseStyle,
            bold: bold,
            italic: italic,
            underline: underline,
            strike: strike,
            code: code,
            codeBgColor: codeBgColor,
          ),
        ),
      );
    }
  }

  if (spans.isEmpty) {
    return TextSpan(text: stripHtmlToPlainText(html), style: baseStyle);
  }
  return TextSpan(style: baseStyle, children: spans);
}

TextStyle _styleForFlags(
  TextStyle base, {
  required bool bold,
  required bool italic,
  required bool underline,
  required bool strike,
  required bool code,
  required Color codeBgColor,
}) {
  final decorations = <TextDecoration>[
    if (underline) TextDecoration.underline,
    if (strike) TextDecoration.lineThrough,
  ];
  return base.copyWith(
    fontWeight: bold ? FontWeight.w700 : base.fontWeight,
    fontStyle: italic ? FontStyle.italic : base.fontStyle,
    decoration: decorations.isEmpty
        ? base.decoration
        : TextDecoration.combine(decorations),
    fontFamily: code ? 'monospace' : base.fontFamily,
    backgroundColor: code ? codeBgColor : null,
  );
}
