import 'dart:convert';
import 'dart:typed_data';

import 'package:archive/archive.dart';

/// Entry names in the order `renderPreviews` returns the images.
const previewNames = [
  'preview/preview_fonts_0.jpg',
  'preview/preview_fonts_1.jpg',
  'preview/preview_fonts_2.jpg',
  'preview/preview_fonts_3.jpg',
  'preview/preview_fonts_small_0.png',
];

/// Builds a Xiaomi font theme. The font bytes are never modified.
/// Format: https://github.com/zhangswings/hyperos-font-mtz
Uint8List buildMtz({
  required Uint8List font,
  required String title,
  required String author,
  required List<int> weights,
  required List<Uint8List> previews,
  String? license,
}) {
  if (previews.length != previewNames.length) {
    throw ArgumentError.value(previews.length, 'previews.length');
  }
  final archive = Archive()
    ..addFile(
      ArchiveFile.bytes(
        'description.xml',
        utf8.encode(
          themeDescription(title: title, author: author, weights: weights),
        ),
      ),
    )
    // Themes looks for this exact name, also for OTF fonts.
    ..addFile(ArchiveFile.bytes('fonts/Roboto-Regular.ttf', font));
  for (var i = 0; i < previews.length; i++) {
    archive.addFile(ArchiveFile.bytes(previewNames[i], previews[i]));
  }
  if (license != null) {
    archive.addFile(ArchiveFile.bytes('LICENSE.txt', utf8.encode(license)));
  }
  return ZipEncoder().encodeBytes(archive);
}

String themeDescription({
  required String title,
  required String author,
  required List<int> weights,
}) {
  final t = _cdata(title);
  final a = _cdata(author);
  final d = _cdata('$title, weight ${weights.first}-${weights.last}');
  String localized(String tag, String value) =>
      '<${tag}s><$tag locale="zh_CN">$value</$tag>'
      '<$tag locale="en_US">$value</$tag></${tag}s>';
  return '''
<?xml version="1.0" encoding="UTF-8" standalone="no"?>
<theme>
<version><![CDATA[5.6]]></version>
<uiVersion>10</uiVersion>
<author>$a</author>
<designer>$a</designer>
<title>$t</title>
<description>$d</description>
<fontWeight>${weights.join(',')}</fontWeight>
${localized('author', a)}
${localized('designer', a)}
${localized('title', t)}
${localized('description', d)}
</theme>
''';
}

String mtzFileName(String title) {
  final safe = title
      .replaceAll(RegExp(r'[^\p{L}\p{N}]+', unicode: true), '-')
      .replaceAll(RegExp(r'^-+|-+$'), '');
  return '${safe.isEmpty ? 'font' : safe}.mtz';
}

String _cdata(String value) {
  final clean = value
      .replaceAll(RegExp(r'[\x00-\x08\x0B\x0C\x0E-\x1F\uFFFE\uFFFF]'), '')
      .replaceAll(']]>', ']]]]><![CDATA[>');
  return '<![CDATA[$clean]]>';
}
